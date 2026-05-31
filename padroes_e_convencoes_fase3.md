# Documento de Padrões e Convenções (MVP) - V1.0

## 1. Estratégia de Versionamento (Git)
O projeto adotará um fluxo ágil baseado em **Trunk-Based Development** (Fluxo Simplificado), otimizado para iterações rápidas e entrega contínua.

* **`main`**: A única branch de longa duração. Representa o estado oficial e estável do software. Todo código na `main` deve ser "deployable".
* **Branches de Trabalho (Short-lived)**: Novas implementações ou correções serão feitas em branches temporárias criadas a partir da `main`.
    * `feat/nome-da-feature` (para novas funcionalidades)
    * `fix/nome-do-bug` (para correções)
    * `chore/descricao` (para atualizações de dependências, refatorações de infra)
* **Integração**: Nenhuma alteração é comitada diretamente na `main`. O código é integrado via **Pull Request (PR)**, o que obriga a passagem pela esteira de CI/CD para validação automática de testes e qualidade.

## 2. Padrões de Commit
Utilização estrita do **Conventional Commits**. Isso permite a geração automatizada de changelogs e facilita a rastreabilidade histórica do projeto.
* Formato: `<tipo>[escopo opcional]: <descrição>`
* Exemplos:
    * `feat(auth): implementa BFF com Keycloak`
    * `fix(agenda): corrige fuso horário na renderização dos slots`
    * `docs(api): atualiza swagger do módulo financeiro`

## 3. Qualidade de Código e CI/CD
Como o projeto nasce com uma forte base de engenharia de software (Clean Architecture, SOLID), a esteira de Integração Contínua (Gitea Actions) atuará como a principal barreira de qualidade.

* **Linters Automáticos:**
    * **Backend (Kotlin):** Execução do `ktlint` no pipeline. O PR falhará se houver desvios de formatação.
    * **Frontend (Angular):** Execução do `eslint` e `prettier` configurados para o ecossistema TypeScript/Angular.
* **Análise Estática (O "Revisor Virtual"):** * Integração com **SonarQube** (Self-Hosted). O pipeline enviará o código para análise de bugs, code smells, vulnerabilidades de segurança e cobertura de testes. O *Quality Gate* deve estar verde para permitir o merge na `main`.

## 4. Convenções de API REST
O backend e o frontend comunicar-se-ão seguindo os padrões RESTful maduros.
* **Nomenclatura de Endpoints:** Substantivos no plural e letras minúsculas separadas por hífen (Kebab-case). Ex: `GET /api/v1/health-records`, `POST /api/v1/appointments`.
* **Formatação de Payload JSON:** Adoção universal de `camelCase` para todas as chaves JSON em requisições e respostas, garantindo harmonia nativa com TypeScript e as convenções do Jackson no Spring Boot. Ex: `{"patientName": "João", "appointmentDate": "2026-06-01"}`.
* **Respostas HTTP:** Uso correto da semântica dos Status Codes (200 OK, 201 Created, 400 Bad Request, 401 Unauthorized, 403 Forbidden, 404 Not Found).

## 5. Convenções de Arquitetura e Código
* **Backend:** Isolamento total da regra de negócio (Core) em relação a infraestrutura e frameworks (Hexagonal/Ports & Adapters).
* **Tratamento de Exceções:** Uso de um `@ControllerAdvice` global no Spring Boot para padronizar todas as respostas de erro da API seguindo o padrão RFC 7807 (Problem Details for HTTP APIs).