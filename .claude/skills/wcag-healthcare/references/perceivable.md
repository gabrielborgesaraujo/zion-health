# Perceptível — WCAG 2.2 Critérios Detalhados

## 1.1 Alternativas em Texto

### 1.1.1 Conteúdo não-textual (A)
Todo conteúdo não-textual tem alternativa textual equivalente.

**Imagens no projeto:**
```html
<!-- Foto de médico -->
<img src="ana-souza.jpg" alt="Dra. Ana Souza, Cardiologista">

<!-- Imagem decorativa -->
<img src="bg-pattern.svg" alt="" role="presentation">

<!-- Gráfico de sinais vitais -->
<img src="ecg-chart.png"
     alt="Eletrocardiograma de 14/10/2023 — ritmo sinusal normal, frequência 72 bpm">

<!-- Ícone Material Symbols sozinho (nunca como único conteúdo informativo) -->
<span class="material-symbols-rounded" aria-hidden="true">download</span>
<!-- O botão pai precisa de aria-label -->
```

**Avatares de usuário:**
```html
<!-- Avatar com foto -->
<img src="usuario.jpg"
     alt="Foto de perfil de Ricardo Costa"
     class="w-9 h-9 rounded-full">

<!-- Avatar com iniciais (sem img) — não precisa de alt -->
<div aria-hidden="true"
     class="w-9 h-9 rounded-full bg-brand-light text-brand font-bold flex items-center justify-center">
  RC
</div>
```

---

## 1.3 Adaptável

### 1.3.1 Informação e Relações (A)
Estrutura e relacionamentos transmitidos visualmente são disponibilizados programaticamente.

```html
<!-- ✅ Seção com heading correto -->
<section aria-labelledby="med-hoje-titulo">
  <h2 id="med-hoje-titulo" class="font-bold text-xl text-content-primary">
    Medicamentos de Hoje
  </h2>
  <!-- conteúdo -->
</section>

<!-- ✅ Lista de navegação -->
<nav aria-label="Menu principal">
  <ul role="list">
    <li><a href="/dashboard" aria-current="page">Dashboard</a></li>
    <li><a href="/agenda">Agenda</a></li>
  </ul>
</nav>

<!-- ✅ Grupo de campos relacionados -->
<fieldset>
  <legend class="font-semibold text-sm text-content-primary mb-3">
    Tipo de consulta
  </legend>
  <div class="flex gap-3">
    <label class="flex items-center gap-2 cursor-pointer">
      <input type="radio" name="tipo" value="teleconsulta">
      <span>Teleconsulta</span>
    </label>
    <label class="flex items-center gap-2 cursor-pointer">
      <input type="radio" name="tipo" value="presencial">
      <span>Presencial</span>
    </label>
  </div>
</fieldset>
```

### 1.3.3 Características Sensoriais (A)
Instruções não dependem apenas de forma, cor, posição ou som.

```html
<!-- ❌ ERRADO — depende de posição -->
<p>Clique no botão verde à direita para confirmar.</p>

<!-- ✅ CORRETO -->
<p>Clique em <strong>Confirmar Agendamento</strong> para finalizar.</p>
```

### 1.3.4 Orientação (AA)
Conteúdo não restringe orientação de tela (portrait/landscape).

```css
/* Nunca bloquear orientação no CSS */
/* ❌ @media (orientation: portrait) { display: none; } */
```

### 1.3.5 Identificar Propósito do Input (AA)
Campos de formulário identificam seu propósito com autocomplete.

```html
<!-- Campos comuns na plataforma -->
<input type="text" id="nome" name="name" autocomplete="name">
<input type="email" id="email" name="email" autocomplete="email">
<input type="tel" id="telefone" name="tel" autocomplete="tel">
<input type="date" id="nascimento" name="bday" autocomplete="bday">
```

---

## 1.4 Distinguível

### 1.4.1 Uso de Cor (A)
Cor não é o único meio visual para transmitir informação.

```html
<!-- ❌ ERRADO — só cor distingue os status -->
<span class="text-green-500">Confirmada</span>
<span class="text-red-500">Cancelada</span>

<!-- ✅ CORRETO — cor + texto + ícone -->
<span class="inline-flex items-center gap-1 px-3 py-0.5 rounded-full text-xs font-semibold
             bg-success-light text-success-dark border border-success-muted">
  <span class="material-symbols-rounded ms-sm" aria-hidden="true">check_circle</span>
  Confirmada
</span>

<span class="inline-flex items-center gap-1 px-3 py-0.5 rounded-full text-xs font-semibold
             bg-danger-light text-danger border border-danger-muted">
  <span class="material-symbols-rounded ms-sm" aria-hidden="true">cancel</span>
  Cancelada
</span>
```

**Campos com erro — nunca só borda vermelha:**
```html
<input aria-invalid="true"
       class="border-danger ring-1 ring-danger/30
              [&:not([aria-invalid=true])]:border-surface-border">
<!-- Sempre acompanhado de mensagem de texto (ver 3.3.1) -->
```

### 1.4.3 Contraste (Mínimo) (AA) — pares obrigatórios

| Combinação                          | Ratio mínimo | Verificado |
|-------------------------------------|--------------|------------|
| Texto normal sobre qualquer fundo   | 4.5:1        | sempre     |
| Texto grande (18pt+ ou 14pt bold)   | 3:1          | sempre     |
| Placeholder de input                | 4.5:1        | ⚠️ verificar |
| Texto desabilitado                  | Isento       | —          |

**Verificador rápido de contraste (use antes de aprovar qualquer cor):**
- [https://webaim.org/resources/contrastchecker/](https://webaim.org/resources/contrastchecker/)
- [https://www.siegemedia.com/contrast-ratio](https://www.siegemedia.com/contrast-ratio)

### 1.4.4 Redimensionar Texto (AA)
Texto redimensionável até 200% sem perda de conteúdo ou funcionalidade.

```css
/* Use rem/em — nunca px para font-size em body text */
/* Tailwind usa rem por padrão — OK ✅ */
/* Nunca: font-size: 14px em body text */
```

### 1.4.10 Reflow (AA)
Conteúdo não requer scroll horizontal em 320px de largura.

```html
<!-- Layouts responsivos obrigatórios -->
<div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
<!-- Use max-w e overflow-x-hidden nos containers principais -->
```

### 1.4.11 Contraste de Componentes UI (AA)
Bordas de inputs, checkboxes, switches: mínimo 3:1 contra fundo adjacente.

```html
<!-- border-surface-border (#E2E8F0) sobre white (#FFF) = 1.4:1 ❌ muito baixo -->
<!-- Solução: usar border-slate-300 (#CBD5E1) sobre white = 2.0:1 -->
<!-- Ou adicionar background sutil ao input -->
<input class="border-2 border-slate-300 focus-visible:border-brand bg-surface-subtle">
```

### 1.4.12 Espaçamento de Texto (AA)
Ao sobrescrever: line-height ≥ 1.5x, letter-spacing ≥ 0.12em, word-spacing ≥ 0.16em — sem perda de conteúdo.

```css
/* Nunca altura fixa em containers de texto */
/* ❌ height: 40px em parágrafos */
/* ✅ min-height: 40px ou sem altura definida */
```

### 1.4.13 Conteúdo em Hover ou Foco (AA)
Tooltips e dropdowns abertos por hover/foco devem ser: dismissable (Escape), hoverable, persistente.

```html
<!-- Tooltip acessível -->
<div class="relative group">
  <button aria-describedby="tooltip-1">
    <span class="material-symbols-rounded ms-sm" aria-hidden="true">info</span>
    <span class="sr-only">Informações sobre teleconsulta</span>
  </button>
  <div id="tooltip-1" role="tooltip"
       class="absolute bottom-full left-1/2 -translate-x-1/2 mb-2
              bg-slate-900 text-white text-xs px-3 py-2 rounded-lg
              opacity-0 group-hover:opacity-100 group-focus-within:opacity-100
              pointer-events-none group-hover:pointer-events-auto
              transition-opacity whitespace-nowrap z-50">
    Consulta por videochamada
  </div>
</div>
```