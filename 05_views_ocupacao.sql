BEGIN;

CREATE OR REPLACE VIEW v_agenda_dia AS
SELECT
    r.id_reserva,
    r.id_sala,
    s.nome AS nome_sala,
    r.id_usuario,
    u.nome AS nome_usuario,
    lower(r.periodo) AS inicio,
    upper(r.periodo) AS fim,
    r.quantidade_pessoas,
    r.status
FROM reserva AS r
JOIN sala AS s ON s.id_sala = r.id_sala
JOIN usuario AS u ON u.id_usuario = r.id_usuario
WHERE r.status = 'ATIVA';

CREATE OR REPLACE VIEW v_reservas_usuario AS
SELECT
    u.id_usuario,
    u.nome AS nome_usuario,
    u.matricula,
    r.id_reserva,
    r.id_sala,
    s.nome AS nome_sala,
    lower(r.periodo) AS inicio,
    upper(r.periodo) AS fim,
    r.quantidade_pessoas,
    r.status,
    r.data_criacao
FROM usuario AS u
JOIN reserva AS r ON r.id_usuario = u.id_usuario
JOIN sala AS s ON s.id_sala = r.id_sala;

CREATE OR REPLACE FUNCTION taxa_ocupacao(
    p_id_sala INTEGER,
    p_mes DATE
)
RETURNS NUMERIC(5, 2)
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_inicio_mes TIMESTAMPTZ;
    v_fim_mes TIMESTAMPTZ;
    v_segundos_mes NUMERIC;
    v_segundos_ocupados NUMERIC;
BEGIN
    IF p_mes IS NULL THEN
        RAISE EXCEPTION 'O mês de referência é obrigatório.';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM sala
        WHERE id_sala = p_id_sala
    ) THEN
        RAISE EXCEPTION 'Sala % não encontrada.', p_id_sala;
    END IF;

    v_inicio_mes := date_trunc(
        'month',
        p_mes::TIMESTAMP
    ) AT TIME ZONE 'America/Fortaleza';
    v_fim_mes := v_inicio_mes + INTERVAL '1 month';
    v_segundos_mes := EXTRACT(EPOCH FROM v_fim_mes - v_inicio_mes);

    SELECT COALESCE(
        SUM(EXTRACT(EPOCH FROM
            LEAST(upper(r.periodo), v_fim_mes)
            - GREATEST(lower(r.periodo), v_inicio_mes)
        )),
        0
    )
    INTO v_segundos_ocupados
    FROM reserva AS r
    WHERE r.id_sala = p_id_sala
      AND r.status = 'ATIVA'
      AND lower(r.periodo) < v_fim_mes
      AND upper(r.periodo) > v_inicio_mes;

    RETURN ROUND(100 * v_segundos_ocupados / v_segundos_mes, 2);
END;
$$;

CREATE MATERIALIZED VIEW mv_ocupacao_mensal AS
WITH limites AS (
    SELECT
        date_trunc(
            'month',
            MIN(lower(periodo)) AT TIME ZONE 'America/Fortaleza'
        )::DATE AS primeiro_mes,
        date_trunc(
            'month',
            MAX(lower(periodo)) AT TIME ZONE 'America/Fortaleza'
        )::DATE AS ultimo_mes
    FROM reserva
    WHERE status = 'ATIVA'
),
meses AS (
    SELECT generate_series(
        primeiro_mes,
        ultimo_mes,
        INTERVAL '1 month'
    )::DATE AS mes
    FROM limites
    WHERE primeiro_mes IS NOT NULL
),
ocupacao AS (
    SELECT
        s.id_sala,
        s.nome AS nome_sala,
        m.mes,
        timezone(
            'America/Fortaleza',
            m.mes::TIMESTAMP
        ) AS inicio_mes,
        timezone(
            'America/Fortaleza',
            (m.mes + INTERVAL '1 month')::TIMESTAMP
        ) AS fim_mes
    FROM sala AS s
    CROSS JOIN meses AS m
)
SELECT
    o.id_sala,
    o.nome_sala,
    o.mes,
    COALESCE(SUM(EXTRACT(EPOCH FROM
        LEAST(upper(r.periodo), o.fim_mes)
        - GREATEST(lower(r.periodo), o.inicio_mes)
    )) FILTER (WHERE r.id_reserva IS NOT NULL), 0)::NUMERIC
        AS segundos_ocupados,
    EXTRACT(EPOCH FROM o.fim_mes - o.inicio_mes)::NUMERIC
        AS segundos_disponiveis,
    ROUND(
        100 * COALESCE(SUM(EXTRACT(EPOCH FROM
            LEAST(upper(r.periodo), o.fim_mes)
            - GREATEST(lower(r.periodo), o.inicio_mes)
        )) FILTER (WHERE r.id_reserva IS NOT NULL), 0)
        / EXTRACT(EPOCH FROM o.fim_mes - o.inicio_mes),
        2
    )::NUMERIC(5, 2) AS taxa_percentual
FROM ocupacao AS o
LEFT JOIN reserva AS r
    ON r.id_sala = o.id_sala
   AND r.status = 'ATIVA'
   AND lower(r.periodo) < o.fim_mes
   AND upper(r.periodo) > o.inicio_mes
GROUP BY
    o.id_sala,
    o.nome_sala,
    o.mes,
    o.inicio_mes,
    o.fim_mes;

COMMIT;
