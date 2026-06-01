# ZIon — Plataforma de Telemedicina

Monólito modular (Kotlin/Spring Boot + Angular) com arquitetura hexagonal e padrão BFF.
Visão e fases em [`ROADMAP.md`](ROADMAP.md); diretrizes em [`CLAUDE.md`](CLAUDE.md).

> **Estado:** Fase 0 — Fundação técnica e esteira (DevEx). Os três módulos sobem, conversam
> entre si e a esteira de qualidade está verde. Sem regra de negócio ainda.

## Módulos

| Módulo     | Papel                                   | Stack                         | Porta |
|------------|-----------------------------------------|-------------------------------|-------|
| `gateway`  | BFF / borda (sessão, OIDC, proxy `/api`) | Kotlin · Spring Cloud Gateway | 8080  |
| `backend`  | Core de negócio (hexagonal, RLS)         | Kotlin · Spring Boot 4        | 8090  |
| `frontend` | UI (nunca vê JWT, só cookie de sessão)   | Angular 21 · Tailwind v4      | 4200  |

## Pré-requisitos

- Docker + Docker Compose
- JDK 21 (os módulos trazem o Maven Wrapper, `./mvnw`)
- Node 20 + npm

## Subindo o ambiente

```bash
# 1) Infra local (PostgreSQL, Keycloak, MinIO, Vault, Mailpit, Redis)
cp .env.example .env            # ajuste se quiser; valores são placeholders de dev
docker compose -f docker-compose.dev.yml up -d

# 2) Backend (core)        → http://localhost:8090
cd backend  && ./mvnw spring-boot:run

# 3) Gateway (BFF)         → http://localhost:8080
cd gateway  && ./mvnw spring-boot:run

# 4) Frontend (UI)         → http://localhost:4200
cd frontend && npm install && npm start
```

Abra <http://localhost:4200>: o dashboard sonda `/api/v1/ping` atravessando
**frontend → gateway → backend** e mostra o status da conexão.

### Serviços de infraestrutura

| Serviço   | Endereço                | Observação                              |
|-----------|-------------------------|-----------------------------------------|
| PostgreSQL| `localhost:5432`        | dois roles: `zion_migrator` / `zion_app` |
| Keycloak  | <http://localhost:8081> | realm do ZIon entra na Fase 1            |
| MinIO     | <http://localhost:9001> | console web                             |
| Vault     | <http://localhost:8200> | KMS / segredos (dev mode)               |
| Mailpit   | <http://localhost:8025> | catcher de e-mail                       |
| Redis     | `localhost:6379`        | store de sessão do gateway              |

## Qualidade (o que o CI roda)

```bash
# Backend / Gateway: ktlint + testes (Testcontainers) + cobertura JaCoCo
cd backend && ./mvnw verify
cd gateway && ./mvnw verify

# Frontend: eslint + prettier + testes + build
cd frontend && npm run lint && npm run format:check && npm test && npm run build
```

CI em `.gitea/workflows/` (build/lint/testes + gitleaks; SonarQube opcional via
`SONAR_ENABLED=true` + secrets `SONAR_HOST_URL`/`SONAR_TOKEN`). Os testes do backend usam
Testcontainers — o runner precisa de Docker.
