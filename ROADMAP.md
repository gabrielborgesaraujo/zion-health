# 🗺️ Roadmap de Desenvolvimento — Plataforma ZIon

> Plataforma de telemedicina (SaaS) — Monólito Modular, Arquitetura Hexagonal.
> Documento derivado de: `visao_geral_e_escopo_mvp.md`, `arquitetura e stack.md`,
> `padroes_e_convencoes_fase3.md`, `requisitos_fase4_parte1/2/3_*.md`,
> `requisitos_fase5_seguranca.md` e `CLAUDE.md`.

## Estado atual do repositório

Já existem três módulos com *scaffold* inicial e o git está inicializado:

| Módulo | Papel | Stack |
|---|---|---|
| `gateway` | **BFF / borda** — fala com o Keycloak, mantém a sessão, único exposto à internet | Kotlin + Spring Boot |
| `backend` | **Core de negócio interno** — domínio, casos de uso, RLS, integrações; OAuth2 Resource Server | Kotlin + Spring Boot |
| `frontend` | UI — nunca vê JWT, só cookie de sessão + anti-CSRF | Angular + Tailwind v4 + Material |

> O que existe hoje é esqueleto (Spring Initializr / Angular CLI). As fases abaixo
> preenchem esses módulos com fundação, segurança e os 9 épicos do MVP.

---

## Princípios que guiam a ordem das fases

1. **Segurança é fundação, não acabamento.** O doc de Fase 5 define um checklist
   **P0 → P1 → P2**; os itens **P0 devem existir antes de tocar em dado real**
   (BFF+PKCE, RLS, `AuthorizationPort`, consent model, auditoria append-only, KMS).
   O roadmap respeita essa ordem.
2. **Fatias verticais.** Cada épico entrega um fluxo ponta a ponta (gateway → backend →
   frontend → testes), não camadas isoladas.
3. **Ports first.** Toda integração externa (pagamento, vídeo, Memed, STT, LLM, MinIO)
   entra como interface (Port) com adaptador *fake/sandbox* antes do provedor real.
4. **Core isolado de framework.** `domain`/`application` sem Spring/JPA — regra do projeto.
5. **Trunk-based + Quality Gate.** Toda fase só fecha com CI verde (ktlint, eslint/prettier,
   SonarQube) e cobertura crescente rumo a >80%. Nada de commit direto na `main`.

---

## Fase 0 — Fundação técnica e esteira (DevEx)

**Objetivo:** os três módulos sobem localmente, conversam entre si e a esteira de qualidade
está verde. Sem regra de negócio ainda.

- **Infra local:** `docker-compose.dev` com PostgreSQL, Keycloak, MinIO, Vault (KMS) e mail catcher.
- **Backend/Gateway:** consolidar pacotes hexagonais (`domain`, `application`,
  `adapters/inbound`, `adapters/outbound`, `config`); `@ControllerAdvice` global RFC 7807;
  OpenAPI/Swagger; logs estruturados + Actuator.
- **Migrations:** Flyway com **dois roles PostgreSQL** — um privilegiado p/ migrations, um de
  runtime **sem `BYPASSRLS`/`SUPERUSER`** (pré-requisito de RLS — SEC-RLS-02).
- **Frontend:** shell de layout acessível (sidebar/nav), Tailwind v4 `@theme` com tokens da
  marca, Nunito + Material Symbols Rounded, **dark mode** e base WCAG 2.2 AA
  (skills `zion-design-system` e `wcag-healthcare`).
- **CI/CD (Gitea Actions):** build + ktlint + eslint/prettier + testes + **SonarQube Quality
  Gate**; **secret scanning** (gitleaks) e `.gitignore` correto (SEC-INFRA-01/05).

**Saída:** `docker compose up` sobe tudo; um endpoint stub responde do frontend → gateway →
backend; PR de exemplo passa na esteira.

---

## Fase 1 — Núcleo de Segurança (P0) — *gateway ↔ backend*

**Cobre:** Fase 5 checklist **P0** · Épico 01 (base) · `arquitetura e stack.md` §5.

> Esta é a fase mais importante. Nada de dado clínico antes dela.

- **BFF no `gateway`:** *confidential client* OIDC + **PKCE** (SEC-AUTH-01); sessão opaca
  server-side (Spring Session); cookie `__Host-` `HttpOnly+Secure+SameSite=Strict`
  (SEC-AUTH-02); *idle*/*absolute timeout* (SEC-AUTH-03); **anti-CSRF** em todo método mutante
  + checagem `Origin`/`Referer` (SEC-AUTH-05).
- **Confiança gateway↔backend:** `backend` como **OAuth2 Resource Server** validando JWT do
  Keycloak via JWKS; canal em rede privada + **mTLS**; Zero Trust interno (SEC-BFF-01/02/03).
- **Autorização no core:** `AuthorizationPort` com **deny-by-default** e ownership por objeto
  (SEC-AUTHZ-01/02) — a decisão de acesso é regra de negócio.
- **RLS no PostgreSQL:** habilitar nas tabelas sensíveis, propagar identidade via
  `SET LOCAL app.current_user_id` (SEC-RLS-01/03) — funciona com pool (HikariCP).
- **Segredos:** KMS/Vault para chaves e credenciais; nada em `application.yaml` (SEC-DATA-02).
- **Auditoria append-only** e **modelo `consent_grants`** (com `expires_at`/`revoked_at`)
  criados desde já (SEC-AUDIT-01/02, SEC-LGPD-01).

**Saída:** login via Keycloak estabelece sessão por cookie; uma rota protegida exige sessão +
CSRF; RLS bloqueia acesso cruzado em teste de integração; auditoria registra o acesso.

---

## Fase 2 — Identidade, Conta Única e Backoffice (Épico 01)

**Cobre:** Features 1.1–1.5 · SEC-AUTHZ-04 · SEC-AUDIT-03.

- **Registo de paciente** (Nome, CPF, e-mail, senha) com validação de CPF e unicidade
  (RN1.1); **aceite de Termos** com data/hora/IP auditados (SEC-AUDIT-03).
- **Progressive profiling:** nascimento/telefone/endereço só obrigatórios no 1º agendamento (1.2).
- **Solicitação de perfil médico** (UF/CRM, especialidade, RQE, upload do CRM) → `PENDING_APPROVAL` (1.3).
- **Alternância de contexto** Paciente↔Médico com **rotação de sessão** na troca de papel
  (SEC-AUTH-04, SEC-AUTHZ-05); painel de status estático p/ `PENDING_APPROVAL`/`REJECTED` (1.4).
- **Backoffice de aprovação** (fila, aprovar→injeta role `MEDICO`, rejeitar→justificativa
  obrigatória + e-mail) (1.5); rotas `/admin/**` exigem `ADMIN` + MFA (SEC-AUTHZ-06).

**Saída:** usuário cadastra → pede perfil médico → admin aprova → passa a alternar contextos;
status do papel validado **no servidor**.

---

## Fase 3 — Carteira de Saúde do Paciente (Épico 02)

**Cobre:** Features 2.1–2.3 · SEC-DATA-01 · SEC-RLS-04/05 · SEC-LGPD.

- **Comorbidades (CID-10)** via autocomplete; cada uma com data; remoção por **soft-delete**
  em log (RN2.1 + SEC-RLS-05).
- **Medicações em uso** (texto estruturado: nome/dosagem/frequência) com toggle "Suspenso" (2.2).
- **Alergias** (tags) com destaque visual no topo do prontuário do médico (2.3).
- **Criptografia de campo (AES-256-GCM)** nos dados clínicos antes de persistir (SEC-DATA-01);
  RLS por intenção (SELECT/INSERT/UPDATE/DELETE) e testes de RLS (SEC-RLS-04/07).

**Saída:** paciente gere sua carteira de saúde; dados clínicos cifrados em repouso; acesso
auditado; nenhum vazamento cruzado nos testes de RLS.

---

## Fase 4 — Marketplace e Agendamento (Épico 03)

**Cobre:** Features 3.1–3.3 · SEC-INT-01 (anti-overbooking) · SEC-API-03.

- **Catálogo de serviços do médico** (nome, descrição, duração, valor; retorno = R$0) (3.1).
- **Disponibilidade base** (jornada semanal + dias de exceção) (3.2).
- **Motor dinâmico de slots:** calcula horários que comportam a duração escolhida sem invadir
  bloqueios/consultas (RN3.1).
- **Lock temporário de 15 min** ao selecionar slot; libera se não pagar (RN3.2/3.3).
- **Anti-overbooking** no banco: lock pessimista ou `EXCLUDE USING gist` com `tstzrange`
  (RN3.3-RN04 + SEC-INT-01) — não confiar só na lógica de app.

**Saída:** paciente escolhe médico/serviço, vê slots válidos, reserva por 15 min; teste de
concorrência prova ausência de overbooking.

---

## Fase 5 — Pagamento, Escrow e Split (Épico 07)

**Cobre:** Épico 07 · SEC-INT-01.

- `PaymentGatewayPort` + adaptador **sandbox** (cartão/PIX), depois provedor real
  (Stripe Connect / Pagar.me / Iugu).
- **Pagamento no agendamento** → consulta `CONFIRMADA`; preço/estado **sempre no servidor**.
- **Webhooks** com validação de **assinatura HMAC** + **idempotência** (SEC-INT-01).
- **Escrow:** retenção de 7 dias pós-consulta; **split automático** depois, deduzindo a taxa.
- Cancelamento/estorno conforme política.

**Saída:** agendar → pagar (sandbox) → confirmar; escrow e split simulados; webhooks à prova
de replay/dupla cobrança.

---

## Fase 6 — Teleconsulta e Sala de Espera (Épico 04)

**Cobre:** Features 4.1–4.2 · SEC-WS-01 · RN no-show/TCLE.

- `VideoConferencePort` + provedor WebRTC (Twilio/Daily/Zoom — *a definir*).
- **Sala de espera** com status e timer via **WebSocket autenticado por consulta** (SEC-WS-01);
  botão "Entrar" liberado **10 min antes** (RN4.1).
- **TCLE** obrigatório antes da 1ª teleconsulta, com aceite auditado (RN4.1-RN02 + SEC-AUDIT-03).
- **No-show:** tolerância de 10 min → "Declarar Não Comparecimento" → status `NO_SHOW_PACIENTE`,
  repasse ao médico, sem estorno automático (4.2).
- **Chat textual** de apoio dentro da sala.

**Saída:** consulta ponta a ponta (espera → vídeo → chat → encerrar), com fluxos de TCLE e no-show.

---

## Fase 7 — Prontuário, Prescrição e Entrega (Épico 06)

**Cobre:** Features 6.1–6.2 · SEC-MINIO-* · SEC-INT-03.

- `E-PrescriptionService` (Port) + **Memed Sinapse** (iframe/componente) com assinatura
  ICP-Brasil/CFM (6.1).
- **Failsafe Memed:** upload manual de PDF com validação de *magic bytes*, tamanho, antivírus
  e nome gerado no servidor (RN6.1-RN03 + SEC-MINIO-04).
- **Encerramento:** compila Anamnese validada + Receita; guarda no **MinIO cifrado (SSE-KMS)**
  atrelado a `ID_PACIENTE`; **buckets privados + presigned URLs curtas** só após autorização
  (SEC-MINIO-01/02/03).
- Notificação ao paciente de documentos disponíveis (6.2).

**Saída:** médico emite prescrição (Memed ou fallback), finaliza consulta e o paciente recebe
o pacote documental cifrado na carteira de saúde.

---

## Fase 8 — Copiloto Médico de IA (Épico 05)

**Cobre:** Features 5.1–5.3 · SEC-WS-02/03/04/05 · SEC-INT-02.

> Tudo **opt-in** e **draft-only** — nada entra no prontuário oficial sem validação humana.

- `SpeechToTextPort` (Whisper/AssemblyAI) e `LLMPort` (Claude API/GPT) — usar skill `claude-api`.
- Captura de áudio **começa desligada**; médico ativa/pausa; paciente é notificado
  visualmente quando ativa (RN5.1 + SEC-WS-03).
- Transcrição *near real-time* via WebSocket; painel lateral estrutura a anamnese (5.2).
- **Canal IA isolado** ao médico (paciente nunca recebe o stream — SEC-WS-02).
- **Áudio efêmero** (não persistir o bruto — SEC-WS-04); ao LLM, dados minimizados/pseudonimizados
  com base legal/DPA (SEC-INT-02).
- **"Validar e Salvar Anamnese"** é a única porta para o prontuário oficial (RN5.3 + SEC-WS-05).

**Saída:** consulta com áudio opt-in gera anamnese em streaming; nada persiste sem validação.

---

## Fase 9 — Privacidade, Auditoria e Painel Admin (Épicos 08 e 09)

**Cobre:** Épicos 08/09 · SEC-LGPD-02/03/04 · SEC-AUTHZ-03.

- **Consent grants** com expiração automática e **revogação imediata**; acesso médico só com
  vínculo (consulta) **ou** grant ativo (SEC-AUTHZ-03, SEC-LGPD-01/02/03).
- **Direitos do titular:** exportação de dados (portabilidade) e relatório "quem acessou meus
  dados" derivado da auditoria (SEC-LGPD-04).
- **Painel admin:** métricas globais (tempo médio de consulta, usuários ativos, faturamento,
  conversão) + fila de aprovação consolidada (Épico 09).

**Saída:** paciente controla compartilhamento com expiry/revogação; admin enxerga a operação.

---

## Fase 10 — Endurecimento (P2), Não-Funcionais e Go-Live

**Cobre:** Fase 5 checklist **P2** · RNFs.

- **Segurança P2:** 404 vs 403 anti-enumeração (SEC-AUTHZ-07); retenção/expurgo e
  pseudonimização em não-prod (SEC-DATA-04/06); Object Lock WORM p/ documentos validados
  (SEC-MINIO-05); hash chaining/export WORM da auditoria (SEC-AUDIT-02 forte).
- **Infra:** segregação de rede, backups cifrados **testados**, hardening do Keycloak,
  container scan + non-root, SCA de dependências (SEC-INFRA-03/04/06/07/08).
- **API:** rate limiting, CSP/HSTS/headers, CORS restritivo (SEC-API-03/04/05).
- **Qualidade:** auditoria **WCAG 2.2 AA** completa, responsividade, i18n (pt-BR);
  cobertura **>80%**; **threat modeling (STRIDE) por épico + pentest** antes do go-live.

**Saída:** Quality Gate verde, security review sem findings altos, checklist P0/P1/P2 fechado.

---

## Visão resumida (dependências)

```
Fase 0  Fundação/CI
Fase 1  Núcleo de Segurança P0 (BFF, RLS, authz, consent, auditoria)  ← bloqueia tudo
Fase 2  Identidade + Backoffice (Épico 01)
Fase 3  Carteira de Saúde (Épico 02)
Fase 4  Marketplace/Agendamento (Épico 03) ─┐
Fase 5  Pagamento/Escrow/Split (Épico 07) ──┘ (4→5 acoplados)
Fase 6  Teleconsulta (Épico 04)   (depende de 4/5)
Fase 7  Prontuário/Prescrição (Épico 06)  (fecha a consulta)
Fase 8  Copiloto IA (Épico 05)   (depende de 6/7)
Fase 9  Privacidade + Admin (Épicos 08/09)
Fase 10 Endurecimento P2 + RNFs + Go-Live
```

## Sugestão de corte do MVP

Um MVP comercializável = **Fases 0 → 7** (cadastro/login seguro → carteira de saúde →
agendamento pago → teleconsulta → prontuário/prescrição). **Copiloto IA (8)**,
**portabilidade/admin avançado (9)** e parte do **endurecimento P2 (10)** podem ser evolução
pós-lançamento — desde que os itens de segurança **P0 (Fase 1)** e os **P1** tocados em cada
fase estejam fechados.

## Temas transversais (todas as fases)

- **Segurança em profundidade:** BFF, mTLS gateway↔backend, RLS, criptografia de campo,
  consent + auditoria append-only.
- **Ports first:** pagamento, vídeo, Memed, STT, LLM, MinIO sempre atrás de interface com
  fake/sandbox antes do provedor real.
- **Testes:** unitários no core hexagonal + integração nos adapters + **testes de RLS**;
  subir cobertura continuamente.
- **Design system:** Angular Material + tokens Tailwind, dark mode, WCAG 2.2 AA — nunca
  reinventar componente que Material/Tailwind já oferecem.
