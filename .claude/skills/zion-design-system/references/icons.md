# Icons Reference — HealthCare Design System

Mapeamento semântico completo de ícones. Use **exclusivamente** Google Material Symbols Rounded.

## Regra de ouro

```html
<!-- NUNCA -->
🏠  →  emoji
<svg>...</svg>  →  SVG inline
<i class="fa fa-home">  →  Font Awesome ou qualquer outra lib

<!-- SEMPRE -->
<span class="material-symbols-rounded ms-md">home</span>
```

---

## Navegação e shell

| Contexto              | Ícone                | Nome do símbolo        |
|-----------------------|----------------------|------------------------|
| Dashboard / Home      | 🡒 `home`            | `home`                 |
| Agenda / Calendário   | 🡒 `calendar_month`  | `calendar_month`       |
| Evento próximo        | 🡒 `event`           | `event`                |
| Medicamentos          | 🡒 `medication`      | `medication`           |
| Documentos            | 🡒 `description`     | `description`          |
| Receitas médicas      | 🡒 `assignment`      | `assignment`           |
| Perfil do usuário     | 🡒 `person`          | `person`               |
| Configurações         | 🡒 `settings`        | `settings`             |
| Sair / Logout         | 🡒 `logout`          | `logout`               |
| Notificações          | 🡒 `notifications`   | `notifications`        |
| Busca                 | 🡒 `search`          | `search`               |

---

## Ações e interações

| Ação                  | Ícone                     | Nome do símbolo        |
|-----------------------|---------------------------|------------------------|
| Adicionar / FAB       | 🡒 `add`                  | `add`                  |
| Editar                | 🡒 `edit`                 | `edit`                 |
| Excluir               | 🡒 `delete`               | `delete`               |
| Visualizar            | 🡒 `visibility`           | `visibility`           |
| Download              | 🡒 `download`             | `download`             |
| Upload / Enviar       | 🡒 `cloud_upload`         | `cloud_upload`         |
| Confirmar / Check     | 🡒 `check_circle`         | `check_circle`         |
| Fechar / Cancelar     | 🡒 `close`                | `close`                |
| Filtrar               | 🡒 `filter_list`          | `filter_list`          |
| Ordenar               | 🡒 `swap_vert`            | `swap_vert`            |
| Mais opções           | 🡒 `more_vert`            | `more_vert`            |
| Compartilhar          | 🡒 `share`                | `share`                |
| Imprimir              | 🡒 `print`                | `print`                |
| Avançar               | 🡒 `arrow_forward`        | `arrow_forward`        |
| Voltar                | 🡒 `arrow_back`           | `arrow_back`           |
| Chevron direita       | 🡒 `chevron_right`        | `chevron_right`        |
| Chevron esquerda      | 🡒 `chevron_left`         | `chevron_left`         |
| Expandir              | 🡒 `expand_more`          | `expand_more`          |
| Recolher              | 🡒 `expand_less`          | `expand_less`          |

---

## Clínico / Médico

| Contexto                    | Nome do símbolo          |
|-----------------------------|--------------------------|
| Teleconsulta / Câmera       | `videocam`               |
| Câmera off                  | `videocam_off`           |
| Microfone                   | `mic`                    |
| Estetoscópio                | `stethoscope`            |
| Cardiologia / Coração       | `cardiology`             |
| Exame laboratorial          | `science`                |
| Raio-X / Imagem médica      | `radiology`              |
| Prontuário / Histórico      | `clinical_notes`         |
| Prescrição / Receita        | `prescriptions`          |
| Seringa / Vacina            | `syringe`                |
| Monitor de sinais vitais    | `vital_signs`            |
| Hospital / Clínica          | `local_hospital`         |
| Ambulância                  | `emergency`              |
| Saúde mental                | `psychology`             |
| Nutrição / Dieta            | `nutrition`              |
| Peso / Balança              | `scale`                  |

---

## Status e feedback

| Status                | Nome do símbolo          |
|-----------------------|--------------------------|
| Sucesso               | `check_circle`           |
| Atenção / Aviso       | `warning`                |
| Erro / Crítico        | `error`                  |
| Informação            | `info`                   |
| Alergia (CRÍTICO)     | `warning` (rose-600)     |
| Pendente / Relógio    | `schedule`               |
| Em andamento          | `sync`                   |
| Bloqueado             | `block`                  |

---

## Tema e UI

| Contexto          | Nome do símbolo  |
|-------------------|------------------|
| Modo escuro       | `dark_mode`      |
| Modo claro        | `light_mode`     |
| IA / Recomendação | `auto_awesome`   |
| Estatísticas      | `bar_chart`      |
| Localização       | `location_on`    |
| Range de datas    | `date_range`     |
| Serviços médicos  | `medical_services` |
| Prédio / Clínica  | `business`       |

---

## Tamanhos de referência

```css
/* Aplicar junto com a classe material-symbols-rounded */
.ms-sm  { font-size: 16px; }  /* badges, chips, botões pequenos */
.ms-md  { font-size: 20px; }  /* padrão: sidebar, topbar, body  */
.ms-lg  { font-size: 24px; }  /* títulos de seção, action cards  */
.ms-xl  { font-size: 32px; }  /* empty states, hero sections     */
```

## Preenchido vs. Outline

```css
/* Preenchido (padrão) — usado em itens ativos, CTAs */
.material-symbols-rounded {
  font-variation-settings: 'FILL' 1, 'wght' 400, 'GRAD' 0, 'opsz' 24;
}

/* Outline — usado em itens inativos, ações secundárias */
.ms-unfill {
  font-variation-settings: 'FILL' 0, 'wght' 300, 'GRAD' 0, 'opsz' 24;
}
```

**Regra prática:** ícones na sidebar usam `FILL 0` quando inativos e `FILL 1` quando ativos.