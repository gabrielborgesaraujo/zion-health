#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# Inicialização do PostgreSQL para o ZIon.
#
# O container já cria o database ($POSTGRES_DB) com o role migrator ($POSTGRES_USER,
# vindo de POSTGRES_MIGRATOR_USER) como OWNER — esse role roda as migrations (Flyway).
#
# Aqui criamos o role de RUNTIME usado pela aplicação:
#   - LOGIN, mas SEM SUPERUSER e SEM BYPASSRLS  → a RLS realmente se aplica a ele
#     (pré-requisito de SEC-RLS-02). As permissões finas nas tabelas são concedidas
#     pelas próprias migrations do Flyway (V1__*), mantendo o controle versionado.
# ─────────────────────────────────────────────────────────────────────────────
set -euo pipefail

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-SQL
    DO \$\$
    BEGIN
        IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = '${POSTGRES_APP_USER}') THEN
            CREATE ROLE ${POSTGRES_APP_USER}
                LOGIN
                PASSWORD '${POSTGRES_APP_PASSWORD}'
                NOSUPERUSER
                NOCREATEDB
                NOCREATEROLE
                NOBYPASSRLS;
        END IF;
    END
    \$\$;

    -- O app pode conectar ao database, mas começa SEM acesso a tabela nenhuma.
    -- Cada migration concede explicitamente o que o runtime precisa (deny-by-default).
    GRANT CONNECT ON DATABASE ${POSTGRES_DB} TO ${POSTGRES_APP_USER};
SQL

echo "Role de runtime '${POSTGRES_APP_USER}' garantido (NOSUPERUSER/NOBYPASSRLS)."
