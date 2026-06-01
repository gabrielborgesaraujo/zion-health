-- ─────────────────────────────────────────────────────────────────────────────
-- V1 — Baseline de schema e privilégios (Fase 0).
--
-- As migrations rodam com o role privilegiado (migrator), que é OWNER do schema.
-- Aqui preparamos o terreno de segurança para as próximas fases:
--   • schema dedicado `app` (não usamos `public`);
--   • o role de RUNTIME (${app_role}) recebe o MÍNIMO: usar o schema e fazer DML
--     nas tabelas — mas não criar objetos nem alterar estrutura (deny-by-default);
--   • o runtime NÃO tem BYPASSRLS (ver init do Postgres), então a RLS que será
--     habilitada por tabela na Fase 1+ realmente o restringe.
-- ─────────────────────────────────────────────────────────────────────────────

CREATE SCHEMA IF NOT EXISTS app;

-- O runtime pode usar o schema, mas não criar objetos nele.
GRANT USAGE ON SCHEMA app TO ${app_role};

-- Tabelas/sequences que o migrator criar futuramente neste schema já nascem
-- acessíveis ao runtime para DML — sem precisar de GRANT manual a cada migration.
ALTER DEFAULT PRIVILEGES IN SCHEMA app
    GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO ${app_role};

ALTER DEFAULT PRIVILEGES IN SCHEMA app
    GRANT USAGE, SELECT ON SEQUENCES TO ${app_role};
