# Compreensível — WCAG 2.2 Critérios Detalhados

## 3.1 Legível

### 3.1.1 Idioma da Página (A)
```html
<html lang="pt-BR">
```

### 3.1.2 Idioma de Partes (AA)
Termos em outro idioma marcados com lang.
```html
<span lang="en">check-in</span>
<abbr title="Índice de Massa Corporal" lang="pt-BR">IMC</abbr>
```

---

## 3.2 Previsível

### 3.2.1 Em Foco (A)
Apenas receber foco não causa mudança de contexto.
```html
<!-- ❌ Nunca submeter formulário ou navegar ao focar -->
<!-- ❌ <select (focus)="navigate($event)"> -->

<!-- ✅ Mudança só em ação intencional do usuário -->
<select (change)="onSpecialtyChange($event)">
```

### 3.2.2 Em Entrada (A)
Mudar o valor de um componente não muda o contexto automaticamente.
```html
<!-- ❌ Seletor de especialidade que navega ao selecionar -->
<!-- ✅ Seletor que filtra lista — sem navegação automática -->
```

### 3.2.6 Ajuda Consistente — NOVO WCAG 2.2 (AA)
Mecanismos de ajuda na mesma posição em todas as páginas.

```html
<!-- Link de ajuda/suporte: SEMPRE no rodapé da sidebar ou no mesmo canto -->
<!-- Deve aparecer em todas as telas na mesma posição -->
<div class="border-t border-surface-border p-4">
  <a href="/ajuda"
     class="flex items-center gap-2 text-sm font-medium text-content-secondary
            hover:text-brand focus-visible:ring-2 focus-visible:ring-brand
            rounded-lg px-2 py-1.5 transition-colors">
    <span class="material-symbols-rounded ms-sm" aria-hidden="true">help</span>
    Central de Ajuda
  </a>
</div>
```

---

## 3.3 Assistência na Entrada

### 3.3.1 Identificação de Erros (A)
Erros detectados automaticamente identificados e descritos ao usuário em texto.

```html
<!-- Estado com erro -->
<div class="flex flex-col gap-1.5" [class.has-error]="field.invalid && field.touched">

  <label for="cpf" class="text-sm font-semibold text-content-primary">
    CPF <span aria-hidden="true" class="text-danger">*</span>
    <span class="sr-only">(obrigatório)</span>
  </label>

  <input id="cpf" type="text" inputmode="numeric"
         [attr.aria-invalid]="field.invalid && field.touched ? 'true' : 'false'"
         aria-describedby="cpf-hint cpf-error"
         class="px-4 py-2.5 rounded-xl border-2 text-sm
                border-surface-border focus-visible:border-brand
                [aria-invalid=true]:border-danger
                [aria-invalid=true]:focus-visible:ring-danger/20">

  <p id="cpf-hint" class="text-xs text-content-secondary">
    Somente números, sem pontuação.
  </p>

  <!-- Erro: visível apenas quando inválido E tocado -->
  <p id="cpf-error" role="alert"
     [class.hidden]="!(field.invalid && field.touched)"
     class="flex items-center gap-1 text-xs font-medium text-danger">
    <span class="material-symbols-rounded ms-sm" aria-hidden="true">error</span>
    <span *ngIf="field.errors?.['required']">CPF é obrigatório.</span>
    <span *ngIf="field.errors?.['pattern']">CPF inválido. Use apenas 11 números.</span>
  </p>
</div>
```

### 3.3.2 Rótulos ou Instruções (A)
Inputs que requerem formato específico têm instruções.

```html
<!-- Data de nascimento com formato explícito -->
<label for="nascimento">
  Data de nascimento
  <span class="text-xs font-normal text-content-secondary ml-1">(DD/MM/AAAA)</span>
</label>
<input id="nascimento" type="text" inputmode="numeric"
       placeholder="ex: 15/03/1985"
       aria-describedby="nasc-formato">
<p id="nasc-formato" class="sr-only">
  Insira a data no formato dia, mês e ano com quatro dígitos.
</p>
```

### 3.3.3 Sugestão de Erro (AA)
Quando há erro e a sugestão é conhecida, ela é fornecida.

```html
<p id="email-error" role="alert" class="text-xs text-danger">
  <!-- Não apenas "Email inválido" -->
  E-mail inválido. Verifique se há "@" e domínio correto.
  <!-- Ou, se possível, a sugestão específica: -->
  <!-- Você quis dizer <button class="underline">ricardo@gmail.com</button>? -->
</p>
```

### 3.3.4 Prevenção de Erros — Contexto clínico (AA)
Submissões com consequências legais ou financeiras devem ser reversíveis, verificáveis ou confirmaveis.

```html
<!-- Antes de confirmar agendamento: tela de revisão OBRIGATÓRIA -->
<!-- (Já implementado no wizard de agendamento) -->

<!-- Antes de cancelar consulta com multa: confirmação explícita -->
<div role="dialog" aria-labelledby="cancel-titulo" aria-modal="true">
  <h2 id="cancel-titulo">Confirmar cancelamento?</h2>
  <p class="text-sm text-content-secondary">
    <strong>Atenção:</strong> Cancelamentos com menos de 24h de antecedência
    estão sujeitos a cobrança de 50% do valor da consulta.
  </p>
  <div class="flex gap-3 mt-4">
    <button (click)="cancelAppointment()"
            class="bg-danger text-white ...">
      Sim, cancelar mesmo assim
    </button>
    <button (click)="closeModal()"
            class="border border-surface-border ...">
      Manter consulta
    </button>
  </div>
</div>
```

### 3.3.7 Entrada Redundante — NOVO WCAG 2.2 (AA)
Informações já fornecidas na sessão não devem ser solicitadas novamente, exceto por necessidade específica.

```typescript
// No wizard de agendamento: pre-popular campos com dados do perfil
@Component({...})
export class AgendamentoComponent implements OnInit {
  ngOnInit() {
    // Pré-popular com dados já conhecidos do paciente
    const perfil = this.authService.currentUser();
    this.form.patchValue({
      nome:     perfil.nome,       // já informado no cadastro
      telefone: perfil.telefone,   // já informado no cadastro
      convenio: perfil.convenio,   // já informado no cadastro
      // Não pedir novamente o que já sabemos
    });
  }
}
```

### 3.3.8 Autenticação Acessível — NOVO WCAG 2.2 (AA)
Autenticação não exige tarefa cognitiva (resolver puzzle, memorizar, transcrever) sem alternativa.

```html
<!-- ✅ Login com reconhecimento (copiar/colar permitido) -->
<input type="password"
       autocomplete="current-password"
       class="..."
       [attr.aria-describedby]="'senha-requisitos'">

<!-- ✅ Oferecer alternativa ao código 2FA transcrito -->
<p class="text-sm text-content-secondary mt-2">
  Prefere usar o app autenticador?
  <a href="/auth/app" class="text-brand hover:underline">Use o Google Authenticator</a>
</p>

<!-- ❌ CAPTCHA sem alternativa acessível -->
<!-- ✅ hCaptcha com alternativa de áudio ou email -->
```