BEGIN;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_roles
        WHERE rolname = 'app_reservas'
    ) THEN
        CREATE ROLE app_reservas NOLOGIN;
    END IF;
END
$$;

DO $$
BEGIN
    EXECUTE format(
        'GRANT CONNECT ON DATABASE %I TO app_reservas',
        current_database()
    );
END
$$;
GRANT USAGE ON SCHEMA public TO app_reservas;

REVOKE CREATE ON SCHEMA public FROM app_reservas;
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM app_reservas;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM app_reservas;

ALTER FUNCTION public.criar_reserva(
    INTEGER, INTEGER, TIMESTAMPTZ, TIMESTAMPTZ, INTEGER
)
    SECURITY DEFINER
    SET search_path = pg_catalog, public;

ALTER FUNCTION public.cancelar_reserva(INTEGER)
    SECURITY DEFINER
    SET search_path = pg_catalog, public;

ALTER FUNCTION public.taxa_ocupacao(INTEGER, DATE)
    SECURITY DEFINER
    SET search_path = pg_catalog, public;

REVOKE EXECUTE ON FUNCTION public.criar_reserva(
    INTEGER, INTEGER, TIMESTAMPTZ, TIMESTAMPTZ, INTEGER
) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.cancelar_reserva(INTEGER) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.taxa_ocupacao(INTEGER, DATE) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION public.criar_reserva(
    INTEGER, INTEGER, TIMESTAMPTZ, TIMESTAMPTZ, INTEGER
) TO app_reservas;
GRANT EXECUTE ON FUNCTION public.cancelar_reserva(INTEGER) TO app_reservas;
GRANT EXECUTE ON FUNCTION public.taxa_ocupacao(INTEGER, DATE) TO app_reservas;

GRANT SELECT ON public.v_agenda_dia TO app_reservas;
GRANT SELECT ON public.v_reservas_usuario TO app_reservas;
GRANT SELECT ON public.mv_ocupacao_mensal TO app_reservas;

COMMIT;
