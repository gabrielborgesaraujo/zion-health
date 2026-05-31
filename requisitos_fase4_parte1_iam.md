# Documento de Requisitos e Features - Fase 4 (Parte 1)

## Épico 01: Gestão de Identidade e Acesso (IAM)

### Feature 1.1: Registo de Conta Base (Paciente)
**Descrição:** Como um visitante não autenticado, quero criar uma conta na plataforma para poder procurar médicos e gerir a minha saúde.
**Regras de Negócio:**
* **RN01:** O registo inicial requer apenas: Nome Completo, CPF, E-mail e Senha.
* **RN02:** O sistema deve validar a formatação e integridade matemática do CPF. CPFs duplicados não são permitidos.
* **RN03:** O utilizador deve aceitar explicitamente os Termos de Uso e Política de Privacidade (conformidade LGPD). A data, hora e IP do aceite devem ser registados (Auditoria).
* **RN04:** O registo cria a identidade no Keycloak e o perfil base (Paciente) no banco de dados da aplicação.

### Feature 1.2: Enriquecimento de Perfil (Progressive Profiling)
**Descrição:** Como um paciente, quero completar o meu perfil apenas quando necessário, para não perder tempo no registo inicial.
**Regras de Negócio:**
* **RN01:** Os campos Data de Nascimento, Telefone (WhatsApp) e Endereço Completo devem ser solicitados e tornam-se obrigatórios apenas no momento em que o paciente tenta realizar o seu primeiro agendamento/pagamento.

### Feature 1.3: Solicitação de Perfil Médico
**Descrição:** Como um utilizador autenticado (Paciente), quero submeter as minhas credenciais profissionais para poder atuar como Médico na plataforma.
**Regras de Negócio:**
* **RN01:** O utilizador acede à área "Quero ser Médico" e preenche: UF do CRM, Número do CRM, Especialidade, RQE (se aplicável) e faz o upload da foto/PDF do CRM.
* **RN02:** Ao submeter, o status do perfil médico passa para `PENDING_APPROVAL`.
* **RN03:** O utilizador com status `PENDING_APPROVAL` não aparece nas buscas do Marketplace e não tem acesso às ferramentas de agenda ou copiloto (IA).

### Feature 1.4: Alternância de Contexto (Paciente <-> Médico)
**Descrição:** Como um médico aprovado, quero poder alternar a minha visão na plataforma entre o meu painel de saúde pessoal (Paciente) e o meu consultório virtual (Médico).
**Regras de Negócio:**
* **RN01:** O menu principal deve oferecer um "Switch" (Alternador de Perfil) para utilizadores que possuam a role `MEDICO` com status `APPROVED`.
* **RN02:** Se um utilizador com status `PENDING_APPROVAL` ou `REJECTED` tentar aceder à área médica, o sistema deve bloquear o acesso às funcionalidades e apresentar um "Painel de Status" estático, informando que a documentação está em análise ou foi rejeitada. Ele continua a poder navegar livremente na visão de Paciente.

### Feature 1.5: Aprovação Administrativa (Backoffice)
**Descrição:** Como administrador da plataforma, quero visualizar as solicitações pendentes e aprovar ou rejeitar os perfis médicos.
**Regras de Negócio:**
* **RN01:** O administrador visualiza uma fila com os dados submetidos e o anexo do CRM.
* **RN02:** Se aprovado, o status muda para `APPROVED`, o Keycloak injeta a role `MEDICO` no token/sessão do utilizador, e um e-mail de boas-vindas é disparado.
* **RN03:** Se rejeitado, o administrador deve obrigatoriamente justificar o motivo, o status muda para `REJECTED`, e o utilizador é notificado por e-mail com a justificação.