import os

import psycopg


def conectar():
    """Abre a conexão usando a role restrita da aplicação."""
    return psycopg.connect(
        host=os.getenv("PGHOST", "localhost"),
        port=os.getenv("PGPORT", "5432"),
        dbname=os.getenv("PGDATABASE", "sistema_reservas"),
        user=os.getenv("PGUSER", "app_reservas"),
        password=os.getenv("PGPASSWORD"),
    )
