-- Cria o role de runtime usado nos testes, espelhando o init do compose:
-- LOGIN, mas SEM SUPERUSER e SEM BYPASSRLS — para a RLS valer também nos testes.
CREATE ROLE zion_app LOGIN PASSWORD 'test' NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS;
