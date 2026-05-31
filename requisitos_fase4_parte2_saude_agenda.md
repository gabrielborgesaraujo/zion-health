# Documento de Requisitos e Features - Fase 4 (Parte 2)

## Épico 02: Carteira de Saúde do Paciente

### Feature 2.1: Registo de Comorbidades (CID-10)
**Descrição:** Como paciente, quero registar as minhas doenças crónicas ou condições pregressas utilizando um padrão reconhecido, para que o médico tenha o meu histórico exato.
**Regras de Negócio:**
* **RN01:** A adição de comorbidades deve ser feita através de um campo de busca preditiva (autocomplete) conectado a uma base unificada do CID-10 (Classificação Internacional de Doenças).
* **RN02:** O utilizador pode adicionar múltiplas condições. Cada condição é guardada com a data em que foi declarada na plataforma.
* **RN03:** O paciente pode remover uma comorbidade do seu perfil a qualquer momento. O sistema deve manter um soft-delete em log para fins de auditoria (não apagar da base, mas inativar a visualização).

### Feature 2.2: Controlo de Medicações em Uso
**Descrição:** Como paciente, quero listar os medicamentos que tomo atualmente para evitar interações medicamentosas nas futuras prescrições.
**Regras de Negócio:**
* **RN01:** O registo de medicamentos no MVP será em formato de texto livre estruturado, exigindo o preenchimento de: "Nome do Medicamento", "Dosagem" e "Frequência" (ex: "Losartana", "50mg", "1x ao dia").
* **RN02:** Deve existir um toggle/botão para o paciente marcar um medicamento como "Suspenso", mantendo-o no histórico, mas retirando-o da lista de "Em uso atual".

### Feature 2.3: Registo de Alergias
**Descrição:** Como paciente, quero destacar as minhas alergias, garantindo que essa informação seja a primeira a ser vista pelo médico.
**Regras de Negócio:**
* **RN01:** As alergias são registadas em formato de texto livre (tags) e devem ser apresentadas com destaque visual (ex: banner vermelho) no topo do prontuário visualizado pelo médico.

---

## Épico 03: Marketplace e Agendamento Flexível

### Feature 3.1: Catálogo de Serviços do Médico
**Descrição:** Como médico aprovado, quero definir quais os tipos de consulta que ofereço, os seus valores e durações.
**Regras de Negócio:**
* **RN01:** O médico deve poder criar 'N' serviços (ex: "Consulta Padrão", "Retorno", "Terapia Semanal").
* **RN02:** Cada serviço obriga o preenchimento de: Nome, Descrição, Duração em minutos (ex: 30, 45, 60 min) e Valor (R$).
* **RN03:** Consultas marcadas como "Retorno" podem ser configuradas com o Valor = R$ 0,00, conforme a política do médico.

### Feature 3.2: Configuração de Disponibilidade Base
**Descrição:** Como médico, quero definir os meus dias e horários de trabalho padrão para que o sistema gere a minha agenda automaticamente.
**Regras de Negócio:**
* **RN01:** O médico define a sua "Jornada Padrão" semanal. Ex: Segunda-feira (08:00 às 12:00 e 14:00 às 18:00).
* **RN02:** O sistema deve permitir criar "Dias de Exceção" para bloquear a agenda (ex: Férias, Feriados ou indisponibilidade pontual).

### Feature 3.3: Motor Dinâmico de Agendamento (Paciente)
**Descrição:** Como paciente, quero escolher um médico, selecionar um serviço e ver apenas os horários que comportem a duração da consulta escolhida.
**Regras de Negócio:**
* **RN01 (Cálculo de Slots):** Quando o paciente seleciona um serviço (ex: Consulta Padrão de 60 min), o sistema deve varrer a "Jornada Padrão" do médico e apresentar apenas os horários de início que permitam acomodar os 60 minutos ininterruptos, sem invadir um bloqueio ou uma consulta já existente.
* **RN02 (Proteção de Concorrência - Lock Temporário):** Quando o paciente clica num horário disponível, esse *slot* entra num estado de "Reservado/Pendente" por 15 minutos.
* **RN03:** Se o paciente concluir o pagamento dentro dos 15 minutos, a consulta passa para o status `CONFIRMADA`. Se o tempo expirar sem pagamento, o *slot* é libertado automaticamente para o Marketplace.
* **RN04 (Prevenção de Overbooking):** O sistema não deve permitir, sob nenhuma hipótese, que dois pacientes finalizem o pagamento para o mesmo horário/médico com sobreposição de minutos.