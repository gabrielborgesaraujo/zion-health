# Documento de Requisitos e Features - Fase 4 (Parte 3)

## Épico 04: Teleconsulta e Sala de Espera

### Feature 4.1: Acesso e Sala de Espera Virtual
**Descrição:** Como paciente e médico, quero aceder à sala de videoconferência num ambiente seguro e temporizado, garantindo pontualidade.
**Regras de Negócio:**
* **RN01 (Antecedência):** O botão de "Entrar na Consulta" (e o respetivo link seguro) só deve ser ativado e libertado para o paciente e para o médico **10 minutos antes** do horário agendado.
* **RN02 (TCLE Obrigatório):** Ao clicar para entrar na primeira consulta, o sistema deve exibir o Termo de Consentimento Livre e Esclarecido (TCLE) para telemedicina. O paciente é obrigado a aceitar para prosseguir para o vídeo.
* **RN03:** Antes da ativação do botão, a interface deve exibir uma contagem decrescente (timer) regressiva para o horário da consulta.

### Feature 4.2: Controlo de Atrasos e "No-Show"
**Descrição:** Como médico, preciso de um mecanismo para encerrar a consulta caso o paciente falte, garantindo a cobrança pelo tempo disponibilizado.
**Regras de Negócio:**
* **RN01 (Tolerância):** A plataforma impõe uma tolerância estrita de **10 minutos** de atraso a contar a partir do horário de início oficial da consulta.
* **RN02 (Declaração de No-Show):** Se o paciente não entrar na sala de vídeo após os 10 minutos de tolerância, é ativado um botão "Declarar Não Comparecimento" para o médico.
* **RN03:** Ao acionar o No-Show, a consulta é encerrada com o status `NO_SHOW_PACIENTE`, o médico recebe o repasse financeiro normalmente, e o paciente não tem direito a estorno automático.

---

## Épico 05: Copiloto Médico (Inteligência Artificial)

### Feature 5.1: Ativação Sob Demanda (Opt-in)
**Descrição:** Como médico, quero ter controlo sobre quando a IA escuta a consulta, garantindo privacidade em momentos específicos e focando a IA apenas na parte clínica.
**Regras de Negócio:**
* **RN01:** O motor de captura de áudio da IA inicia **desligado**. O médico possui um botão de "Ativar Copiloto / Iniciar Transcrição" na interface da videochamada.
* **RN02:** O médico pode pausar e retomar a escuta da IA a qualquer momento durante a consulta. O paciente deve ser notificado visualmente (ex: ícone de gravação) quando a IA estiver ativa.

### Feature 5.2: Transcrição e Estruturação (Near Real-Time)
**Descrição:** Como médico, quero que a IA transforme o áudio em texto e proponha a estrutura da anamnese.
**Regras de Negócio:**
* **RN01:** O áudio capturado enquanto o Copiloto está ativo é enviado via WebSocket para transcrição e processamento.
* **RN02:** A interface do médico possui um painel lateral onde a IA devolve, em formato de chat ou blocos de texto estruturado (Queixa Principal, Histórico, Hipóteses, Recomendações).

### Feature 5.3: Validação Humana Obrigatória
**Descrição:** Como médico, preciso rever e alterar qualquer informação gerada pela IA antes de a anexar ao prontuário do paciente.
**Regras de Negócio:**
* **RN01:** A IA atua apenas no papel de rascunho (draft). O texto gerado deve ser injetado num editor de texto onde o médico pode apagar, reescrever ou aprovar.
* **RN02:** O sistema não salva nenhuma informação gerada pela IA no prontuário oficial sem o clique explícito de "Validar e Salvar Anamnese" pelo médico.

---

## Épico 06: Prontuário e Prescrição Digital

### Feature 6.1: Integração com Memed (Prescrição)
**Descrição:** Como médico, quero emitir receitas e pedidos de exames com validade legal sem sair da sala de teleconsulta.
**Regras de Negócio:**
* **RN01:** A interface da videochamada deve conter um módulo integrado (*iframe* ou componente via *Memed Sinapse*) que carrega a base de medicamentos da Memed.
* **RN02:** O médico assina digitalmente a receita através do fluxo da Memed, que garante a validade ICP-Brasil e CFM.
* **RN03 (Failsafe):** Caso a API da Memed esteja indisponível, deve haver um botão de "Upload Manual" para o médico anexar um PDF assinado externamente.

### Feature 6.2: Encerramento de Atendimento e Entrega
**Descrição:** Como paciente, quero ter acesso imediato à minha receita e resumo da consulta após a despedida do médico.
**Regras de Negócio:**
* **RN01:** O médico clica em "Finalizar Consulta", o que encerra a videochamada e compila o pacote documental (Anamnese validada + PDF da Receita Memed).
* **RN02:** O pacote documental é guardado no Object Storage (MinIO) de forma encriptada, atrelado ao `ID_PACIENTE`.
* **RN03:** O paciente recebe uma notificação (e-mail/plataforma) de que os seus documentos estão disponíveis na sua Carteira de Saúde.