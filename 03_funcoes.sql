BEGIN;

CREATE OR REPLACE FUNCTION criar_reserva(
    p_id_usuario INTEGER,
    p_id_sala INTEGER,
    p_inicio TIMESTAMPTZ,
    p_fim TIMESTAMPTZ,
    p_quantidade_pessoas INTEGER
)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_id_reserva INTEGER;
    v_capacidade INTEGER;
    v_reservas_ativas INTEGER;
BEGIN
    IF p_inicio IS NULL OR p_fim IS NULL OR p_inicio >= p_fim THEN
        RAISE EXCEPTION 'O período da reserva é inválido.';
    END IF;

    IF p_quantidade_pessoas IS NULL OR p_quantidade_pessoas <= 0 THEN
        RAISE EXCEPTION 'A quantidade de pessoas deve ser maior que zero.';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM usuario
        WHERE id_usuario = p_id_usuario
        FOR UPDATE
    ) THEN
        RAISE EXCEPTION 'Usuário % não encontrado.', p_id_usuario;
    END IF;

    SELECT capacidade
    INTO v_capacidade
    FROM sala
    WHERE id_sala = p_id_sala;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Sala % não encontrada.', p_id_sala;
    END IF;

    IF p_quantidade_pessoas > v_capacidade THEN
        RAISE EXCEPTION
            'A quantidade de pessoas (%) excede a capacidade da sala (%).',
            p_quantidade_pessoas, v_capacidade;
    END IF;

    SELECT COUNT(*)
    INTO v_reservas_ativas
    FROM reserva
    WHERE id_usuario = p_id_usuario
      AND status = 'ATIVA'
      AND upper(periodo) > CURRENT_TIMESTAMP;

    IF v_reservas_ativas >= 3 THEN
        RAISE EXCEPTION
            'O usuário % já possui o limite de três reservas ativas.',
            p_id_usuario;
    END IF;

    INSERT INTO reserva (
        id_usuario,
        id_sala,
        periodo,
        quantidade_pessoas
    )
    VALUES (
        p_id_usuario,
        p_id_sala,
        tstzrange(p_inicio, p_fim, '[)'),
        p_quantidade_pessoas
    )
    RETURNING id_reserva INTO v_id_reserva;

    RETURN v_id_reserva;
END;
$$;

CREATE OR REPLACE FUNCTION cancelar_reserva(p_id_reserva INTEGER)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_status status_reserva;
BEGIN
    SELECT status
    INTO v_status
    FROM reserva
    WHERE id_reserva = p_id_reserva
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Reserva % não encontrada.', p_id_reserva;
    END IF;

    IF v_status = 'CANCELADA' THEN
        RAISE EXCEPTION 'A reserva % já está cancelada.', p_id_reserva;
    END IF;

    UPDATE reserva
    SET status = 'CANCELADA'
    WHERE id_reserva = p_id_reserva;
END;
$$;

COMMIT;
