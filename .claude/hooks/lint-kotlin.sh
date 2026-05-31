#!/usr/bin/env bash
# PostToolUse(Write|Edit) — formata e linta arquivos Kotlin após edição.
# Prefere o CLI `ktlint` (rápido, por arquivo). Se ausente, NÃO roda Gradle por
# padrão (build a cada edição é lento); defina ZION_KTLINT_GRADLE=1 para habilitar
# o fallback via ./gradlew. Erros não-corrigíveis voltam ao Claude (decision:block).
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
  *.kt|*.kts) ;;
  *) exit 0 ;;
esac
[ -f "$file" ] || exit 0

emit() {  # $1 = json string
  printf '%s' "$1"
  exit 0
}
emit_block() {
  python3 -c '
import json, sys
m = sys.argv[1]
print(json.dumps({"decision": "block", "reason": m,
  "hookSpecificOutput": {"hookEventName": "PostToolUse", "additionalContext": m}}))' "$1"
  exit 0
}

# Caminho preferido: CLI ktlint, lint por arquivo.
if command -v ktlint >/dev/null 2>&1; then
  ktlint --format "$file" >/dev/null 2>&1 || true
  if ! out="$(ktlint "$file" 2>&1)"; then
    emit_block "ktlint encontrou problemas não corrigíveis em ${file}:
${out}

Corrija-os antes de prosseguir."
  fi
  exit 0
fi

# Fallback opcional via Gradle (lento — módulo inteiro). Desligado por padrão.
if [ "${ZION_KTLINT_GRADLE:-0}" = "1" ]; then
  dir="$(cd "$(dirname "$file")" && pwd)"
  while [ "$dir" != "/" ] && [ ! -x "$dir/gradlew" ]; do dir="$(dirname "$dir")"; done
  if [ -x "$dir/gradlew" ]; then
    ( cd "$dir" && ./gradlew -q ktlintFormat >/dev/null 2>&1 ) || true
    if ! out="$( cd "$dir" && ./gradlew -q ktlintCheck 2>&1 )"; then
      emit_block "ktlintCheck (Gradle) falhou:
${out}

Corrija-os antes de prosseguir."
    fi
  fi
  exit 0
fi

# CLI ktlint ausente e Gradle desligado: avisa sem bloquear.
emit '{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"Aviso: CLI ktlint não encontrado; lint Kotlin por arquivo foi pulado. Instale o ktlint ou exporte ZION_KTLINT_GRADLE=1 para usar o Gradle."}}'
