BEGIN;

INSERT INTO usuario (nome, matricula, email)
SELECT
    'Usuario demonstracao ' || lpad(numero::TEXT, 3, '0'),
    'DEMO' || lpad(numero::TEXT, 6, '0'),
    'usuario' || lpad(numero::TEXT, 3, '0') || '@exemplo.com'
FROM generate_series(1, 100) AS numeros(numero)
ON CONFLICT (matricula) DO NOTHING;

INSERT INTO sala (nome, tipo, capacidade)
SELECT
    'Sala demonstracao ' || lpad(numero::TEXT, 2, '0'),
    CASE WHEN numero % 2 = 0 THEN 'LABORATORIO' ELSE 'SALA' END,
    CASE WHEN numero % 2 = 0 THEN 30 ELSE 40 END
FROM generate_series(1, 10) AS numeros(numero)
ON CONFLICT (nome) DO NOTHING;

INSERT INTO recurso (nome)
VALUES
    ('Computador'),
    ('Projetor'),
    ('Quadro interativo'),
    ('Ar-condicionado')
ON CONFLICT (nome) DO NOTHING;

INSERT INTO sala_recurso (id_sala, id_recurso, quantidade)
SELECT
    s.id_sala,
    r.id_recurso,
    CASE
        WHEN r.nome = 'Computador' THEN 20
        WHEN r.nome = 'Projetor' THEN 1
        WHEN r.nome = 'Quadro interativo' THEN 1
        ELSE 2
    END
FROM sala AS s
CROSS JOIN recurso AS r
WHERE s.id_sala BETWEEN 1 AND 10
ON CONFLICT (id_sala, id_recurso) DO NOTHING;

WITH usuarios AS (
    SELECT array_agg(id_usuario ORDER BY id_usuario) AS ids
    FROM usuario
),
salas AS (
    SELECT
        id_sala,
        capacidade,
        row_number() OVER (ORDER BY id_sala) AS numero
    FROM sala
    WHERE id_sala BETWEEN 1 AND 10
)
INSERT INTO reserva (
    id_usuario,
    id_sala,
    periodo,
    quantidade_pessoas,
    status
)
SELECT
    usuarios.ids[1 + ((salas.numero::INTEGER * 1000 + horarios.numero)
        % cardinality(usuarios.ids))],
    salas.id_sala,
    tstzrange(
        (
            TIMESTAMP '2024-01-01 08:00:00'
            + horarios.numero * INTERVAL '2 hours'
        ) AT TIME ZONE 'America/Fortaleza',
        (
            TIMESTAMP '2024-01-01 09:00:00'
            + horarios.numero * INTERVAL '2 hours'
        ) AT TIME ZONE 'America/Fortaleza',
        '[)'
    ),
    5 + (horarios.numero % (salas.capacidade - 4)),
    'ATIVA'
FROM salas
CROSS JOIN generate_series(1, 1000) AS horarios(numero)
CROSS JOIN usuarios;

REFRESH MATERIALIZED VIEW mv_ocupacao_mensal;

COMMIT;
