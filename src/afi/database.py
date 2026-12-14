"""Database connectivity diagnostics for the data factory."""

import psycopg

from afi.config import get_settings


def check_database_connection() -> dict[str, str | bool]:
    """Open a short-lived PostgreSQL connection and verify server identity."""
    settings = get_settings()
    with psycopg.connect(settings.database_url, connect_timeout=10) as connection:
        row = connection.execute(
            """
            SELECT current_database(),
                   current_user,
                   version(),
                   COALESCE(
                       (SELECT ssl FROM pg_stat_ssl WHERE pid = pg_backend_pid()),
                       FALSE
                   )
            """
        ).fetchone()

    database_name, database_user, server_version, ssl_enabled = row
    return {
        "connected": True,
        "database": database_name,
        "user": database_user,
        "server_version": server_version.split(",")[0],
        "ssl_enabled": bool(ssl_enabled),
    }


def main() -> None:
    result = check_database_connection()
    print("PostgreSQL connection: PASS")
    print(f"Database: {result['database']}")
    print(f"User: {result['user']}")
    print(f"Server: {result['server_version']}")
    print(f"TLS/SSL: {'enabled' if result['ssl_enabled'] else 'not reported'}")


if __name__ == "__main__":
    main()
