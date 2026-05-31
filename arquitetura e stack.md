# Documento de Arquitetura e Stack Tecnológica - V1.2

## 1. Stack Base
A plataforma adota uma stack moderna e robusta, focada em produtividade e tipagem forte, dividida entre backend e frontend independentes.

* **Backend:** Kotlin + Spring Boot. 
* **Frontend:** Angular + Tailwind CSS. 
* **Modelo de Implantação:** Ambiente conteinerizado utilizando **Docker**. A aplicação será desenhada como um Monolito Modular.

## 2. Padrões de Design e Estrutura de Código
* **Padrão de Design Principal:** Mescla de **Arquitetura Hexagonal (Ports and Adapters)** com divisão por **Módulos Funcionais**. O núcleo de negócio (Core) é totalmente isolado de frameworks e bibliotecas externas. 
* **Gestão de Integrações:** Aplicação estrita de abstrações (Interfaces/Ports) para qualquer serviço externo.
    * *Gateway de Pagamentos:* Implementado atrás de uma interface (ex: `PaymentGatewayPort`).
    * *Prescrição Digital:* Abstraído para uma interface `E-PrescriptionService`, tendo a API Memed (Sinapse) como implementação inicial.

## 3. Bancos de Dados e Armazenamento
* **Banco Relacional:** PostgreSQL. (Perfis, agendas, histórico da carteira de saúde e transações financeiras).
* **Object Storage (Self-Hosted):** MinIO. (Armazenamento de ficheiros estáticos, anexos de prontuários e PDFs gerados).

## 4. Arquitetura de Comunicação e Tempo Real
* **Teleconsulta / Videochamada:** Provedor WebRTC de terceiros (a definir), priorizando SDKs prontos.
* **Transcrição de Áudio:** Investigação inicial via provedor WebRTC. Caso não atenda, integração via WebSocket/Stream com IA específica.
* **Integração Backend-Frontend:** Comunicação via APIs RESTful documentadas. O chat da IA e o status da sala de espera utilizarão WebSockets.

## 5. Autenticação e Segurança (IAM)
* **Gestor de Identidade:** **Keycloak** (Self-Hosted) para gestão robusta de acessos (RBAC).
* **Padrão de Autenticação:** **BFF (Backend for Frontend)**. O Angular não manipula tokens JWT. O Spring Boot atua como cliente confidencial perante o Keycloak e estabelece sessão com o Angular através de **Cookies de Sessão (HttpOnly, Secure, SameSite=Strict)**.
* **Proteção Adicional:** Tokens anti-CSRF geridos em sincronia entre o Spring Security e o HttpClient do Angular.

## 6. Infraestrutura e CI/CD
* **Gestão de Código e Esteira CI/CD:** **Gitea** (Self-Hosted).
* **Imagens e Containers:** O backend e o frontend possuirão Dockerfiles otimizados (multi-stage builds).