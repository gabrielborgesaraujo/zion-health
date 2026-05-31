# Documento de Visão Geral e Escopo (MVP) - V1.1

## 1. Proposta de Valor Central
Uma plataforma de telemedicina focada na centralização do histórico de saúde do paciente (carteira de saúde unificada) e no empoderamento do atendimento médico por meio de inteligência artificial. O sistema oferece ao paciente o controle total sobre seus dados médicos e medicamentos, além de um marketplace para agendamento de consultas particulares. Para o médico, atua como um consultório virtual dotado de um copiloto inteligente (IA) que transcreve e estrutura a anamnese em tempo real, otimizando o registro clínico e garantindo um atendimento seguro, em estrita conformidade com as normas do Conselho Federal de Medicina (CFM) e a Lei Geral de Proteção de Dados (LGPD).

## 2. Atores do Sistema
A plataforma adota um modelo de **Conta Única com Transição de Papéis**, permitindo que uma mesma identidade de usuário transite entre os perfis abaixo (caso possua as credenciais e aprovações necessárias).

* **Paciente (Perfil Base):** * Busca médicos de acordo com especialidades e necessidades.
    * Visualiza serviços e horários disponíveis na agenda dos profissionais.
    * Realiza o agendamento e pagamento de consultas particulares.
    * Acessa a sala de espera e a chamada de vídeo para a consulta online.
    * Gerencia sua Carteira de Saúde (registro manual de medicamentos em uso, dados médicos pregressos e alergias).
    * Controla o compartilhamento de seus dados de saúde com terceiros.
    * Acessa receitas, pedidos de exames e resumos de consultas finalizadas.
* **Médico (Perfil Especializado):** * Realiza cadastro profissional (sujeito à validação e aprovação do administrador).
    * Configura seu perfil público, serviços prestados, valores e disponibilidade de agenda.
    * Recebe e gerencia solicitações de agendamento.
    * Acessa as chamadas de vídeo das consultas.
    * Utiliza a ferramenta de Copiloto (IA) em formato de chat exclusivo durante o atendimento para auxílio na anamnese, diagnósticos e recomendações.
    * Emite receitas eletrônicas e documentos clínicos integrados (via Memed).
    * Entrega a documentação final (receita e anamnese validada) ao paciente via plataforma.
* **Administrador da Plataforma:**
    * Valida credenciais profissionais (CRM, especialidade) e aprova/rejeita o cadastro de médicos.
    * Monitora métricas globais de uso da plataforma.
    * Gerencia disputas financeiras, estornos e suporte técnico.
    * Garante a integridade dos logs de auditoria e conformidade com a LGPD.

## 3. Escopo Funcional (Épicos do MVP)

### Épico 01: Gestão de Identidade e Acesso (IAM)
* Cadastro e autenticação unificados para todos os usuários.
* Mecanismo de alternância de contexto (mudar visão de Paciente para Médico, caso aprovado).
* Fluxo de onboarding do médico (envio de documentos comprobatórios de registro profissional).

### Épico 02: Carteira de Saúde do Paciente
* Dashboard de saúde centralizado e controlado exclusivamente pelo paciente.
* Módulo de controle manual de medicamentos atuais (sem finalidade de e-commerce/compra).
* Histórico clínico autodeclarado (alergias, comorbidades, cirurgias pregressas).

### Épico 03: Marketplace de Consultas e Agendamento
* Catálogo de médicos com filtros por especialidade, preço, avaliação e horários.
* Grade de horários dinâmica gerenciada pelo médico.
* Fluxo de solicitação, confirmação e cancelamento de agendamento.

### Épico 04: Teleconsulta e Sala de Espera
* Ambiente de sala de espera virtual para o paciente aguardar o médico.
* Sistema de videoconferência estável e seguro integrado diretamente na plataforma.
* Chat textual de apoio dentro da sala de videoconferência.

### Épico 05: Copiloto Médico (Inteligência Artificial)
* Mecanismo de captura e streaming de áudio da teleconsulta *near real-time*.
* Transcrição automatizada do áudio da conversa entre médico e paciente.
* Interface de chat exclusiva e privada entre o médico e a IA (o paciente não tem acesso a esta interface).
* Geração inteligente e estruturada de propostas de anamnese, hipóteses diagnósticas e recomendações baseadas no diálogo transcorrido, aguardando validação ou edição manual do médico.

### Épico 06: Prontuário e Prescrição Digital
* Fechamento do atendimento médico com geração de resumo clínico e anamnese final.
* Integração com a API da **Memed** (Memed Sinapse) para emissão de receitas assinadas digitalmente e válidas perante a legislação brasileira.
* Disponibilização imediata dos documentos assinados no perfil do paciente após o encerramento da consulta.

### Épico 07: Gestão Financeira (Custódia e Split)
* Processamento de pagamento da consulta no momento do agendamento via gateway parceiro.
* Mecanismo de custódia financeira (*escrow*): a plataforma retém o valor pago por um período padrão de 7 dias após a realização da consulta.
* Execução automatizada do split de pagamento após o prazo de custódia, deduzindo a taxa de serviço da plataforma e repassando o saldo ao médico.

### Épico 08: Privacidade, Permissões e Auditoria
* Sistema de concessão de permissão temporária: o paciente pode autorizar um médico a visualizar sua carteira de saúde por um período determinado (com prazo de expiração automático).
* Trilha de auditoria detalhada gravando acessos a dados sensíveis de saúde, alterações em históricos e logs de atendimento.

### Épico 09: Painel Administrativo e Métricas Globais
* Módulo de análise macro da plataforma contendo indicadores de tempo médio de consultas, volume de usuários ativos (pacientes e médicos), faturamento bruto e taxa de conversão.
* Fila de aprovação de novos médicos.

## 4. Integrações Tecnológicas do MVP
* **Prescrição Eletrônica:** API Memed (Sinapse) para emissão de receitas estruturadas e válidas nacionalmente.
* **Videochamada (WebRTC):** Provedor especialista pendente (Referências: Twilio Video SDK, Daily.co ou Zoom Video SDK).
* **Gateway de Pagamento:** Provedor com suporte a split e custódia pendente (Referências: Stripe Connect, Pagar.me ou Iugu).
* **Serviços de IA (Speech-to-Text e LLM):** Motores para transcrição rápida (ex: Whisper API / AssemblyAI) e processamento de linguagem natural (ex: OpenAI GPT / Claude API) via arquitetura *near real-time*.

## 5. Requisitos Não Funcionais Críticos

### Segurança e Privacidade
* **Criptografia de Ponta a Ponta:** Todos os dados de saúde armazenados em banco de dados devem ser criptografados em repouso (AES-256) e todas as comunicações em trânsito devem utilizar HTTPS/TLS 1.3.
* **Isolamento de Dados Médicos:** Dados do histórico clínico e anamnese pertencem ao titular (paciente) e só podem ser acessados por terceiros com consentimento explícito e revogável.
* **Conformidade Legal:** Estrito alinhamento com a Lei Geral de Proteção de Dados (LGPD - Lei nº 13.709), focando nos princípios de finalidade, necessidade e segurança de dados sensíveis, além de aderência às resoluções de telemedicina do CFM.

### Desempenho e Confiabilidade
* **Latência na Videoconferência:** A transmissão de vídeo e áudio deve priorizar baixa latência e adaptação dinâmica de qualidade de acordo com a banda do usuário.
* **Disponibilidade da IA:** O processamento e geração de texto no chat do médico deve ocorrer de forma fluida (*near real-time*) para não estender o tempo útil da consulta.

### Auditoria e Rastreabilidade
* **Imutabilidade de Logs:** Logs de acessos a dados de prontuário e histórico de transações financeiras devem ser gerados em ambiente seguro e imutável para fins de auditoria jurídica.
* **Armazenamento de Histórico:** O registro consolidado da anamnese e documentos médicos validados deve ser mantido de forma perpétua (ou conforme prazo legal exigido pelo CFM) acessível ao paciente.

---
## 6. Revisão de Lacunas Identificadas (Notas para Próximas Fases)
* **Termo de Consentimento (TCLE):** Para o MVP, é mandatório criar uma feature simples de aceitação do Termo de Consentimento Livre e Esclarecido (TCLE) pelo paciente antes de iniciar a primeira teleconsulta, atendendo à exigência explícita do CFM. Isso foi incorporado como premissa implícita no Épico 04.
* **Modelo de Upload Complementar:** Caso a integração Memed falhe ou o médico precise anexar laudos externos, deve-se prever um fluxo simples de upload de arquivos PDF protegidos na sala de atendimento.