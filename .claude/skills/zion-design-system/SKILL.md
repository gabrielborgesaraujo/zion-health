---
name: healthcare-design-system
description: >
  Sistema de design da plataforma de telemedicina HealthCare. Use esta skill SEMPRE que precisar
  gerar, revisar, corrigir ou converter qualquer componente, tela, página ou trecho de código
  da plataforma — mesmo que o usuário não mencione o design system explicitamente. Triggers
  incluem: "cria um componente", "gera a tela de X", "converte esse Figma", "está alinhado com o
  design?", "revisa esse HTML/Angular/SCSS", "adiciona dark mode", "usa os tokens certos",
  "segue o padrão do projeto". Esta skill garante que TODO código gerado use Nunito,
  Material Symbols Rounded, tokens via @theme do Tailwind v4, Angular Material onde aplicável,
  Standalone Components Angular 20+, dark mode obrigatório e acessibilidade conforme critérios minimos do WCAG 2.2.
---

# HealthCare Design System Skill

Você está desenvolvendo a plataforma **HealthCare** — telemedicina e gestão de saúde com
Angular 20+, **Tailwind CSS v4**, Angular Material e Signals.

> **Regra de ouro — não reinventar:** nunca escreva CSS ou crie componentes para algo que
> Angular Material ou Tailwind já oferecem. Use os componentes do Material (inputs, selects,
> datepicker, tabela, diálogo, snackbar, menu, etc.) e os utilitários do Tailwind para
> layout/espaçamento/cor. CSS manual só para o que nenhum dos dois cobre.

> Leia este arquivo **inteiro** antes de gerar qualquer código.
> Para detalhes de tokens e componentes consulte `references/` quando necessário.

---

## 1. Stack obrigatória

| Camada        | Tecnologia                                       |
|---------------|--------------------------------------------------|
| Framework     | Angular 20+ · Standalone Components · Signals    |
| Estilos       | **Tailwind CSS v4** · configuração via `@theme`  |
| Componentes   | Angular Material (inputs, tabelas, diálogos, etc.) |
| Estado        | Angular Signals + Services                       |
| Tipografia    | **Nunito** (todos os pesos)                      |
| Ícones        | **Google Material Symbols Rounded**              |
| Tema          | Light (padrão) + Dark (obrigatório via `.dark`)  |

---

## 2. Tailwind v4 — CSS-first

> ⚠️ **`tailwind.config.js` / `tailwind.config.ts` não existe neste projeto.**
> Toda configuração vive em `src/styles/globals.css` via `@theme`.

### 2.1 Estrutura do globals.css

```css
@import "tailwindcss";

@import url("https://fonts.googleapis.com/css2?family=Nunito:ital,wght@0,300;0,400;0,500;0,600;0,700;0,800;0,900;1,400&family=Material+Symbols+Rounded:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200&display=swap");

@custom-variant dark (&:where(.dark, .dark *));

@theme {
  /* Tipografia */
  --font-sans:    "Nunito", system-ui, sans-serif;
  --font-display: "Nunito", system-ui, sans-serif;

  /* Marca */
  --color-brand:        #2563EB;
  --color-brand-hover:  #1D4ED8;
  --color-brand-light:  #EFF6FF;
  --color-brand-muted:  #DBEAFE;
  --color-brand-border: #BFDBFE;

  /* Semânticas clínicas */
  --color-success:       #10B981;
  --color-success-light: #ECFDF5;
  --color-success-muted: #D1FAE5;
  --color-success-dark:  #059669;

  --color-warning:       #F59E0B;
  --color-warning-light: #FFFBEB;
  --color-warning-muted: #FEF3C7;
  --color-warning-dark:  #D97706;

  --color-danger:        #E11D48;   /* alergias, erros críticos */
  --color-danger-light:  #FFF1F2;
  --color-danger-muted:  #FFE4E6;
  --color-danger-dark:   #BE123C;

  --color-imaging:       #8B5CF6;   /* exames de imagem */
  --color-imaging-light: #F5F3FF;
  --color-imaging-muted: #EDE9FE;

  /* Superfícies — light */
  --color-surface-page:         #F8FAFC;
  --color-surface-card:         #FFFFFF;
  --color-surface-subtle:       #F1F5F9;
  --color-surface-border:       #E2E8F0;
  --color-surface-border-subtle:#F1F5F9;

  /* Conteúdo — light */
  --color-content-primary:   #1E293B;
  --color-content-secondary: #64748B;
  --color-content-tertiary:  #94A3B8;
  --color-content-inverse:   #FFFFFF;

  /* Superfícies — dark */
  --color-dark-surface-page:   #020617;
  --color-dark-surface-card:   #0F172A;
  --color-dark-surface-subtle: #1E293B;
  --color-dark-surface-border: #1E293B;

  /* Conteúdo — dark */
  --color-dark-content-primary:   #F8FAFC;
  --color-dark-content-secondary: #94A3B8;
  --color-dark-content-tertiary:  #475569;

  /* Border radius */
  --radius-xs:  4px;   --radius-sm:  6px;   --radius-md:  8px;
  --radius-lg:  10px;  --radius-xl:  12px;  --radius-2xl: 14px;
  --radius-3xl: 16px;  --radius-4xl: 28px;

  /* Sombras */
  --shadow-card:       0 1px 3px rgba(0,0,0,.07), 0 1px 2px -1px rgba(0,0,0,.05);
  --shadow-card-md:    0 4px 8px -1px rgba(0,0,0,.08), 0 2px 4px -2px rgba(0,0,0,.05);
  --shadow-card-lg:    0 10px 20px -3px rgba(0,0,0,.1), 0 4px 6px -4px rgba(0,0,0,.06);
  --shadow-btn-primary: 0 1px 3px rgba(0,0,0,.1), 0 2px 8px rgba(37,99,235,.3);
  --shadow-focus-brand:   0 0 0 3px rgba(37,99,235,.15);
  --shadow-focus-success: 0 0 0 3px rgba(16,185,129,.15);
  --shadow-focus-danger:  0 0 0 3px rgba(225,29,72,.15);

  /* Espaçamentos */
  --spacing-sidebar: 256px;
  --spacing-topbar:  64px;

  /* Animações */
  --animate-fade-in:        fade-in .2s cubic-bezier(.4,0,.2,1) both;
  --animate-fade-in-scale:  fade-in-scale .15s cubic-bezier(.4,0,.2,1) both;
  --animate-slide-in-right: slide-in-right .2s cubic-bezier(.4,0,.2,1) both;
}

@keyframes fade-in {
  from { opacity: 0; transform: translateY(8px); } to { opacity: 1; transform: none; }
}
@keyframes fade-in-scale {
  from { opacity: 0; transform: scale(.96); } to { opacity: 1; transform: none; }
}
@keyframes slide-in-right {
  from { opacity: 0; transform: translateX(20px); } to { opacity: 1; transform: none; }
}

@plugin '@tailwindcss/forms';

/* Material Symbols */
.material-symbols-rounded {
  font-family: 'Material Symbols Rounded';
  font-variation-settings: 'FILL' 1, 'wght' 400, 'GRAD' 0, 'opsz' 24;
  line-height: 1; display: inline-flex; align-items: center;
  user-select: none; flex-shrink: 0;
}
.ms-sm { font-size: 16px; } .ms-md { font-size: 20px; }
.ms-lg { font-size: 24px; } .ms-xl { font-size: 32px; }
.ms-unfill { font-variation-settings: 'FILL' 0, 'wght' 300, 'GRAD' 0, 'opsz' 24; }

@layer base {
  html { font-family: var(--font-sans); }
}
```

### 2.2 Como usar os tokens no HTML

Os tokens de `@theme` viram classes Tailwind automaticamente:

```html
<!-- ✅ Cores semânticas (tokens) -->
<div class="bg-brand text-content-inverse">Primário</div>
<div class="bg-brand-light text-brand">Sidebar ativo</div>
<div class="bg-danger-light border border-danger-muted text-danger">Alergia</div>

<!-- ✅ Superfícies com dark mode -->
<div class="bg-surface-card dark:bg-dark-surface-card
            border border-surface-border dark:border-dark-surface-border
            text-content-primary dark:text-dark-content-primary
            shadow-card rounded-3xl">
  Card
</div>

<!-- ✅ Sombras e animações -->
<div class="shadow-card hover:shadow-card-md animate-fade-in">...</div>
<button class="shadow-btn-primary">Confirmar</button>

<!-- ❌ NUNCA valores literais -->
<div class="bg-[#2563EB]">  <!-- PROIBIDO -->
```

---

## 3. Tipografia — Nunito

| Uso              | Peso | Tamanho | Classes                                    |
|------------------|------|---------|--------------------------------------------|
| Título de página | 800  | 30–36px | `font-extrabold text-4xl italic`           |
| Título de seção  | 700  | 18–20px | `font-bold text-xl`                        |
| Subtítulo / card | 700  | 16px    | `font-bold text-base`                      |
| Body             | 400–500 | 14–16px | `font-normal text-sm`                   |
| Label / caption  | 600  | 11–12px | `font-semibold text-xs`                    |
| Badge uppercase  | 600  | 10–11px | `font-semibold text-[10px] uppercase tracking-wider` |

---

## 4. Ícones — Material Symbols Rounded

```html
<span class="material-symbols-rounded ms-md">home</span>           <!-- filled, padrão -->
<span class="material-symbols-rounded ms-md ms-unfill">home</span> <!-- outline, inativo -->
```

Tamanhos: `ms-sm`=16px · `ms-md`=20px · `ms-lg`=24px · `ms-xl`=32px

Mapeamento completo de 40+ ícones → `references/icons.md`

---

## 5. Padrões Angular

### 5.1 Componente standalone

```typescript
@Component({
  selector: 'app-[nome]',
  imports: [CommonModule, MatButtonModule], // granular — só os módulos Material usados
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <div class="bg-surface-card dark:bg-dark-surface-card
                border border-surface-border dark:border-dark-surface-border
                rounded-3xl p-6 shadow-card transition-colors duration-200">
    </div>
  `
})
export class ExemploComponent {
  data   = input.required<Tipo>(); // Signals API
  action = output<void>();
}
```

### 5.2 ThemeService

```typescript
@Injectable({ providedIn: 'root' })
export class ThemeService {
  isDark = signal(localStorage.getItem('theme') === 'dark');
  constructor() {
    effect(() => {
      document.documentElement.classList.toggle('dark', this.isDark());
      localStorage.setItem('theme', this.isDark() ? 'dark' : 'light');
    });
  }
  toggle() { this.isDark.update(v => !v); }
}
```

### 5.3 Sidebar — item ativo (padrão obrigatório)

```html
<!-- ✅ bg-brand-light + rounded — NUNCA border lateral -->
<a class="flex items-center gap-2.5 px-3 py-2 rounded-xl text-sm font-semibold
          bg-brand-light text-brand dark:bg-blue-950/30 dark:text-blue-400">
  <span class="material-symbols-rounded ms-sm">home</span>Dashboard
</a>
```

### 5.4 Badges de status clínico

| Status     | Classes Tailwind                                                       |
|------------|------------------------------------------------------------------------|
| Agendada   | `bg-brand-light text-brand border border-brand-muted`                  |
| Confirmada | `bg-success-light text-success-dark border border-success-muted`       |
| Aguardando | `bg-warning-light text-warning-dark border border-warning-muted`       |
| Cancelada  | `bg-danger-light text-danger border border-danger-muted`               |
| Concluída  | `bg-surface-subtle text-content-secondary border border-surface-border`|

Base: `rounded-full px-3 py-0.5 text-xs font-semibold border`

### 5.5 Alerta de alergia — CRÍTICO

```html
<div role="alert"
     class="flex gap-3 items-start p-4 rounded-xl
            bg-danger-light border border-danger-muted
            dark:bg-rose-950/20 dark:border-rose-900">
  <span class="material-symbols-rounded ms-lg text-danger">warning</span>
  <div>
    <p class="font-bold text-sm text-danger">Alergia registrada</p>
    <p class="text-sm text-danger/80">{{ alergia }}</p>
  </div>
</div>
```

---

## 6. Workflow Figma → Angular

1. **Analisar** — comparar Figma com tokens acima
2. **Mapear desvios** — tabela `Elemento | Figma | Token correto | Impacto`
3. **Gerar** — Angular standalone com dark mode e tokens semânticos
4. **Validar checklist:**

```
□ Nunito em tudo (nunca Inter / Roboto / Arial)
□ Material Symbols Rounded (nunca emojis como ícones de UI)
□ Classes semânticas: bg-brand, bg-danger, bg-surface-card... (nunca bg-[#hex])
□ Tokens definidos em globals.css @theme (nunca tailwind.config.ts)
□ Sidebar ativa: bg-brand-light rounded-xl (nunca border-right)
□ dark: variantes em todos os elementos visuais
□ ChangeDetectionStrategy.OnPush
□ input.required<T>() e output<T>() — Signals API
□ Angular Material para inputs, selects, datepicker, tabelas, diálogos (nunca recriar à mão)
□ Alertas de alergia: danger + role="alert"
□ Acessibilidade: labels, aria-label, contraste 4.5:1
```

---

## 7. Angular Material — quando usar (e quando NÃO)

Regra: se Material já tem o componente, **use Material**; se Tailwind resolve com utilitários,
**use Tailwind**. Nunca recrie do zero algo que qualquer um dos dois já entrega.

| ✅ Usar Angular Material         | ❌ Não usar Material (Tailwind + tokens) |
|---------------------------------|------------------------------------------|
| `matInput` / `<mat-form-field>` | Cards, layouts, grids                    |
| `<mat-select>`                  | Badges, chips de status clínico          |
| `<mat-datepicker>`              | Sidebar, navegação                       |
| `<mat-table>`                   | Tipografia e texto                       |
| `<mat-dialog>`                  | Espaçamento, cor, sombra (utilitários)   |
| `MatSnackBar` (toasts)          |                                          |
| `<mat-menu>`, `<mat-button>`    |                                          |

> Botões: prefira `mat-button`/`mat-flat-button` e estilize via tokens do tema Material +
> classes utilitárias — não escreva CSS de botão do zero.

> **Tema Material × tokens:** alinhe a paleta do Angular Material aos tokens de marca
> (`--color-brand`, etc.) definidos no `@theme`. Não duplique cores em SCSS de componente.

---

## 8. Erros comuns

| ❌ Nunca                              | ✅ Sempre                                   |
|--------------------------------------|---------------------------------------------|
| `tailwind.config.ts` com tokens      | `@theme { }` em `globals.css`              |
| `bg-[#2563EB]` / `color: #2563EB`    | `bg-brand` / `text-brand`                  |
| `dark:bg-slate-900` (valor literal)  | `dark:bg-dark-surface-card` (semântico)    |
| `font-family: 'Inter'`               | `font-sans` → Nunito via `@theme`          |
| Emoji 🏠 como ícone de UI            | `<span class="material-symbols-rounded">`  |
| `border-r-4 border-brand` na sidebar | `bg-brand-light rounded-xl`               |
| `@Input() data: Tipo`                | `data = input.required<Tipo>()`            |
| `NgModule` no imports                | `standalone: true` + imports granulares    |

---

## 9. Referências complementares

Leia só quando necessário:

- `references/tokens.md` — globals.css completo com todos os tokens
- `references/icons.md` — 40+ ícones semânticos mapeados
- `references/components.md` — Código Angular de 11 componentes recorrentes