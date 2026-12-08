
BEGIN;

CREATE TYPE status_reserva AS ENUM ('ATIVA', 'CANCELADA');

ALTER TABLE reserva ALTER COLUMN status DROP DEFAULT;

ALTER TABLE reserva ALTER COLUMN status TYPE status_reserva
    USING status::status_reserva;

ALTER TABLE reserva ALTER COLUMN status SET DEFAULT 'ATIVA';

ALTER TABLE log_reserva
    ALTER COLUMN status_anterior TYPE status_reserva
        USING status_anterior::status_reserva,
    ALTER COLUMN status_novo TYPE status_reserva
        USING status_novo::status_reserva;

ALTER TABLE reserva ADD CONSTRAINT periodo_valido CHECK (
    NOT isempty(periodo)
    AND NOT lower_inf(periodo)
    AND NOT upper_inf(periodo)
    AND isfinite(lower(periodo))
    AND isfinite(upper(periodo))
    AND lower(periodo) < upper(periodo)
    AND lower_inc(periodo)
    AND NOT upper_inc(periodo)
);

CREATE EXTENSION IF NOT EXISTS btree_gist;

ALTER TABLE reserva ADD CONSTRAINT sem_conflito
    EXCLUDE USING gist (id_sala WITH =, periodo WITH &&)
    WHERE (status = 'ATIVA');

COMMIT;
