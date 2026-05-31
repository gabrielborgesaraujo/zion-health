#!/usr/bin/env bash
# PostToolUse(Write|Edit) — formata e linta arquivos de frontend após edição.
# Corrige com prettier --write + eslint --fix; se sobrar erro não-corrigível,
# devolve a saída para o Claude (decision:"block") resolver antes de seguir.
# Usa python3 (sem dependência de jq). Degrada com segurança.
set -uo pipefail

command -v python3 >/dev/null 2>&1 || exit 0

input="$(cat)"
file="$(printf '%s' "$input" | python3 -c '
import sys, json
try:
    d = json.load(sys.stdin)
except Exception:
    d = {}
ti = d.get("tool_input") or {}
tr = d.get("tool_response") or {}
print(ti.get("file_path") or tr.get("filePath") or "")')"
[ -n "$file" ] || exit 0

case "$file" in
  *.ts|*.tsx|*.js|*.mjs|*.cjs|*.html|*.scss|*.css) ;;
  *) exit 0 ;;
esac
[ -f "$file" ] || exit 0

# Encontra o package.json mais próximo subindo na árvore.
dir="$(cd "$(dirname "$file")" && pwd)"
while [ "$dir" != "/" ] && [ ! -f "$dir/package.json" ]; do dir="$(dirname "$dir")"; done
[ -f "$dir/package.json" ] || exit 0

command -v npx >/dev/null 2>&1 || exit 0
RUN="npx --no-install"

emit_block() {
  python3 -c '
import json, sys
m = sys.argv[1]
print(json.dumps({"decision": "block", "reason": m,
  "hookSpecificOutput": {"hookEventName": "PostToolUse", "additionalContext": m}}))' "$1"
  exit 0
}

# Prettier (se disponível no projeto): formata no lugar.
if ( cd "$dir" && $RUN prettier --version >/dev/null 2>&1 ); then
  ( cd "$dir" && $RUN prettier --write "$file" >/dev/null 2>&1 ) || true
fi

# ESLint para arquivos de script/template (não roda em .scss/.css puros).
case "$file" in
  *.ts|*.tsx|*.js|*.mjs|*.cjs|*.html)
    if ( cd "$dir" && $RUN eslint --version >/dev/null 2>&1 ); then
      ( cd "$dir" && $RUN eslint --fix "$file" >/dev/null 2>&1 ) || true
      if ! out="$( cd "$dir" && $RUN eslint "$file" 2>&1 )"; then
        emit_block "ESLint encontrou problemas não corrigíveis em ${file}:
${out}

Corrija-os antes de prosseguir."
      fi
    fi
    ;;
esac
exit 0
