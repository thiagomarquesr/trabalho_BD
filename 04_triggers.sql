BEGIN;

CREATE OR REPLACE FUNCTION verificar_regra_reserva()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_capacidade INTEGER;
    v_reservas_ativas INTEGER;
BEGIN
    SELECT capacidade
    INTO v_capacidade
    FROM sala
    WHERE id_sala = NEW.id_sala;

    IF NEW.quantidade_pessoas > v_capacidade THEN
        RAISE EXCEPTION
            'A quantidade de pessoas (%) excede a capacidade da sala (%).',
            NEW.quantidade_pessoas, v_capacidade;
    END IF;

    IF NEW.status = 'ATIVA' AND upper(NEW.periodo) > CURRENT_TIMESTAMP THEN
        PERFORM 1
        FROM usuario
        WHERE id_usuario = NEW.id_usuario
        FOR UPDATE;

        SELECT COUNT(*)
        INTO v_reservas_ativas
        FROM reserva
        WHERE id_usuario = NEW.id_usuario
          AND status = 'ATIVA'
          AND upper(periodo) > CURRENT_TIMESTAMP
          AND id_reserva <> NEW.id_reserva;

        IF v_reservas_ativas >= 3 THEN
            RAISE EXCEPTION
                'O usuário % já possui o limite de três reservas ativas.',
                NEW.id_usuario;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION registrar_auditoria_reserva()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_operacao VARCHAR(20);
BEGIN
    IF TG_OP = 'INSERT' THEN
        v_operacao := 'CRIACAO';

        INSERT INTO log_reserva (
            id_reserva,
            operacao,
            status_anterior,
            status_novo
        )
        VALUES (
            NEW.id_reserva,
            v_operacao,
            NULL,
            NEW.status
        );
    ELSE
        IF OLD.status IS DISTINCT FROM NEW.status
           AND NEW.status = 'CANCELADA' THEN
            v_operacao := 'CANCELAMENTO';
        ELSE
            v_operacao := 'ATUALIZACAO';
        END IF;

        INSERT INTO log_reserva (
            id_reserva,
            operacao,
            status_anterior,
            status_novo
        )
        VALUES (
            NEW.id_reserva,
            v_operacao,
            OLD.status,
            NEW.status
        );
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS aplicar_regra_reserva ON reserva;

CREATE TRIGGER aplicar_regra_reserva
BEFORE INSERT OR UPDATE OF id_usuario, id_sala, periodo, quantidade_pessoas, status
ON reserva
FOR EACH ROW
EXECUTE FUNCTION verificar_regra_reserva();

DROP TRIGGER IF EXISTS auditar_reserva ON reserva;

CREATE TRIGGER auditar_reserva
AFTER INSERT OR UPDATE
ON reserva
FOR EACH ROW
EXECUTE FUNCTION registrar_auditoria_reserva();

COMMIT;
