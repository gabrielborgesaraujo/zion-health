# Documento de Requisitos de Segurança — Fase 5 (Análise e Critérios)

> **Contexto:** ZIon é uma plataforma de telemedicina que processa **dados pessoais sensíveis** (saúde — Art. 11 LGPD), **transações financeiras** (escrow + split) e **conteúdo clínico gerado por IA**. Isso eleva o nível de exigência de segurança ao patamar de saúde + fintech. Este documento mapeia os critérios de segurança por camada e os organiza num checklist priorizado, a ser aplicado **antes** da implementação do domínio.
>
> **Princípios norteadores:** Defesa em Profundidade · Menor Privilégio · Negar por Padrão (deny-by-default) · Privacy/Security by Design (LGPD Art. 46–49) · Zero Trust entre módulos.

---

## 1. Camada de Identidade e Autenticação (Keycloak + BFF)

A arquitetura BFF já é uma decisão forte (Angular nunca vê o JWT). Critérios para endurecer:

* **SEC-AUTH-01 — Cliente confidencial + PKCE:** O Spring Boot deve atuar como *confidential client* no Keycloak usando Authorization Code Flow **com PKCE**. Nunca usar Implicit Flow ou Password Grant.
* **SEC-AUTH-02 — Cookie de sessão endurecido:** `HttpOnly`, `Secure`, `SameSite=Strict`, `Path=/`, nome com prefixo `__Host-`. Sessão opaca server-side (Spring Session + Redis ou DB), **nunca** o JWT serializado no cookie.
* **SEC-AUTH-03 — Tempo de vida da sessão:** *idle timeout* curto (ex.: 15–30 min) + *absolute timeout* (ex.: 8h). Refresh do token Keycloak feito **server-side**, transparente ao Angular.
* **SEC-AUTH-04 — Rotação de sessão:** regenerar o ID de sessão no login e **a cada troca de papel** (Paciente↔Médico) e a cada elevação de privilégio (aprovação como médico) — previne *session fixation*.
* **SEC-AUTH-05 — Anti-CSRF:** *double-submit* / `XSRF-TOKEN` sincronizado entre Spring Security e `HttpClient` Angular. Token obrigatório em **todo** método mutante (POST/PUT/PATCH/DELETE). Validar `Origin`/`Referer` como camada extra.
* **SEC-AUTH-06 — Senhas e MFA:** políticas de senha e *brute-force detection* delegadas ao Keycloak. **MFA obrigatório para `ADMIN` e `MEDICO`** (acessam dados de terceiros); opcional/incentivado para paciente.
* **SEC-AUTH-07 — Verificação de e-mail e fluxo de recuperação** geridos pelo Keycloak (não reimplementar). Recuperação de senha com token de uso único e expiração curta.
* **SEC-AUTH-08 — Logout completo:** invalidar sessão BFF **e** chamar *back-channel logout* (OIDC) no Keycloak.

---

## 2. Camada de Autorização (RBAC + ABAC por objeto)

RBAC sozinho (papéis `PACIENTE`/`MEDICO`/`ADMIN`) **não basta**: o risco real aqui é **IDOR / BOLA** (médico A acessando paciente do médico B; paciente X lendo prontuário do paciente Y). É a vulnerabilidade nº 1 da OWASP API Top 10.

* **SEC-AUTHZ-01 — Deny-by-default:** toda rota exige autenticação e autorização explícita. Endpoint sem regra = bloqueado.
* **SEC-AUTHZ-02 — Autorização em nível de objeto (ownership):** *toda* leitura/escrita de recurso de saúde, agenda ou financeiro deve validar que o `subject` autenticado é dono OU tem vínculo/consentimento ativo com o recurso. Centralizar num `AuthorizationPort` no core (decisão de acesso é regra de negócio, não detalhe de framework).
* **SEC-AUTHZ-03 — Acesso médico condicionado a vínculo + consentimento:** médico só lê a Carteira de Saúde de um paciente se (a) existe consulta confirmada/em andamento entre ambos **ou** (b) há *consent grant* ativo e não expirado (Épico 08). Sem isso → 403.
* **SEC-AUTHZ-04 — Status do papel é verificado no servidor:** `PENDING_APPROVAL`/`REJECTED` **não** podem acessar ferramentas médicas (agenda, copiloto, prescrição). Validação no backend, nunca confiando no front (RN1.3/RN1.4).
* **SEC-AUTHZ-05 — Separação do contexto ativo:** o "switch" Paciente↔Médico define um *active context* na sessão; queries são escopadas a esse contexto para evitar vazamento cruzado de dados entre os dois perfis do mesmo usuário.
* **SEC-AUTHZ-06 — Backoffice isolado:** rotas `/admin/**` exigem role `ADMIN` + MFA; idealmente em *path* segregado e com auditoria reforçada.
* **SEC-AUTHZ-07 — Resposta uniforme:** retornar `404` (em vez de `403`) para recursos que o usuário não pode nem saber que existem, evitando enumeração.

---

## 3. Camada de Banco de Dados — Row-Level Security (PostgreSQL)

RLS é a rede de segurança que garante isolamento **mesmo se houver bug na aplicação** (defesa em profundidade exigida pela LGPD para dados sensíveis). É o coração do pedido.

* **SEC-RLS-01 — Habilitar RLS nas tabelas sensíveis:** `health_records`, `comorbidities`, `medications`, `allergies`, `appointments`, `anamnesis`, `prescriptions`, `consent_grants`, `financial_transactions`, `audit_log`. `ALTER TABLE ... ENABLE ROW LEVEL SECURITY` + `FORCE ROW LEVEL SECURITY` (para que nem o owner da tabela escape).
* **SEC-RLS-02 — Usuário de aplicação sem BYPASSRLS:** o role do PostgreSQL usado pela aplicação **não** pode ter `SUPERUSER`/`BYPASSRLS`. Migrations (Flyway/Liquibase) rodam com um role separado e privilegiado, isolado do runtime.
* **SEC-RLS-03 — Propagar identidade para a sessão do DB:** a cada transação, o adapter define o contexto via `SET LOCAL app.current_user_id = ...` e `SET LOCAL app.active_role = ...`. As *policies* leem `current_setting('app.current_user_id')`. Usar `SET LOCAL` (escopo de transação) para funcionar com *connection pooling* (HikariCP).
* **SEC-RLS-04 — Policies por intenção:** políticas separadas para `SELECT`, `INSERT`, `UPDATE`, `DELETE`. Ex.: paciente só vê linhas onde `patient_id = current_user_id`; médico vê linhas de pacientes com vínculo/consentimento ativo (subquery em `consent_grants`/`appointments`).
* **SEC-RLS-05 — Soft-delete na policy:** registros com `deleted_at IS NOT NULL` (comorbidades removidas — RN2.1) ficam ocultos na policy de `SELECT` da aplicação, mas permanecem na tabela para auditoria.
* **SEC-RLS-06 — `audit_log` append-only:** policy que permite `INSERT` mas **nega** `UPDATE`/`DELETE` para o role de aplicação (reforça imutabilidade — ver §6).
* **SEC-RLS-07 — Testes de RLS:** suíte de testes de integração que tenta acessos indevidos (paciente lendo paciente; médico sem vínculo) e **espera 0 linhas / erro**. RLS não testada = RLS quebrada.

> **Nota de arquitetura:** RLS **complementa**, não substitui, a autorização da aplicação (§2). A app continua a decidir e a retornar erros amigáveis (RFC 7807); o RLS é o último cinto de segurança.

---

## 4. Proteção de Dados em Repouso e em Trânsito

* **SEC-DATA-01 — Criptografia de campo (application-level):** AES-256-GCM para os campos clínicos mais sensíveis (texto da anamnese, comorbidades, alergias, medicamentos) **antes** de persistir — além da criptografia de disco. Garante que um dump do banco não exponha o conteúdo clínico.
* **SEC-DATA-02 — Gestão de chaves (KMS):** chaves fora do banco e fora do código. Usar um KMS / Vault (ex.: HashiCorp Vault self-hosted) com rotação de chaves e *envelope encryption*. Nunca chave hardcoded ou em `application.yaml`.
* **SEC-DATA-03 — TLS 1.3 ponta a ponta:** HTTPS obrigatório (HSTS com `preload`), incl. tráfego interno entre módulos, PostgreSQL (`sslmode=verify-full`), MinIO e Keycloak. Redirecionar 80→443.
* **SEC-DATA-04 — Pseudonimização em não-produção:** ambientes de dev/test/CI **nunca** usam dados reais de saúde; mascaramento/sintetização obrigatórios (LGPD).
* **SEC-DATA-05 — Minimização e mascaramento em logs:** CPF, dados clínicos e PII jamais em logs de aplicação. Mascarar/omitir; usar IDs opacos.
* **SEC-DATA-06 — Retenção e expurgo:** definir TTL por categoria (dados clínicos = retenção legal CFM/perpétua; dados de pagamento conforme regulação; sessões/logs técnicos = curto). Rotina de expurgo do que excede.

---

## 5. Object Storage (MinIO) — Documentos e Prontuários

* **SEC-MINIO-01 — Buckets privados:** nada público. Acesso somente via aplicação.
* **SEC-MINIO-02 — URLs pré-assinadas de curta duração:** entrega de PDFs (receita Memed, anamnese, laudos) por *presigned URL* com expiração curta (ex.: 1–5 min) e gerada **somente após** a checagem de autorização do §2/§3. Nunca expor o objeto diretamente.
* **SEC-MINIO-03 — Criptografia no storage:** SSE habilitado (SSE-KMS) + objetos atrelados a `ID_PACIENTE` no path/metadata (RN6.2).
* **SEC-MINIO-04 — Validação de upload (failsafe Memed / laudos):** validar *content-type* real (magic bytes, não só extensão), limite de tamanho, *antivírus scan* (ex.: ClamAV) e rejeitar conteúdo ativo. Gerar nome de objeto server-side (não confiar no nome do cliente).
* **SEC-MINIO-05 — Versionamento + Object Lock:** para documentos clínicos validados (retenção legal/imutabilidade), considerar *Object Lock* (WORM).

---

## 6. Auditoria, Imutabilidade e Rastreabilidade

* **SEC-AUDIT-01 — Trilha de auditoria de dados sensíveis:** registrar *quem*, *o quê*, *quando*, *de onde* (IP/User-Agent), *contexto* (qual consulta/consent grant autorizou) em todo acesso/alteração de prontuário e transação financeira (Épico 08 / RNF Auditoria).
* **SEC-AUDIT-02 — Append-only real:** tabela de auditoria sem `UPDATE`/`DELETE` para a app (ver SEC-RLS-06). Para imutabilidade jurídica forte, *hash chaining* (cada registro encadeia o hash do anterior) e/ou *export* periódico para storage WORM.
* **SEC-AUDIT-03 — Registro do aceite legal:** persistir data/hora/IP do aceite dos Termos/Política (RN1.1-RN03) e do **TCLE** antes da 1ª teleconsulta (RN4.1-RN02) — prova de consentimento CFM/LGPD.
* **SEC-AUDIT-04 — Eventos de segurança:** logar login/logout, falhas de auth, troca de papel, aprovação/rejeição de médico, concessão/revogação de consentimento, geração de presigned URL.
* **SEC-AUDIT-05 — Sem PII no claro nos logs de auditoria:** referenciar por IDs; o conteúdo sensível fica nas tabelas cifradas, a auditoria registra o *acesso* a ele.

---

## 7. Privacidade e Consentimento (LGPD — Épico 08)

* **SEC-LGPD-01 — Consent grant com expiração automática:** modelar `consent_grants (grantor_patient_id, grantee_doctor_id, scope, granted_at, expires_at, revoked_at)`. Acesso só válido enquanto `now() < expires_at AND revoked_at IS NULL` — verificado em §2 e §3.
* **SEC-LGPD-02 — Revogação imediata:** paciente revoga a qualquer momento; efeito instantâneo (invalida grants e qualquer cache de autorização).
* **SEC-LGPD-03 — Finalidade e necessidade:** cada acesso amarrado a uma finalidade (consulta X, grant Y). Médico sem consulta/grant ativo não acessa — princípio da necessidade.
* **SEC-LGPD-04 — Direitos do titular:** endpoints para exportação dos dados (portabilidade) e relatório de "quem acessou meus dados" (derivado da auditoria).
* **SEC-LGPD-05 — Base legal documentada:** mapear base legal por categoria de dado (consentimento p/ compartilhamento; execução de contrato p/ atendimento; obrigação legal p/ retenção CFM).

---

## 8. Tempo Real (WebSocket) e Copiloto de IA

* **SEC-WS-01 — Autenticação/autorização no handshake:** WebSocket (chat IA, sala de espera) autenticado pela sessão BFF e **autorizado por consulta**: só os participantes daquela consulta entram naquele canal.
* **SEC-WS-02 — Isolamento do canal da IA:** o chat médico↔IA é privado ao médico; o paciente **nunca** recebe esse stream (RN do Épico 05). Segregar tópicos/salas por papel.
* **SEC-WS-03 — Consentimento de gravação:** captura de áudio inicia **desligada** (opt-in, RN5.1); paciente é notificado visualmente quando a IA está ativa (RN5.1-RN02). Registrar em auditoria os intervalos de gravação.
* **SEC-WS-04 — Áudio efêmero:** stream de áudio para STT não é persistido por padrão; se houver buffer, é cifrado e descartado após transcrição. Definir política explícita de retenção do áudio bruto (idealmente: não reter).
* **SEC-WS-05 — Validação humana antes de persistir:** nada gerado pela IA entra no prontuário oficial sem o clique "Validar e Salvar Anamnese" (RN5.3). O rascunho da IA vive em área temporária, não no `health_records`.
* **SEC-WS-06 — Rate limit / backpressure** nos canais para evitar abuso e DoS de recursos de IA.

---

## 9. Segurança das Integrações Externas (Ports & Adapters)

A abstração por Ports já isola os SDKs; os critérios abaixo vivem nos adapters.

* **SEC-INT-01 — Pagamento (escrow/split):**
  * Validar **assinatura HMAC dos webhooks** do gateway; rejeitar não assinados.
  * **Idempotência** no processamento de webhooks e cobranças (idempotency key) — previne dupla cobrança/dupla liberação.
  * Estado financeiro (lock de slot 15 min, escrow 7 dias, split, no-show) controlado **no servidor**; nunca confiar em valor/preço vindo do cliente.
  * Concorrência de slot/overbooking (RN3.3-RN04): lock pessimista ou *constraint* de exclusão (`EXCLUDE USING gist` com `tstzrange`) no banco — não só lógica de app.
* **SEC-INT-02 — LLM / Copiloto (envio de dados sensíveis a terceiro):**
  * Tratar o conteúdo enviado ao LLM como **transferência de dado sensível** → exige base legal e, idealmente, contrato/DPA com o provedor; preferir provedores com *no-training/no-retention*.
  * Minimizar/pseudonimizar o que vai ao prompt; *prompt injection* não pode levar a vazamento ou ação indevida (a IA é draft-only, o que já limita o impacto).
* **SEC-INT-03 — Memed:** credenciais via KMS; validar a origem do iframe (`frame-ancestors`/`sandbox`); failsafe de upload manual sob as mesmas regras do §5.
* **SEC-INT-04 — Segredos das integrações:** todos via Vault/KMS, injetados em runtime; nunca em `application.yaml`, repositório ou imagem Docker.
* **SEC-INT-05 — Timeouts/circuit breaker/retry** com *backoff* em todos os adapters externos (resiliência = segurança de disponibilidade).

---

## 10. Segurança de API e Aplicação

* **SEC-API-01 — Validação de entrada estrita:** Bean Validation em todos os DTOs de entrada; *allowlist*, não *blocklist*. Validar CPF (RN1.1-RN02), tamanhos, formatos.
* **SEC-API-02 — Saída segura / sem over-posting:** DTOs explícitos de entrada e saída (nunca expor entidade JPA direto); evitar *mass assignment*.
* **SEC-API-03 — Rate limiting / throttling:** por IP e por usuário, especialmente em login, recuperação de senha, busca no marketplace e endpoints de IA.
* **SEC-API-04 — Headers de segurança:** CSP estrita (atenção ao iframe Memed e SDK de vídeo), `X-Content-Type-Options: nosniff`, `X-Frame-Options`/`frame-ancestors`, `Referrer-Policy`, HSTS.
* **SEC-API-05 — CORS restritivo:** apenas a origem do frontend; `credentials: true` só para essa origem.
* **SEC-API-06 — RFC 7807 sem vazamento:** o `@ControllerAdvice` global nunca expõe stack trace, SQL, ou detalhe interno ao cliente.
* **SEC-API-07 — Versionamento e descontinuação seguros** (`/api/v1`).

---

## 11. Infraestrutura, CI/CD e Containers

* **SEC-INFRA-01 — Gestão de segredos no pipeline (Gitea):** segredos no cofre do CI, nunca em texto no repo; *.env e chaves no `.gitignore`. (⚠️ o repo ainda **não** é um git repo — inicializar com `.gitignore` adequado antes do primeiro commit.)
* **SEC-INFRA-02 — SAST + Quality Gate:** SonarQube com regras de *security hotspots* ativas; Quality Gate bloqueia merge (já previsto nos padrões).
* **SEC-INFRA-03 — SCA (dependências):** *dependency scanning* (OWASP Dependency-Check / Trivy / Renovate) no pipeline; falhar build com CVE crítico.
* **SEC-INFRA-04 — Container scanning + imagens mínimas:** scan das imagens; base *distroless*/slim; **rodar como usuário não-root**; *read-only filesystem* onde possível.
* **SEC-INFRA-05 — Secret scanning:** *pre-commit hook* + scan no CI (gitleaks/trufflehog) para impedir credenciais commitadas.
* **SEC-INFRA-06 — Segregação de rede:** PostgreSQL, MinIO, Keycloak e Vault não expostos publicamente; só o BFF/gateway na borda.
* **SEC-INFRA-07 — Backups cifrados e testados:** backup do Postgres/MinIO cifrado, com teste periódico de restauração e *retention* alinhada à LGPD.
* **SEC-INFRA-08 — Hardening do Keycloak self-hosted:** atrás de proxy, admin console não público, realm/clients com escopos mínimos.

---

## 12. Papel do Módulo `gateway` (= BFF Keycloak)

**Decisão:** o módulo `gateway` é o **BFF** — o ponto de borda que fala com o Keycloak e estabelece a sessão com o Angular. O `backend` é o **core de negócio interno** (domínio, casos de uso, RLS, integrações), não exposto diretamente à internet. Isso define onde cada controle vive:

* **No `gateway` (BFF / borda):**
  * Cliente confidencial OIDC + PKCE perante o Keycloak (SEC-AUTH-01).
  * Emissão/validação da sessão opaca e do cookie `__Host-` endurecido (SEC-AUTH-02/03/04).
  * Anti-CSRF, validação de `Origin`/`Referer` (SEC-AUTH-05).
  * Rate limiting de borda, CORS, headers de segurança/CSP, HSTS (SEC-API-03/04/05).
  * Tradução sessão→identidade: injeta `current_user_id`/roles/active-context nas chamadas ao `backend`.
  * Logout BFF + back-channel logout (SEC-AUTH-08).
* **No `backend` (core interno):**
  * Autorização por objeto/ownership (`AuthorizationPort`) e regras de consentimento (§2, §7).
  * Propagação de identidade para o PostgreSQL e RLS (§3).
  * Criptografia de campo, integrações (pagamento, Memed, LLM, MinIO), auditoria (§4–§9).

* **SEC-BFF-01 — Backend como OAuth2 Resource Server:** o `backend` valida o **access token JWT** repassado pelo gateway (assinatura via JWKS do Keycloak, `iss`/`aud`/`exp`/scopes) — **não** confia num header de identidade simples vindo do gateway. O gateway, que detém a sessão, anexa o token Keycloak na chamada ao backend; o backend re-extrai `sub`/roles/scopes do token validado, re-aplica autorização por objeto e RLS. Canal em rede privada + mTLS entre os dois. Zero Trust mesmo internamente — o gateway não vira um *confused deputy*.
* **SEC-BFF-02 — Backend não exposto:** apenas o `gateway` na borda; o `backend`, PostgreSQL, MinIO, Keycloak e Vault em rede segregada (SEC-INFRA-06).
* **SEC-BFF-03 — Propagação de contexto confiável:** o `active context` (Paciente vs Médico) e roles efetivas são derivados da sessão no gateway e transportados de forma assinada/íntegra até o `backend`, que os usa para escopar queries e RLS (SEC-AUTHZ-05, SEC-RLS-03).

---

## 13. Checklist Priorizado

Prioridade: **P0** = fundação, decidir/implementar antes de tocar em dado real · **P1** = antes do MVP ir a usuários · **P2** = endurecimento/maturidade.

### P0 — Fundação (fazer antes do domínio)
- [ ] SEC-AUTH-01/02/03 — BFF confidential + PKCE, cookie endurecido, timeouts de sessão
- [ ] SEC-AUTH-05 — Anti-CSRF em todo método mutante
- [ ] SEC-AUTHZ-01/02 — Deny-by-default + `AuthorizationPort` de ownership no core
- [ ] SEC-RLS-01/02/03 — RLS habilitada nas tabelas sensíveis, role app sem BYPASSRLS, contexto via `SET LOCAL`
- [ ] SEC-DATA-02/03 — KMS/Vault para chaves e segredos; TLS 1.3 ponta a ponta
- [ ] SEC-LGPD-01 — Modelo de `consent_grants` com expiração
- [ ] SEC-AUDIT-01/02 — Trilha de auditoria append-only desde o início
- [ ] SEC-INFRA-01/05 — git init com `.gitignore` correto + secret scanning antes do 1º commit
- [ ] SEC-BFF-01/02/03 — Canal de confiança gateway↔backend (mTLS/token de serviço), backend não exposto, contexto íntegro

### P1 — Antes do MVP em produção
- [ ] SEC-AUTH-04/06/08 — Rotação de sessão, MFA para MEDICO/ADMIN, logout back-channel
- [ ] SEC-AUTHZ-03/04/05 — Acesso médico por vínculo+consentimento; status do papel server-side; isolamento de contexto
- [ ] SEC-RLS-04/05/06/07 — Policies por intenção, soft-delete, audit append-only, **testes de RLS**
- [ ] SEC-DATA-01/05 — Criptografia de campo dos dados clínicos; mascaramento em logs
- [ ] SEC-MINIO-01/02/03/04 — Buckets privados, presigned URLs, SSE, validação de upload
- [ ] SEC-AUDIT-03 — Registro de aceite Termos + TCLE
- [ ] SEC-LGPD-02/03 — Revogação imediata + finalidade/necessidade
- [ ] SEC-WS-01/02/03/05 — Auth no WS, isolamento do canal IA, consentimento de gravação, validação humana
- [ ] SEC-INT-01 — Webhooks de pagamento assinados + idempotência + anti-overbooking no banco
- [ ] SEC-INT-02 — DPA/no-retention no LLM + minimização do prompt
- [ ] SEC-API-01/03/04/05/06 — Validação, rate limit, headers, CORS, erros sem vazamento
- [ ] SEC-INFRA-02/03/04 — SonarQube security, SCA, container scan + non-root

### P2 — Endurecimento e maturidade
- [ ] SEC-AUTHZ-07 — 404 vs 403 para anti-enumeração
- [ ] SEC-DATA-04/06 — Pseudonimização em não-prod; políticas de retenção/expurgo
- [ ] SEC-MINIO-05 — Object Lock (WORM) para documentos validados
- [ ] SEC-AUDIT-02 (forte) — Hash chaining / export WORM da auditoria
- [ ] SEC-LGPD-04/05 — Portabilidade, relatório de acessos, mapa de base legal
- [ ] SEC-WS-04/06 — Política de áudio efêmero + rate limit nos canais
- [ ] SEC-INT-03/05 — Hardening Memed/iframe, circuit breakers
- [ ] SEC-INFRA-06/07/08 — Segregação de rede, backups testados, hardening Keycloak
- [ ] Pentest / *threat modeling* (STRIDE) por épico antes do go-live

---

## 14. Top 5 Riscos (se nada for feito)

1. **BOLA/IDOR** — vazamento de prontuário entre pacientes/médicos. *Mitigação:* §2 + §3 (RLS).
2. **Dump de banco expõe dados clínicos** — disco cifrado não basta. *Mitigação:* SEC-DATA-01 (criptografia de campo) + KMS.
3. **Fraude financeira** — webhook forjado libera escrow / dupla cobrança / overbooking. *Mitigação:* SEC-INT-01.
4. **Vazamento de dado sensível para o LLM** sem base legal. *Mitigação:* SEC-INT-02 + SEC-WS-04/05.
5. **Falha de consentimento/auditoria** — não provar quem acessou e sob qual base → exposição LGPD/CFM. *Mitigação:* §6 + §7.
