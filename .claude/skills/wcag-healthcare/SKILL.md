---
name: wcag-healthcare
description: >
  Garante conformidade com WCAG 2.2 nível AA na plataforma HealthCare (Angular 20+,
  Tailwind v4, PrimeNG, Material Symbols Rounded). Use esta skill SEMPRE que precisar
  gerar ou revisar qualquer componente, tela ou trecho de código da plataforma sob a
  ótica de acessibilidade — mesmo que o usuário não mencione WCAG explicitamente.
  Triggers incluem: "está acessível?", "adiciona acessibilidade", "revisa o HTML",
  "screen reader", "contraste", "teclado", "aria", "foco", "daltonismo", "cria formulário",
  "cria modal", "cria tabela", "cria botão", "cria input", "verifica a tela de X".
  Em plataformas de saúde a acessibilidade é crítica — pacientes podem ter deficiências
  visuais, motoras ou cognitivas. Esta skill aplica os 4 princípios WCAG (Perceptível,
  Operável, Compreensível, Robusto) com foco nos critérios novos do WCAG 2.2.
---

# WCAG 2.2 AA — HealthCare Platform

> Acessibilidade em plataformas de saúde é **obrigação**, não diferencial.
> Pacientes podem depender de leitores de tela, navegação por teclado ou
> alto contraste para acessar informações médicas críticas.

Leia este arquivo **antes** de gerar ou revisar qualquer código.
Para critérios detalhados consulte os arquivos em `references/`.

---

## 1. Os 4 princípios WCAG e critérios prioritários

| Princípio       | Critérios críticos no projeto                    | Referência          |
|-----------------|--------------------------------------------------|---------------------|
| **Perceptível** | Contraste, alternativas de texto, sem cor só     | `references/perceivable.md` |
| **Operável**    | Foco visível, teclado, skip link, target size    | `references/operable.md`    |
| **Compreensível**| Labels, erros, linguagem, consistência          | `references/understandable.md` |
| **Robusto**     | ARIA correto, semântica HTML, nome acessível     | `references/robust.md`      |

---

## 2. Novidades do WCAG 2.2 — obrigatórias no projeto

Estes critérios são **novos no WCAG 2.2** e frequentemente esquecidos:

| Critério            | Nível | O que exige                                              |
|---------------------|-------|----------------------------------------------------------|
| **2.4.11** Focus Not Obscured | AA | Foco nunca 100% encoberto por sticky header/footer |
| **2.4.12** Focus Not Obscured (Enhanced) | AAA | Foco totalmente visível (aspiracional) |
| **2.5.3** Label in Name | AA | Texto visível do botão deve estar no accessible name |
| **2.5.7** Dragging Movements | AA | Alternativa de clique/toque para todo arrastar |
| **2.5.8** Target Size (Minimum) | AA | Alvo mínimo de **24×24 px** (recomendado: 44×44px) |
| **3.2.6** Consistent Help | AA | Link de ajuda na mesma posição em todas as páginas |
| **3.3.7** Redundant Entry | AA | Não pedir dado já fornecido na mesma sessão |
| **3.3.8** Accessible Authentication | AA | Sem CAPTCHA cognitivo sem alternativa |

---

## 3. Checklist de geração de código

Execute este checklist **antes de entregar qualquer componente**:

### 3.1 Estrutura HTML
```
□ Landmarks semânticos: <header>, <nav>, <main>, <aside>, <footer>
□ Headings em ordem: h1 → h2 → h3 (sem pular níveis)
□ Um único <h1> por página
□ <main id="main-content"> presente em toda página
□ Skip link como primeiro elemento do <body>
□ lang="pt-BR" no <html>
□ <title> descritivo e único por página
```

### 3.2 Interatividade e foco
```
□ Todo elemento interativo alcançável via Tab
□ focus-visible aplicado — nunca outline: none sem substituto visível
□ Ordem de foco lógica (segue fluxo visual)
□ Foco não coberto por topbar sticky (padding-top ou scroll-margin-top)
□ Modais: foco vai para dentro, fica preso, retorna ao trigger ao fechar
□ Menus/dropdowns: Escape fecha, setas navegam
□ Target size mínimo: 24×24px (idealmente 44×44px para touch)
```

### 3.3 Contraste de cores
```
□ Texto normal (< 18pt): mínimo 4.5:1
□ Texto grande (≥ 18pt ou 14pt bold): mínimo 3:1
□ Componentes UI e foco: mínimo 3:1 contra vizinhos
□ Nunca depender apenas de cor para comunicar estado/erro
□ Verificar pares críticos do design system (ver seção 5)
```

### 3.4 Formulários e inputs
```
□ Todo input tem <label> associado (for/id ou aria-labelledby)
□ Erros: identificados, descritos em texto, não só cor vermelha
□ aria-required="true" ou required em campos obrigatórios
□ aria-describedby para instruções/hints abaixo do campo
□ aria-invalid="true" + aria-describedby="erro-id" em campos com erro
□ Mensagens de erro persistem até o usuário corrigir
□ Não pedir dado já fornecido na sessão (WCAG 3.3.7)
```

### 3.5 Imagens e ícones
```
□ <img> decorativa: alt=""
□ <img> informativa: alt descritivo e conciso
□ Ícone Material Symbols como único conteúdo: aria-hidden="true" + texto visível ou sr-only
□ Ícone em botão sem texto visível: aria-label no botão pai
□ Foto de médico/paciente: alt com nome completo
```

### 3.6 ARIA
```
□ Usar HTML semântico antes de ARIA (botão = <button>, não <div role="button">)
□ aria-label ou aria-labelledby em regiões sem heading visível
□ role="alert" ou aria-live="polite" para mensagens dinâmicas
□ aria-expanded em botões que controlam colapsáveis
□ aria-controls aponta para id do painel controlado
□ aria-current="page" no item ativo da navegação
□ Nunca usar role="presentation" em elementos interativos
```

---

## 4. Padrões de código obrigatórios

### 4.1 Skip link (toda página)

```html
<!-- Primeiro filho do <body> — OBRIGATÓRIO em toda página -->
<a href="#main-content"
   class="sr-only focus:not-sr-only focus:fixed focus:top-4 focus:left-4 focus:z-[9999]
          focus:px-4 focus:py-2 focus:rounded-lg focus:bg-brand focus:text-white
          focus:font-semibold focus:shadow-card-lg focus:outline-none">
  Pular para o conteúdo principal
</a>
```

### 4.2 Botão de ação com ícone

```html
<!-- ✅ Ícone + texto visível — acessível por padrão -->
<button class="inline-flex items-center gap-2 px-4 py-2.5 min-h-[44px]
               rounded-xl bg-brand text-white font-semibold text-sm
               focus-visible:outline-none focus-visible:ring-2
               focus-visible:ring-brand focus-visible:ring-offset-2">
  <span class="material-symbols-rounded ms-sm" aria-hidden="true">videocam</span>
  Entrar na Sala
</button>

<!-- ✅ Ícone sozinho — aria-label obrigatório no botão -->
<button aria-label="Baixar hemograma completo"
        class="w-11 h-11 flex items-center justify-center rounded-xl
               bg-surface-subtle border border-surface-border
               focus-visible:outline-none focus-visible:ring-2
               focus-visible:ring-brand focus-visible:ring-offset-2
               hover:bg-brand-light hover:border-brand-border transition-colors">
  <span class="material-symbols-rounded ms-md" aria-hidden="true">download</span>
</button>
```

### 4.3 Input acessível

```html
<div class="flex flex-col gap-1.5">
  <label for="especialidade"
         class="text-sm font-semibold text-content-primary">
    Especialidade
    <span class="text-danger" aria-hidden="true"> *</span>
    <span class="sr-only">(obrigatório)</span>
  </label>

  <select id="especialidade"
          name="especialidade"
          required
          aria-required="true"
          aria-describedby="especialidade-hint especialidade-error"
          aria-invalid="false"
          class="w-full px-4 py-2.5 rounded-xl border border-surface-border
                 bg-surface-card text-content-primary text-sm font-medium
                 focus-visible:outline-none focus-visible:ring-2
                 focus-visible:ring-brand focus-visible:ring-offset-2
                 [aria-invalid=true]:border-danger [aria-invalid=true]:ring-danger/20">
    <option value="">Selecione uma especialidade</option>
    <option value="cardiologia">Cardiologia</option>
  </select>

  <p id="especialidade-hint" class="text-xs text-content-secondary">
    Escolha com base nos seus sintomas ou na recomendação da IA.
  </p>

  <!-- Visível apenas quando há erro -->
  <p id="especialidade-error" role="alert"
     class="hidden text-xs font-medium text-danger flex items-center gap-1">
    <span class="material-symbols-rounded ms-sm" aria-hidden="true">error</span>
    Selecione uma especialidade para continuar.
  </p>
</div>
```

### 4.4 Modal acessível (focus trap)

```html
<!-- Trigger -->
<button #modalTrigger
        (click)="openModal()"
        aria-haspopup="dialog"
        aria-controls="modal-agendamento">
  Confirmar Agendamento
</button>

<!-- Modal -->
<div id="modal-agendamento"
     role="dialog"
     aria-modal="true"
     aria-labelledby="modal-titulo"
     aria-describedby="modal-desc"
     [class.hidden]="!isOpen"
     class="fixed inset-0 z-50 flex items-center justify-center p-4">
  <!-- Backdrop -->
  <div class="absolute inset-0 bg-black/40" (click)="closeModal()"></div>

  <!-- Painel -->
  <div class="relative bg-surface-card rounded-3xl shadow-card-lg p-8 max-w-lg w-full
              focus:outline-none"
       tabindex="-1"
       #modalPanel>
    <h2 id="modal-titulo" class="font-bold text-xl text-content-primary mb-2">
      Confirmar Agendamento
    </h2>
    <p id="modal-desc" class="text-sm text-content-secondary mb-6">
      Revise os dados antes de confirmar sua consulta.
    </p>

    <!-- conteúdo -->

    <div class="flex justify-end gap-3 mt-6">
      <button (click)="closeModal()"
              class="px-4 py-2.5 rounded-xl border border-surface-border
                     text-content-primary font-medium text-sm
                     focus-visible:ring-2 focus-visible:ring-brand focus-visible:ring-offset-2">
        Cancelar
      </button>
      <button class="px-5 py-2.5 rounded-xl bg-brand text-white font-semibold text-sm
                     focus-visible:ring-2 focus-visible:ring-brand focus-visible:ring-offset-2
                     shadow-btn-primary">
        Confirmar
      </button>
    </div>
  </div>
</div>
```

```typescript
// Focus trap no Angular
closeModal() {
  this.isOpen = false;
  this.modalTrigger.nativeElement.focus(); // retorna foco ao trigger
}
openModal() {
  this.isOpen = true;
  setTimeout(() => this.modalPanel.nativeElement.focus(), 50);
}
@HostListener('keydown.escape') onEscape() { this.closeModal(); }
```

### 4.5 Alerta de alergia (já definido no design system — reforço)

```html
<!-- role="alert" ativa anúncio imediato em leitores de tela -->
<div role="alert"
     class="flex gap-3 items-start p-4 rounded-xl
            bg-danger-light border border-danger-muted">
  <span class="material-symbols-rounded ms-lg text-danger flex-shrink-0"
        aria-hidden="true">warning</span>
  <div>
    <p class="font-bold text-sm text-danger">Alergia registrada</p>
    <p class="text-sm text-danger/80 mt-0.5">{{ alergia.descricao }}</p>
  </div>
</div>
```

### 4.6 Tabela de dados acessível

```html
<table class="w-full" aria-label="Lista de documentos médicos">
  <caption class="sr-only">
    Documentos médicos do paciente, ordenados por data mais recente
  </caption>
  <thead>
    <tr class="bg-surface-subtle">
      <th scope="col" class="px-5 py-3 text-left text-xs font-bold uppercase
                              tracking-wider text-content-tertiary">
        Documento
      </th>
      <th scope="col" class="px-5 py-3 text-left ...">Tipo</th>
      <th scope="col" class="px-5 py-3 text-left ...">Data</th>
      <th scope="col" class="px-5 py-3 text-right ...">
        <span class="sr-only">Ações disponíveis</span>
      </th>
    </tr>
  </thead>
  <tbody>
    <tr *ngFor="let doc of documents"
        class="border-t border-surface-border-subtle hover:bg-surface-subtle">
      <td class="px-5 py-4">
        <span class="font-semibold text-sm text-content-primary">{{ doc.nome }}</span>
        <span class="block text-xs text-content-secondary mt-0.5">{{ doc.origem }}</span>
      </td>
      <!-- ... -->
      <td class="px-5 py-4 text-right">
        <button [attr.aria-label]="'Visualizar ' + doc.nome"
                class="w-9 h-9 rounded-xl ... focus-visible:ring-2 focus-visible:ring-brand">
          <span class="material-symbols-rounded ms-sm" aria-hidden="true">visibility</span>
        </button>
      </td>
    </tr>
  </tbody>
</table>
```

### 4.7 Notificação dinâmica (live region)

```html
<!-- Para mensagens de sucesso/erro geradas dinamicamente -->
<div aria-live="polite" aria-atomic="true" class="sr-only" id="live-region">
  <!-- Angular injeta mensagem aqui via componente -->
</div>

<!-- Para alertas críticos (erros de sistema, alergias detectadas) -->
<div role="alert" aria-live="assertive" aria-atomic="true" class="sr-only" id="alert-region">
</div>
```

---

## 5. Contraste — pares críticos do design system

| Par                               | Ratio  | Nível | Status |
|-----------------------------------|--------|-------|--------|
| `brand` (#2563EB) sobre `white`   | 5.0:1  | AA ✅  | Texto normal OK |
| `brand` sobre `brand-light`       | 4.6:1  | AA ✅  | Sidebar item ativo OK |
| `danger` (#E11D48) sobre `white`  | 5.1:1  | AA ✅  | Alertas OK |
| `success` (#10B981) sobre `white` | 2.9:1  | ❌     | **Nunca usar como texto isolado** |
| `content-secondary` sobre `white` | 4.6:1  | AA ✅  | Texto secundário OK |
| `content-tertiary` sobre `white`  | 2.9:1  | ❌     | **Só para decoração, nunca texto informativo** |
| `brand` sobre `dark-surface-card` | 5.2:1  | AA ✅  | Dark mode OK |
| `white` sobre `brand`             | 5.0:1  | AA ✅  | Botão primário OK |

> ⚠️ `success` (#10B981) **falha contraste AA para texto**. Sempre combine com
> `success-dark` (#059669) para texto, ou use sobre `success-light` com texto escuro.

**Regra**: nunca use cor como **único** indicador de estado. Sempre adicione texto,
ícone ou padrão secundário.

---

## 6. CSS utilitário de acessibilidade (adicionar ao globals.css)

```css
/* ── Acessibilidade — adicionar ao globals.css ── */
@layer utilities {

  /* Screen reader only */
  .sr-only {
    position: absolute; width: 1px; height: 1px;
    padding: 0; margin: -1px; overflow: hidden;
    clip: rect(0,0,0,0); white-space: nowrap; border-width: 0;
  }
  .not-sr-only {
    position: static; width: auto; height: auto;
    padding: 0; margin: 0; overflow: visible;
    clip: auto; white-space: normal;
  }

  /* Focus visible padrão do projeto */
  .focus-ring {
    outline: none;
  }
  .focus-ring:focus-visible {
    outline: 2px solid var(--color-brand);
    outline-offset: 2px;
    border-radius: var(--radius-md);
  }

  /* Prevenir foco coberto por topbar sticky */
  [id] { scroll-margin-top: calc(var(--spacing-topbar) + 16px); }
}
```

---

## 7. Workflow de revisão de acessibilidade

Quando revisar uma tela existente:

1. **Estrutura** — há landmarks, heading hierarchy, skip link, lang?
2. **Teclado** — todo interativo tem foco visível? Modais têm focus trap?
3. **ARIA** — labels, live regions, roles corretos?
4. **Contraste** — todos os pares passam 4.5:1 (texto) e 3:1 (UI)?
5. **Formulários** — labels, erros, hints associados por id?
6. **Imagens/ícones** — alt text correto, aria-hidden em decorativos?
7. **WCAG 2.2 novos** — target size 24px+, foco não obstruído, sem entrada redundante?

Para detalhes de cada critério, consulte:
- `references/perceivable.md` — Contraste, alternativas, sem cor só
- `references/operable.md` — Foco, teclado, skip link, target size, 2.2 novos
- `references/understandable.md` — Labels, erros, linguagem, consistência
- `references/robust.md` — ARIA, semântica, nome acessível, PrimeNG

---

## 8. Erros comuns — nunca faça isso

| ❌ Nunca                                          | ✅ Sempre                                        |
|--------------------------------------------------|--------------------------------------------------|
| `<div (click)="fn()">` interativo                | `<button (click)="fn()">`                        |
| `outline: none` sem substituto                   | `focus-visible:ring-2 focus-visible:ring-brand`  |
| Erro só em vermelho sem texto                    | Cor + ícone + mensagem de texto                  |
| `<img src="...">` sem alt                        | `alt="descrição"` ou `alt=""` se decorativa      |
| Ícone sozinho sem aria-label no pai              | `aria-label="Ação descritiva"` no botão          |
| Modal sem focus trap                             | Focus vai para modal, fica preso, retorna        |
| `aria-label` diferente do texto visível          | `aria-label` contém o texto visível do elemento  |
| Botão/link com target < 24×24px                  | `min-w-[44px] min-h-[44px]` em touch targets     |
| `success` (#10B981) como cor de texto            | `success-dark` (#059669) para texto sobre branco |
| `<table>` sem `scope` nos `<th>`                 | `scope="col"` ou `scope="row"` em todo `<th>`    |
| Placeholder como único label do input            | `<label>` explícito + placeholder como sugestão  |
| Live region criada depois do conteúdo injetado   | Live region presente no DOM antes do anúncio     |