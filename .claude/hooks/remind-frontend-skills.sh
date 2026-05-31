#!/usr/bin/env bash
# PostToolUse(Write|Edit) — ao tocar em arquivos de frontend, lembra o Claude de
# usar as skills do projeto (Angular, design system, acessibilidade).
# Usa python3 (sem dependência de jq).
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
  *.ts|*.tsx|*.html|*.scss|*.css) ;;
  *) exit 0 ;;
esac

printf '%s' '{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"Arquivo de frontend editado. Aplique as skills do projeto conforme o caso: angular-component/signals/forms/http/routing/di/directives/ssr/testing/tooling, zion-design-system (tokens, Nunito, Material Symbols, PrimeNG, dark mode) e wcag-healthcare (acessibilidade AA)."}}'
