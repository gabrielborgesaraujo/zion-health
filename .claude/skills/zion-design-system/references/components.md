# Components Reference — HealthCare Design System

Código de referência para os 15 componentes mais recorrentes da plataforma.
Use como ponto de partida — adapte para o contexto específico de cada tela.

---

## 1. Botões

```html
<!-- Primário -->
<button class="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl
               bg-blue-600 hover:bg-blue-700 text-white font-semibold text-sm
               shadow-btn-primary transition-all duration-150
               hover:-translate-y-px active:translate-y-0
               focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-600 focus-visible:ring-offset-2">
  <span class="material-symbols-rounded ms-sm">videocam</span>
  Entrar na Sala
</button>

<!-- Secundário -->
<button class="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl
               bg-white dark:bg-slate-900 border border-slate-200 dark:border-slate-700
               text-slate-700 dark:text-slate-300 font-medium text-sm
               shadow-card hover:shadow-card-md transition-all duration-150 hover:-translate-y-px">
  Detalhes
</button>

<!-- Destrutivo -->
<button class="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl
               bg-rose-600 hover:bg-rose-700 text-white font-semibold text-sm
               transition-all duration-150">
  <span class="material-symbols-rounded ms-sm">delete</span>
  Excluir
</button>

<!-- Ghost / Link -->
<button class="text-blue-600 dark:text-blue-400 font-semibold text-sm
               hover:underline transition-colors">
  Ver todos
</button>
```

---

## 2. Card padrão

```html
<div class="bg-white dark:bg-slate-900 border border-slate-200 dark:border-slate-800
            rounded-2xl p-6 shadow-card hover:shadow-card-md
            transition-all duration-150">
  <!-- conteúdo -->
</div>
```

---

## 3. Badge de status clínico

```typescript
// badge-status.component.ts
type StatusClinical = 'agendada' | 'confirmada' | 'aguardando' | 'cancelada' | 'concluida';

const STATUS_CLASSES: Record<StatusClinical, string> = {
  agendada:   'bg-blue-50 text-blue-700 border-blue-100 dark:bg-blue-950/30 dark:text-blue-400 dark:border-blue-900',
  confirmada: 'bg-emerald-50 text-emerald-700 border-emerald-100 dark:bg-emerald-950/20 dark:text-emerald-400',
  aguardando: 'bg-amber-50 text-amber-700 border-amber-100 dark:bg-amber-950/20 dark:text-amber-400',
  cancelada:  'bg-rose-50 text-rose-700 border-rose-100 dark:bg-rose-950/20 dark:text-rose-400',
  concluida:  'bg-slate-100 text-slate-600 border-slate-200 dark:bg-slate-800 dark:text-slate-400',
};
```

```html
<span class="inline-flex items-center px-3 py-0.5 rounded-full text-xs font-semibold border"
      [class]="STATUS_CLASSES[status]">
  {{ STATUS_LABELS[status] }}
</span>
```

---

## 4. Item de sidebar

```html
<nav class="flex flex-col gap-1 px-3 py-5">
  <!-- Item ativo -->
  <a routerLink="/dashboard" routerLinkActive="active"
     class="flex items-center gap-2.5 px-3 py-2 rounded-xl text-sm font-medium
            transition-all duration-150 cursor-pointer
            text-slate-500 dark:text-slate-400
            hover:bg-slate-100 dark:hover:bg-slate-800 hover:text-slate-800 dark:hover:text-slate-200
            [&.active]:bg-blue-50 [&.active]:dark:bg-blue-950/30
            [&.active]:text-blue-600 [&.active]:dark:text-blue-400 [&.active]:font-semibold">
    <span class="material-symbols-rounded ms-sm ms-unfill
                 [&.active]:!font-variation-settings-fill-1">home</span>
    Dashboard
  </a>
</nav>
```

---

## 5. Topbar

```html
<header class="h-16 bg-white dark:bg-slate-900 border-b border-slate-200 dark:border-slate-800
               flex items-center justify-end gap-2.5 px-8 flex-shrink-0 z-10">
  <!-- Botão de tema -->
  <button (click)="themeService.toggle()"
          class="w-9 h-9 rounded-xl bg-slate-100 dark:bg-slate-800
                 border border-slate-200 dark:border-slate-700
                 flex items-center justify-center text-slate-500
                 hover:border-blue-300 hover:bg-blue-50 transition-all">
    <span class="material-symbols-rounded ms-md">
      {{ themeService.isDark() ? 'light_mode' : 'dark_mode' }}
    </span>
  </button>

  <!-- Notificações -->
  <div class="relative w-9 h-9 rounded-xl bg-slate-100 dark:bg-slate-800
              border border-slate-200 dark:border-slate-700
              flex items-center justify-center cursor-pointer">
    <span class="material-symbols-rounded ms-md text-slate-500">notifications</span>
    <span class="absolute top-1.5 right-1.5 w-2 h-2 bg-rose-600 rounded-full
                 border-2 border-white dark:border-slate-900"></span>
  </div>

  <!-- Avatar -->
  <div class="w-9 h-9 rounded-full bg-blue-100 dark:bg-blue-950/30
              text-blue-700 dark:text-blue-400
              flex items-center justify-center text-xs font-bold
              border-2 border-white dark:border-slate-900 shadow-card cursor-pointer">
    RC
  </div>
</header>
```

---

## 6. Hero card — próxima consulta

```html
<div class="bg-blue-50 dark:bg-blue-950/10 border border-blue-100 dark:border-blue-900/30
            rounded-2xl overflow-hidden shadow-card-md
            grid grid-cols-[1fr_280px] min-h-[220px]">
  <div class="p-8 flex flex-col justify-center gap-1">
    <div class="flex items-center gap-2.5 mb-3">
      <span class="inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-bold uppercase tracking-wider
                   bg-blue-100 dark:bg-blue-900/40 text-blue-800 dark:text-blue-300">
        <span class="w-1.5 h-1.5 rounded-full bg-blue-600 animate-pulse"></span>
        Próxima Consulta
      </span>
      <span class="flex items-center gap-1 text-sm text-slate-500">
        <span class="material-symbols-rounded ms-sm">schedule</span>
        Daqui a 20 min
      </span>
    </div>
    <h2 class="font-bold text-2xl text-slate-900 dark:text-slate-50 tracking-tight">Dra. Ana Souza</h2>
    <p class="font-semibold text-base text-blue-600 dark:text-blue-400">Cardiologista</p>
    <div class="flex items-center gap-2 text-sm text-slate-600 dark:text-slate-400 mt-1 mb-5">
      <span class="material-symbols-rounded ms-sm">event</span>
      Hoje, 14:00 · Teleconsulta · 30 min
    </div>
    <div class="flex gap-2.5">
      <!-- btn primário -->
      <!-- btn secundário -->
    </div>
  </div>
  <div class="relative overflow-hidden">
    <img [src]="doctor.photo" [alt]="doctor.name"
         class="w-full h-full object-cover object-top">
    <div class="absolute inset-0 bg-gradient-to-r from-blue-50 dark:from-[#0a0f1e] to-transparent"></div>
  </div>
</div>
```

---

## 7. Tabela de documentos

```html
<div class="bg-white dark:bg-slate-900 border border-slate-200 dark:border-slate-800 rounded-2xl overflow-hidden shadow-card">
  <!-- Header -->
  <div class="grid grid-cols-[1fr_120px_130px_120px] px-5 py-3
              bg-slate-50 dark:bg-slate-800 border-b border-slate-200 dark:border-slate-700">
    <span class="text-[11px] font-bold uppercase tracking-widest text-slate-400">Documento</span>
    <span class="text-[11px] font-bold uppercase tracking-widest text-slate-400">Tipo</span>
    <span class="text-[11px] font-bold uppercase tracking-widest text-slate-400">Data</span>
    <span class="text-[11px] font-bold uppercase tracking-widest text-slate-400 text-right">Ações</span>
  </div>
  <!-- Rows via *ngFor -->
  <div *ngFor="let doc of documents"
       class="grid grid-cols-[1fr_120px_130px_120px] px-5 py-3.5
              border-t border-slate-100 dark:border-slate-800
              hover:bg-slate-50 dark:hover:bg-slate-800/50 transition-colors cursor-pointer">
    <!-- doc info, badge, date, actions -->
  </div>
</div>
```

---

## 8. Slot de horário (agendamento)

```html
<!-- Slot disponível -->
<button class="px-4 py-2.5 rounded-xl text-sm font-medium text-center
               bg-slate-100 dark:bg-slate-800
               border-[1.5px] border-slate-200 dark:border-slate-700
               text-slate-600 dark:text-slate-400
               hover:border-blue-300 hover:bg-blue-50 hover:text-blue-700
               dark:hover:border-blue-700 dark:hover:bg-blue-950/20 dark:hover:text-blue-400
               transition-all duration-150">
  09:00
</button>

<!-- Slot selecionado -->
<button class="px-4 py-2.5 rounded-xl text-sm font-semibold text-center
               bg-blue-600 border-[1.5px] border-blue-600 text-white
               shadow-[0_0_0_2px_white,0_0_0_4px_#2563EB]
               dark:shadow-[0_0_0_2px_#0f172a,0_0_0_4px_#2563EB]">
  09:00
</button>

<!-- Slot indisponível -->
<button disabled
        class="px-4 py-2.5 rounded-xl text-sm font-medium text-center
               opacity-35 cursor-not-allowed line-through
               bg-slate-100 dark:bg-slate-800 text-slate-400">
  10:30
</button>
```

---

## 9. Bloco de recomendação da IA

```html
<div class="flex gap-3 items-start p-4 rounded-xl
            bg-blue-50/60 dark:bg-blue-950/15
            border border-blue-200/60 dark:border-blue-900/40">
  <div class="w-10 h-10 rounded-full bg-blue-100/80 dark:bg-blue-900/40
              flex items-center justify-center flex-shrink-0">
    <span class="material-symbols-rounded ms-lg text-blue-600 dark:text-blue-400">auto_awesome</span>
  </div>
  <div>
    <p class="text-sm font-bold text-slate-800 dark:text-slate-200 mb-1">Recomendação da IA</p>
    <p class="text-sm text-slate-500 dark:text-slate-400 leading-relaxed">
      Baseado nos sintomas de <strong class="text-blue-600 dark:text-blue-400">tosse seca</strong>
      e <strong class="text-blue-600 dark:text-blue-400">dor no peito</strong>, recomendamos:
      <u class="text-slate-800 dark:text-slate-200 font-semibold">Cardiologista</u>.
    </p>
  </div>
</div>
```

---

## 10. Alerta de alergia (CRÍTICO)

```html
<!-- NUNCA remova role="alert". SEMPRE use rose-600. -->
<div role="alert"
     class="flex gap-3 items-start p-4 rounded-xl
            bg-rose-50 dark:bg-rose-950/20
            border border-rose-200 dark:border-rose-900">
  <span class="material-symbols-rounded ms-lg text-rose-600 dark:text-rose-400 flex-shrink-0">warning</span>
  <div>
    <p class="font-bold text-sm text-rose-700 dark:text-rose-400">Alergia registrada</p>
    <p class="text-sm text-rose-600 dark:text-rose-500 mt-0.5">{{ alergia.descricao }}</p>
  </div>
</div>
```

---

## 11. Card de medicamento (lista diária)

```html
<div class="flex items-center justify-between px-5 py-4
            border-t border-slate-100 dark:border-slate-800
            hover:bg-slate-50 dark:hover:bg-slate-800/50 transition-colors">
  <div class="flex items-center gap-4">
    <!-- Bloco de horário -->
    <div class="w-16 h-16 rounded-xl flex flex-col items-center justify-center gap-0.5"
         [class]="TIME_BG[period]">
      <span class="text-[9px] font-bold uppercase tracking-widest" [class]="TIME_LABEL[period]">
        {{ period }}
      </span>
      <span class="text-lg font-bold" [class]="TIME_VALUE[period]">{{ time }}</span>
    </div>
    <!-- Info do medicamento -->
    <div>
      <p class="font-bold text-base text-slate-800 dark:text-slate-200" [class.line-through]="taken">
        {{ med.nome }}
      </p>
      <p class="text-xs text-slate-500 dark:text-slate-400 mt-0.5">{{ med.dose }}</p>
    </div>
  </div>
  <!-- Checkbox -->
  <div class="w-6 h-6 rounded-md border-2 cursor-pointer flex items-center justify-center
              transition-all duration-150"
       [class]="taken
         ? 'bg-emerald-500 border-emerald-500'
         : 'bg-white dark:bg-slate-900 border-slate-300 dark:border-slate-600 hover:border-emerald-400'"
       (click)="toggle()">
    <span *ngIf="taken" class="material-symbols-rounded ms-sm text-white">check</span>
  </div>
</div>
```