# Robusto — WCAG 2.2 Critérios Detalhados

## 4.1 Compatível

### 4.1.1 Parsing (Obsoleto no WCAG 2.2)
Não mais exigido como critério separado — absorvido pelos outros.

### 4.1.2 Nome, Função, Valor (A)
Todo componente de interface tem nome, função e valor determinados programaticamente.

---

## Uso correto de ARIA no projeto

### Regra de ouro
> **Primeiro HTML semântico. ARIA só quando HTML não é suficiente.**

```html
<!-- ❌ Div clicável com role manual — evitar sempre que possível -->
<div role="button" tabindex="0" (click)="fn()" (keydown.enter)="fn()">Ação</div>

<!-- ✅ Elemento nativo — semântica gratuita -->
<button (click)="fn()">Ação</button>
```

### Mapeamento de padrões de interação → ARIA roles

| Componente UI                | Role / Atributos ARIA                          |
|------------------------------|------------------------------------------------|
| Botão que abre menu          | `aria-haspopup="menu"` `aria-expanded`         |
| Botão que abre diálogo       | `aria-haspopup="dialog"`                       |
| Dropdown de seleção          | `role="listbox"` com `role="option"` filhos    |
| Tabs                         | `role="tablist"` `role="tab"` `role="tabpanel"`|
| Accordion                    | `aria-expanded` no trigger, `aria-controls`    |
| Breadcrumb                   | `<nav aria-label="Navegação estrutural">`      |
| Paginação                    | `<nav aria-label="Paginação">`                 |
| Item ativo na nav            | `aria-current="page"`                          |
| Campo com erro               | `aria-invalid="true"` `aria-describedby`       |
| Campo obrigatório            | `aria-required="true"` ou `required`           |
| Região de status             | `aria-live="polite"` `aria-atomic="true"`      |
| Alerta crítico               | `role="alert"` (implica `aria-live="assertive"`)|
| Caixa de diálogo             | `role="dialog"` `aria-modal="true"` `aria-labelledby` |
| Tooltip                      | `role="tooltip"` referenciado por `aria-describedby` |
| Progress bar                 | `role="progressbar"` `aria-valuenow` `aria-valuemin` `aria-valuemax` |
| Slider                       | `role="slider"` `aria-valuenow` `aria-valuemin` `aria-valuemax` `aria-valuetext` |

### Padrão de Tabs (consultas, documentos, etc.)

```html
<div>
  <!-- Tab list -->
  <div role="tablist" aria-label="Categorias de documentos"
       class="flex gap-1 border-b border-surface-border">
    <button role="tab"
            id="tab-todos"
            aria-selected="true"
            aria-controls="panel-todos"
            class="px-4 py-2.5 text-sm font-semibold text-brand
                   border-b-2 border-brand -mb-px
                   focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-brand">
      Todos
    </button>
    <button role="tab"
            id="tab-exames"
            aria-selected="false"
            aria-controls="panel-exames"
            tabindex="-1"
            class="px-4 py-2.5 text-sm font-medium text-content-secondary
                   border-b-2 border-transparent -mb-px
                   hover:text-content-primary focus-visible:ring-2 focus-visible:ring-brand">
      Exames
    </button>
  </div>

  <!-- Tab panels -->
  <div role="tabpanel" id="panel-todos" aria-labelledby="tab-todos"
       tabindex="0" class="pt-4 focus-visible:outline-none">
    <!-- conteúdo todos -->
  </div>
  <div role="tabpanel" id="panel-exames" aria-labelledby="tab-exames"
       tabindex="0" class="pt-4 focus-visible:outline-none hidden">
    <!-- conteúdo exames -->
  </div>
</div>
```

```typescript
// Navegação por setas em tabs
@HostListener('keydown', ['$event'])
onTabKeydown(event: KeyboardEvent) {
  const tabs = this.tabElements.toArray();
  const currentIndex = tabs.findIndex(t => t === document.activeElement);
  if (event.key === 'ArrowRight') {
    const next = (currentIndex + 1) % tabs.length;
    tabs[next].focus();
    this.activateTab(next);
  }
  if (event.key === 'ArrowLeft') {
    const prev = (currentIndex - 1 + tabs.length) % tabs.length;
    tabs[prev].focus();
    this.activateTab(prev);
  }
}
```

### Progress bar de agendamento

```html
<div role="progressbar"
     aria-valuenow="2"
     aria-valuemin="1"
     aria-valuemax="4"
     aria-valuetext="Passo 2 de 4: Selecionar médico"
     aria-label="Progresso do agendamento"
     class="w-full">
  <!-- representação visual -->
  <div class="flex gap-2 items-center">
    <div *ngFor="let step of steps; let i = index"
         class="flex-1 h-1.5 rounded-full transition-colors"
         [class]="i < currentStep ? 'bg-brand' :
                  i === currentStep ? 'bg-brand/40' : 'bg-surface-border'">
    </div>
  </div>
  <!-- Descrição textual para screen readers -->
  <p class="sr-only">Você está no passo {{ currentStep + 1 }} de {{ steps.length }}: {{ steps[currentStep].label }}</p>
</div>
```

### Notificações toast / live regions

```typescript
// Serviço de notificações acessíveis
@Injectable({ providedIn: 'root' })
export class A11yAnnouncerService {
  private politeRegion = document.getElementById('live-region-polite');
  private assertiveRegion = document.getElementById('live-region-assertive');

  announce(message: string, priority: 'polite' | 'assertive' = 'polite') {
    const region = priority === 'assertive'
      ? this.assertiveRegion
      : this.politeRegion;
    if (region) {
      region.textContent = ''; // limpar para re-anunciar mesmo mensagem
      setTimeout(() => { region!.textContent = message; }, 50);
    }
  }
}
```

```html
<!-- No AppComponent — regiões sempre presentes no DOM -->
<div id="live-region-polite"
     aria-live="polite"
     aria-atomic="true"
     class="sr-only">
</div>
<div id="live-region-assertive"
     role="alert"
     aria-live="assertive"
     aria-atomic="true"
     class="sr-only">
</div>
```

---

## PrimeNG — acessibilidade dos componentes

O PrimeNG 17+ implementa ARIA nativamente na maioria dos componentes.
Regras específicas para este projeto:

### p-inputtext / p-select / p-calendar

```html
<!-- SEMPRE associar label explicitamente -->
<label for="data-consulta" class="text-sm font-semibold text-content-primary">
  Data da consulta
</label>
<p-datePicker inputId="data-consulta"
              aria-describedby="data-hint"
              [showIcon]="true"
              [iconAriaLabel]="'Abrir calendário'"
              dateFormat="dd/mm/yy" />
<p id="data-hint" class="text-xs text-content-secondary">
  Selecione uma data disponível.
</p>
```

### p-dialog

```html
<!-- PrimeNG p-dialog já tem role="dialog" e aria-modal -->
<!-- Obrigatório: header com id referenciado por aria-labelledby -->
<p-dialog [(visible)]="visible"
          header="Confirmar Agendamento"
          [modal]="true"
          [focusOnShow]="true"
          [closeOnEscape]="true"
          styleClass="rounded-3xl">
  <!-- conteúdo -->
</p-dialog>
```

### p-toast

```html
<!-- PrimeNG toast já usa aria-live="polite" internamente -->
<!-- Configurar severity corretamente para transmitir urgência -->
<p-toast position="bottom-right">
  <ng-template pTemplate="message" let-message>
    <div class="flex items-start gap-3">
      <span class="material-symbols-rounded ms-lg" aria-hidden="true">
        {{ message.severity === 'error' ? 'error' :
           message.severity === 'warn' ? 'warning' : 'check_circle' }}
      </span>
      <div>
        <p class="font-semibold text-sm">{{ message.summary }}</p>
        <p class="text-sm mt-0.5">{{ message.detail }}</p>
      </div>
    </div>
  </ng-template>
</p-toast>
```

---

## Checklist de nome acessível por tipo de elemento

| Elemento                | Fonte do nome acessível preferida     |
|-------------------------|---------------------------------------|
| `<button>` com texto    | Texto interno                         |
| `<button>` com ícone só | `aria-label` no botão                 |
| `<input>`               | `<label for="id">` associado          |
| `<select>`              | `<label for="id">` associado          |
| `<img>`                 | atributo `alt`                        |
| `<table>`               | `aria-label` ou `<caption>`           |
| `<nav>`                 | `aria-label` descrevendo o tipo       |
| `<section>`             | `aria-labelledby` apontando para `<h2>` |
| `<dialog>`              | `aria-labelledby` apontando para `<h2>` |
| `<svg>` informativo     | `<title>` como primeiro filho         |
| `<svg>` decorativo      | `aria-hidden="true"`                  |