BEGIN;

CREATE INDEX idx_reserva_usuario_inicio_ativa
    ON reserva (id_usuario, (lower(periodo)))
    WHERE status = 'ATIVA';

CREATE INDEX idx_reserva_sala_inicio_ativa
    ON reserva (id_sala, (lower(periodo)))
    WHERE status = 'ATIVA';

COMMIT;

ANALYZE reserva;
