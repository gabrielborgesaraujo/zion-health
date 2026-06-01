-- ─────────────────────────────────────────────────────────────────────────────
-- V2 — Registro de publicação de eventos do Spring Modulith (Fase 0).
--
-- O `spring-modulith-starter-jpa` registra a entidade `event_publication` para
-- entrega confiável de eventos entre módulos. Como a fonte da verdade do schema
-- é o Flyway (Hibernate roda em `validate`), criamos a tabela aqui em vez de
-- deixar o Hibernate/Modulith gerá-la. Schema canônico do Modulith para Postgres.
-- ─────────────────────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS event_publication
(
    id                     UUID                     NOT NULL,
    listener_id            TEXT                     NOT NULL,
    event_type             TEXT                     NOT NULL,
    serialized_event       TEXT                     NOT NULL,
    publication_date       TIMESTAMP WITH TIME ZONE NOT NULL,
    completion_date        TIMESTAMP WITH TIME ZONE,
    status                 TEXT,
    completion_attempts    INT,
    last_resubmission_date TIMESTAMP WITH TIME ZONE,
    PRIMARY KEY (id)
);

CREATE INDEX IF NOT EXISTS event_publication_serialized_event_hash_idx
    ON event_publication USING HASH (serialized_event);

CREATE INDEX IF NOT EXISTS event_publication_by_completion_date_idx
    ON event_publication (completion_date);
