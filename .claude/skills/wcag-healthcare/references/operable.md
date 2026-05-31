# Operável — WCAG 2.2 Critérios Detalhados

## 2.1 Acessível por Teclado

### 2.1.1 Teclado (A)
Toda funcionalidade disponível via teclado.

**Mapeamento de teclas obrigatório:**

| Componente        | Teclas obrigatórias                              |
|-------------------|--------------------------------------------------|
| Botões / Links    | `Tab` para foco, `Enter`/`Space` para ativar     |
| Select / Dropdown | `↑↓` para navegar opções, `Enter` para confirmar, `Escape` para fechar |
| Modal             | `Tab`/`Shift+Tab` dentro do modal, `Escape` para fechar |
| Calendário        | `←→↑↓` para navegar datas, `Enter` para selecionar |
| Tabs              | `←→` para navegar abas, `Enter`/`Space` para ativar |
| Chips / Pills     | `Space` para selecionar/deselecionar             |
| Acordeão          | `Enter`/`Space` para expandir/colapsar           |

```typescript
// Padrão Angular para teclas de acessibilidade
@HostListener('keydown', ['$event'])
onKeydown(event: KeyboardEvent) {
  if (event.key === 'Escape') this.close();
  if (event.key === 'Enter' || event.key === ' ') this.activate();
  if (event.key === 'ArrowDown') this.focusNext();
  if (event.key === 'ArrowUp') this.focusPrev();
}
```

### 2.1.2 Sem Armadilha de Teclado (A)
O usuário pode sempre navegar para fora de um componente com Tab ou Escape.

**Exceção legítima:** Modais devem ter focus trap — mas Escape sempre fecha.

```typescript
// Focus trap para modal — lista de focáveis
getFocusableElements(container: HTMLElement): HTMLElement[] {
  return Array.from(container.querySelectorAll(
    'a[href], button:not([disabled]), input:not([disabled]), ' +
    'select:not([disabled]), textarea:not([disabled]), ' +
    '[tabindex]:not([tabindex="-1"])'
  )) as HTMLElement[];
}
```

---

## 2.4 Navegável

### 2.4.1 Ignorar Blocos (A) — Skip Link
Mecanismo para pular blocos de conteúdo repetido (sidebar, topbar).

```html
<!-- Obrigatório como primeiro elemento do body em toda página -->
<a href="#main-content"
   class="sr-only focus:not-sr-only focus:fixed focus:top-4 focus:left-4
          focus:z-[9999] focus:px-4 focus:py-2 focus:rounded-xl
          focus:bg-brand focus:text-white focus:font-semibold
          focus:shadow-card-lg focus:outline-none focus:ring-2
          focus:ring-white focus:ring-offset-2 focus:ring-offset-brand">
  Pular para o conteúdo principal
</a>

<!-- Target do skip link -->
<main id="main-content" tabindex="-1" class="flex-1 overflow-y-auto p-8">
  <!-- conteúdo da página -->
</main>
```

### 2.4.3 Ordem do Foco (A)
A ordem de Tab segue a ordem lógica do conteúdo visual.

```html
<!-- Nunca use tabindex > 0 — quebra a ordem natural -->
<!-- ❌ tabindex="3", tabindex="1" -->
<!-- ✅ tabindex="0" (inclui no fluxo) ou tabindex="-1" (programático) -->

<!-- Exemplo de reordenamento visual sem quebrar ordem de foco -->
<div class="flex flex-col-reverse md:flex-row">
  <!-- No mobile aparece invertido visualmente, mas o DOM mantém ordem lógica -->
  <div>Conteúdo principal (lido primeiro)</div>
  <aside>Resumo (lido segundo)</aside>
</div>
```

### 2.4.4 Objetivo do Link (A)
O propósito de cada link é claro pelo seu texto ou contexto.

```html
<!-- ❌ Ambíguo -->
<a href="/doc/123">Clique aqui</a>
<a href="/doc/456">Leia mais</a>

<!-- ✅ Descritivo -->
<a href="/doc/123">Ver hemograma completo de 14/10/2023</a>

<!-- ✅ Contexto via aria-label quando texto visual é curto -->
<a href="/doc/123" aria-label="Ver hemograma completo de 14/10/2023">
  Hemograma Completo
</a>
```

### 2.4.7 Foco Visível (AA)
Todo componente interativo tem indicador de foco visível ao navegar por teclado.

```css
/* Padrão do projeto — aplicar em TODOS os elementos interativos */
/* Nunca remover sem substituir */

/* Via Tailwind (preferido) */
.focus-ring:focus-visible {
  outline: 2px solid var(--color-brand);
  outline-offset: 2px;
}

/* Equivalente Tailwind: */
/* focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-brand focus-visible:ring-offset-2 */
```

```html
<!-- Aplicação em todos os elementos interativos -->
<button class="... focus-visible:outline-none focus-visible:ring-2
               focus-visible:ring-brand focus-visible:ring-offset-2">

<a class="... focus-visible:outline-none focus-visible:ring-2
           focus-visible:ring-brand focus-visible:ring-offset-2 rounded-lg">

<input class="... focus-visible:outline-none focus-visible:ring-2
               focus-visible:ring-brand focus-visible:ring-offset-2">
```

### 2.4.11 Foco Não Obstruído — NOVO WCAG 2.2 (AA)
Quando um componente recebe foco via teclado, ele não está totalmente oculto por conteúdo criado pelo autor (ex: topbar sticky).

```css
/* Topbar fixa — garantir que foco não fique atrás */

/* ✅ Solução 1: scroll-margin-top em todos os alvos de âncora */
[id] {
  scroll-margin-top: calc(var(--spacing-topbar) + 16px); /* 64px + 16px */
}

/* ✅ Solução 2: padding-top no main para compensar topbar */
main {
  padding-top: calc(var(--spacing-topbar) + 8px);
}
```

```typescript
// ✅ Solução 3: garantir visibilidade do foco após navegação programática
scrollToFocused(element: HTMLElement) {
  const topbarH = 64 + 16;
  const rect = element.getBoundingClientRect();
  if (rect.top < topbarH) {
    window.scrollBy(0, rect.top - topbarH);
  }
}
```

---

## 2.5 Modalidades de Entrada

### 2.5.1 Gestos de Ponteiro (A)
Funcionalidade por gestos multi-toque tem alternativa de toque único ou teclado.

```html
<!-- Se usar swipe para navegar meses no calendário, oferecer botões também -->
<div class="flex items-center justify-between">
  <button aria-label="Mês anterior"
          class="w-9 h-9 rounded-xl ... focus-visible:ring-2 focus-visible:ring-brand">
    <span class="material-symbols-rounded ms-sm" aria-hidden="true">chevron_left</span>
  </button>
  <span class="font-bold text-sm">Outubro 2023</span>
  <button aria-label="Próximo mês" class="w-9 h-9 rounded-xl ...">
    <span class="material-symbols-rounded ms-sm" aria-hidden="true">chevron_right</span>
  </button>
</div>
```

### 2.5.3 Rótulo no Nome (A)
O nome acessível de um controle contém o texto visível.

```html
<!-- ❌ aria-label diferente do texto visível -->
<button aria-label="Iniciar teleconsulta">Entrar na Sala</button>

<!-- ✅ aria-label contém ou é o texto visível -->
<button aria-label="Entrar na sala de teleconsulta">Entrar na Sala</button>
<!-- Ou melhor: sem aria-label, o texto já é suficiente -->
<button>Entrar na Sala</button>
```

### 2.5.7 Movimentos de Arrastar — NOVO WCAG 2.2 (AA)
Toda funcionalidade que usa arrasto tem alternativa de clique/toque único.

```html
<!-- Drag & drop de arquivo → oferecer botão de seleção -->
<div class="upload-zone" (dragover)="onDragOver($event)" (drop)="onDrop($event)">
  <span class="material-symbols-rounded ms-xl" aria-hidden="true">cloud_upload</span>
  <div>
    <p class="font-semibold text-sm">Arraste um arquivo ou</p>
    <!-- Alternativa obrigatória: -->
    <label class="cursor-pointer text-brand font-semibold hover:underline">
      clique aqui para selecionar
      <input type="file" class="sr-only" (change)="onFileSelect($event)"
             accept=".pdf,.jpg,.png" aria-label="Selecionar arquivo médico">
    </label>
  </div>
</div>
```

### 2.5.8 Tamanho do Alvo — NOVO WCAG 2.2 (AA)
Tamanho mínimo do alvo de clique/toque: **24×24 px**.
Recomendado para mobile: **44×44 px**.

```html
<!-- ✅ Botão de ação na tabela — mínimo 44x44 para touch -->
<button aria-label="Visualizar hemograma"
        class="w-11 h-11 flex items-center justify-center rounded-xl
               hover:bg-brand-light focus-visible:ring-2 focus-visible:ring-brand">
  <span class="material-symbols-rounded ms-md" aria-hidden="true">visibility</span>
</button>

<!-- ✅ Checkbox acessível — área de clique expandida -->
<label class="flex items-center gap-3 cursor-pointer group min-h-[44px]">
  <div class="w-6 h-6 rounded-md border-2 border-slate-300 flex-shrink-0
              group-hover:border-brand transition-colors">
    <input type="checkbox" class="sr-only">
  </div>
  <span class="text-sm text-content-primary">Tomei este medicamento</span>
</label>

<!-- ❌ Alvo muito pequeno -->
<button class="w-4 h-4 ...">×</button>
<!-- ✅ Área de clique expandida via padding ou min-size -->
<button class="w-4 h-4 p-3 -m-3 rounded ...">×</button>
```