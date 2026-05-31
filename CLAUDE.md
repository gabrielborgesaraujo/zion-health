# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

ZIon is a telemedicine platform (SaaS) built as a **Modular Monolith** with:
- **Backend:** Kotlin + Spring Boot (Hexagonal / Ports & Adapters architecture)
- **Frontend:** Angular + Tailwind CSS
- **Auth:** Keycloak (self-hosted) with BFF pattern — Angular never handles JWT tokens; the Spring Boot BFF manages Keycloak sessions and communicates with Angular via HttpOnly session cookies + anti-CSRF tokens
- **Database:** PostgreSQL
- **Object Storage:** MinIO (self-hosted, for medical records, PDFs, attachments)
- **CI/CD:** Gitea Actions + SonarQube (self-hosted Quality Gate)
- **Containerization:** Docker with multi-stage builds

## Architecture

### Backend (Kotlin + Spring Boot)
Strict **Hexagonal Architecture**. The business core (`domain`/`application`) must have zero dependencies on Spring, JPA, or any framework. All I/O goes through interfaces (Ports). Adapters implement the Ports.

```
src/
  domain/          ← Pure business entities and rules (no framework imports)
  application/     ← Use cases, Ports (interfaces), domain services
  adapters/
    inbound/       ← REST controllers, WebSocket handlers
    outbound/      ← JPA repos, Keycloak client, Memed client, MinIO client, payment gateway
  config/          ← Spring beans, security config, Keycloak adapter setup
```

Key external integrations are **always** behind interfaces:
- `PaymentGatewayPort` — payment processing + escrow + split
- `EPrescriptionPort` — Memed Sinapse API
- `VideoConferencePort` — WebRTC provider (TBD: Twilio/Daily.co/Zoom)
- `SpeechToTextPort` — transcription service (Whisper / AssemblyAI)
- `LLMPort` — AI copilot (OpenAI GPT / Claude API)

**Error handling:** Global `@ControllerAdvice` following RFC 7807 (Problem Details).

**Real-time:** WebSockets for AI chat streaming and waiting room status.

### Frontend (Angular)
BFF-aware: never stores or reads JWT. Relies entirely on session cookies set by the backend. Anti-CSRF token must be included in every mutating request.

**UI stack:** Angular (standalone + Signals) + **Tailwind CSS v4** + **Angular Material**.

**Don't reinvent the wheel:** never hand-write CSS or build a component for something Angular Material or Tailwind already provides.
- Use **Angular Material** components for interactive UI: inputs (`matInput`/`mat-form-field`), selects, datepicker, tables (`mat-table`), dialogs, snackbar (toasts), menus, buttons. Import Material modules granularly (only what's used).
- Use **Tailwind utilities + design tokens** for layout, spacing, color, shadow, and for elements Material doesn't cover (cards, status badges/chips, sidebar/nav, typography).
- Write manual CSS only when neither Material nor Tailwind covers the need. Align the Material theme palette to the `@theme` brand tokens — never duplicate colors in per-component SCSS.

### IAM Model
Single account with role switching. A user is always a `PACIENTE` by default. To become `MEDICO`, they submit credentials → status goes `PENDING_APPROVAL` → admin approves → Keycloak role `MEDICO` injected into session. Doctor sees a static status panel during `PENDING_APPROVAL` or `REJECTED` states but retains full patient view.

## API Conventions

- Endpoints: plural nouns, kebab-case — `GET /api/v1/health-records`, `POST /api/v1/appointments`
- JSON payloads: `camelCase` keys throughout (Jackson default, native to TypeScript)
- Standard HTTP semantics: 200 OK, 201 Created, 400, 401, 403, 404

## Git & Commit Conventions

- **Trunk-Based Development**: single long-lived `main` branch; all work in short-lived branches merged via PR
- Branch naming: `feat/name`, `fix/name`, `chore/description`
- **Conventional Commits** required: `feat(auth): implementa BFF com Keycloak`
- No direct commits to `main`; CI (Gitea Actions) must pass including SonarQube Quality Gate

## Code Quality

- **Backend linting:** `ktlint` — PRs fail on formatting deviations
- **Frontend linting:** `eslint` + `prettier` (TypeScript/Angular config)
- **Static analysis:** SonarQube self-hosted; Quality Gate must be green before merge

## Key Business Rules to Keep in Mind

- **Slot locking:** When a patient selects a time slot, it is locked for 15 minutes. If payment is not completed, the slot is released. Overbooking must be prevented under concurrency.
- **No-show policy:** 10-minute tolerance after scheduled start; doctor can declare `NO_SHOW_PACIENTE` → full payment release to doctor, no automatic refund.
- **AI Copilot is opt-in and draft-only:** AI audio capture starts **off**. Nothing the AI generates is saved to the official medical record without explicit doctor validation ("Validar e Salvar Anamnese").
- **Financial escrow:** Payment is held for 7 days post-consultation before split is executed to the doctor.
- **Document storage:** All medical records/PDFs stored encrypted in MinIO, tied to `ID_PACIENTE`.
- **Audit trail:** Soft-delete (never hard-delete) for sensitive data (comorbidities, etc.). Log access to health records and financial transactions in an immutable audit log.
- **LGPD compliance:** Health data belongs to the patient and requires explicit, revocable consent for third-party access. Time-limited permission grants with automatic expiry.
- **TCLE:** Required before the patient's first teleconsultation.
- **Memed failsafe:** If Memed API is unavailable, provide a manual PDF upload fallback.

## Security Requirements

- AES-256 encryption at rest for all health data
- HTTPS/TLS 1.3 for all communication
- Session cookies: HttpOnly, Secure, SameSite=Strict
