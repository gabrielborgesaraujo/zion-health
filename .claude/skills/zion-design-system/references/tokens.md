# Tokens Reference — HealthCare Design System (Tailwind v4)

> Todos os tokens vivem em `src/styles/globals.css` dentro do bloco `@theme { }`.
> O Tailwind v4 os converte automaticamente em classes utilitárias e variáveis CSS.
> **Não existe `tailwind.config.ts` neste projeto.**

---

## globals.css — arquivo canônico completo

```css
/* src/styles/globals.css */

@import "tailwindcss";

/* ── Google Fonts: Nunito + Material Symbols Rounded ── */
@import url("https://fonts.googleapis.com/css2?family=Nunito:ital,wght@0,300;0,400;0,500;0,600;0,700;0,800;0,900;1,400&family=Material+Symbols+Rounded:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200&display=swap");

/* ── Dark mode via classe .dark no <html> ── */
@custom-variant dark (&:where(.dark, .dark *));

/* ══════════════════════════════════════════════════════════════
   DESIGN TOKENS
   Definidos aqui → disponíveis como classes Tailwind em todo app
══════════════════════════════════════════════════════════════ */
@theme {

  /* ─────────────────────────────
     TIPOGRAFIA
  ───────────────────────────── */
  --font-sans:    "Nunito", system-ui, sans-serif;
  --font-display: "Nunito", system-ui, sans-serif;

  /* ─────────────────────────────
     MARCA / BRAND (blue-600 base)
  ───────────────────────────── */
  --color-brand:         #2563EB;   /* ação primária, links, itens ativos */
  --color-brand-hover:   #1D4ED8;   /* hover de botões e links             */
  --color-brand-light:   #EFF6FF;   /* fundo de item ativo na sidebar      */
  --color-brand-muted:   #DBEAFE;   /* chip selecionado, badge             */
  --color-brand-border:  #BFDBFE;   /* borda de focus, dividers            */

  /* ─────────────────────────────
     SEMÂNTICAS CLÍNICAS
  ───────────────────────────── */

  /* Sucesso / Saúde OK */
  --color-success:        #10B981;
  --color-success-light:  #ECFDF5;
  --color-success-muted:  #D1FAE5;
  --color-success-dark:   #059669;

  /* Atenção / Pendente */
  --color-warning:        #F59E0B;
  --color-warning-light:  #FFFBEB;
  --color-warning-muted:  #FEF3C7;
  --color-warning-dark:   #D97706;

  /* Perigo / Alergia / Crítico */
  --color-danger:         #E11D48;
  --color-danger-light:   #FFF1F2;
  --color-danger-muted:   #FFE4E6;
  --color-danger-dark:    #BE123C;

  /* Imagens médicas (Raio-X, Ressonância) */
  --color-imaging:        #8B5CF6;
  --color-imaging-light:  #F5F3FF;
  --color-imaging-muted:  #EDE9FE;

  /* ─────────────────────────────
     SUPERFÍCIES — LIGHT MODE
  ───────────────────────────── */
  --color-surface-page:          #F8FAFC;   /* fundo geral da app          */
  --color-surface-card:          #FFFFFF;   /* cards, sidebar, topbar      */
  --color-surface-subtle:        #F1F5F9;   /* table header, fundo sutil   */
  --color-surface-border:        #E2E8F0;   /* bordas padrão               */
  --color-surface-border-subtle: #F1F5F9;   /* separadores internos        */

  /* ─────────────────────────────
     CONTEÚDO — LIGHT MODE
  ───────────────────────────── */
  --color-content-primary:   #1E293B;   /* texto principal  */
  --color-content-secondary: #64748B;   /* texto secundário */
  --color-content-tertiary:  #94A3B8;   /* placeholder, disabled */
  --color-content-inverse:   #FFFFFF;   /* texto sobre fundos escuros */

  /* ─────────────────────────────
     SUPERFÍCIES — DARK MODE
  ───────────────────────────── */
  --color-dark-surface-page:          #020617;   /* slate-950 */
  --color-dark-surface-card:          #0F172A;   /* slate-900 */
  --color-dark-surface-subtle:        #1E293B;   /* slate-800 */
  --color-dark-surface-border:        #1E293B;   /* slate-800 */
  --color-dark-surface-border-subtle: #0F172A;   /* slate-900 */

  /* ─────────────────────────────
     CONTEÚDO — DARK MODE
  ───────────────────────────── */
  --color-dark-content-primary:   #F8FAFC;   /* slate-50  */
  --color-dark-content-secondary: #94A3B8;   /* slate-400 */
  --color-dark-content-tertiary:  #475569;   /* slate-600 */

  /* ─────────────────────────────
     BORDER RADIUS
  ───────────────────────────── */
  --radius-xs:   4px;    /* chip de status muito pequeno  */
  --radius-sm:   6px;    /* botões de paginação           */
  --radius-md:   8px;    /* inputs, slots de horário      */
  --radius-lg:   10px;   /* botões padrão                 */
  --radius-xl:   12px;   /* cards menores                 */
  --radius-2xl:  14px;   /* cards padrão                  */
  --radius-3xl:  16px;   /* cards maiores, painéis        */
  --radius-4xl:  28px;   /* modais                        */

  /* ─────────────────────────────
     SOMBRAS
  ───────────────────────────── */
  --shadow-card:
    0 1px 3px rgba(0,0,0,.07),
    0 1px 2px -1px rgba(0,0,0,.05);

  --shadow-card-md:
    0 4px 8px -1px rgba(0,0,0,.08),
    0 2px 4px -2px rgba(0,0,0,.05);

  --shadow-card-lg:
    0 10px 20px -3px rgba(0,0,0,.1),
    0 4px 6px -4px rgba(0,0,0,.06);

  --shadow-btn-primary:
    0 1px 3px rgba(0,0,0,.1),
    0 2px 8px rgba(37,99,235,.3);

  --shadow-focus-brand:    0 0 0 3px rgba(37,99,235,.15);
  --shadow-focus-success:  0 0 0 3px rgba(16,185,129,.15);
  --shadow-focus-danger:   0 0 0 3px rgba(225,29,72,.15);

  /* ─────────────────────────────
     ESPAÇAMENTOS CUSTOMIZADOS
  ───────────────────────────── */
  --spacing-sidebar: 256px;   /* largura fixa da sidebar   */
  --spacing-topbar:  64px;    /* altura fixa da topbar     */

  /* ─────────────────────────────
     ANIMAÇÕES
  ───────────────────────────── */
  --animate-fade-in:
    fade-in .2s cubic-bezier(.4,0,.2,1) both;

  --animate-fade-in-scale:
    fade-in-scale .15s cubic-bezier(.4,0,.2,1) both;

  --animate-slide-in-right:
    slide-in-right .2s cubic-bezier(.4,0,.2,1) both;

  --animate-slide-in-up:
    slide-in-up .2s cubic-bezier(.4,0,.2,1) both;
}

/* ── Keyframes ── */
@keyframes fade-in {
  from { opacity: 0; transform: translateY(8px); }
  to   { opacity: 1; transform: none; }
}
@keyframes fade-in-scale {
  from { opacity: 0; transform: scale(.96); }
  to   { opacity: 1; transform: none; }
}
@keyframes slide-in-right {
  from { opacity: 0; transform: translateX(20px); }
  to   { opacity: 1; transform: none; }
}
@keyframes slide-in-up {
  from { opacity: 0; transform: translateY(16px); }
  to   { opacity: 1; transform: none; }
}

/* ── Plugins ── */
@plugin '@tailwindcss/forms';

/* ── Material Symbols Rounded ── */
.material-symbols-rounded {
  font-family: 'Material Symbols Rounded';
  font-weight: normal;
  font-style: normal;
  font-variation-settings: 'FILL' 1, 'wght' 400, 'GRAD' 0, 'opsz' 24;
  line-height: 1;
  letter-spacing: normal;
  text-transform: none;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  white-space: nowrap;
  -webkit-font-smoothing: antialiased;
  user-select: none;
  flex-shrink: 0;
  vertical-align: middle;
}
.ms-sm  { font-size: 16px; }
.ms-md  { font-size: 20px; }
.ms-lg  { font-size: 24px; }
.ms-xl  { font-size: 32px; }
.ms-unfill {
  font-variation-settings: 'FILL' 0, 'wght' 300, 'GRAD' 0, 'opsz' 24;
}

/* ── Base layer ── */
@layer base {
  html {
    font-family: var(--font-sans);
    -webkit-font-smoothing: antialiased;
  }
  *,
  *::before,
  *::after {
    border-color: var(--color-surface-border);
  }
}
```

---

## Tabela de referência rápida — classes geradas pelo @theme

| Token `@theme`              | Classe Tailwind gerada          | Uso                         |
|-----------------------------|---------------------------------|-----------------------------|
| `--color-brand`             | `bg-brand` / `text-brand`       | Botões primários            |
| `--color-brand-light`       | `bg-brand-light`                | Sidebar ativo, info leve    |
| `--color-brand-muted`       | `bg-brand-muted`                | Chips selecionados          |
| `--color-success`           | `bg-success` / `text-success`   | Status confirmado           |
| `--color-danger`            | `bg-danger` / `text-danger`     | Alergias, erros             |
| `--color-surface-card`      | `bg-surface-card`               | Cards e painéis             |
| `--color-surface-page`      | `bg-surface-page`               | Fundo geral                 |
| `--color-surface-border`    | `border-surface-border`         | Bordas padrão               |
| `--color-content-primary`   | `text-content-primary`          | Texto principal             |
| `--color-content-secondary` | `text-content-secondary`        | Texto auxiliar              |
| `--shadow-card`             | `shadow-card`                   | Sombra de card              |
| `--shadow-btn-primary`      | `shadow-btn-primary`            | Botão primário              |
| `--animate-fade-in`         | `animate-fade-in`               | Entrada de elementos        |
| `--spacing-sidebar`         | `w-sidebar` / `ml-sidebar`      | Layout com sidebar          |

> Tokens dark equivalentes: `dark:bg-dark-surface-card`, `dark:text-dark-content-primary`, etc.