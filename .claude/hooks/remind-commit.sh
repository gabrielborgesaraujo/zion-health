#!/usr/bin/env bash
# Stop — ao final do ciclo, lembra de fechar com um commit usando a skill
# git-commit-formatter (Conventional Commits). Não bloqueia.
set -uo pipefail

# Só lembra se houver mudanças não commitadas em um repositório git.
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  if [ -n "$(git status --porcelain 2>/dev/null)" ]; then
    printf '%s' '{"systemMessage":"Ciclo encerrado com alterações pendentes — finalize com um commit usando a skill git-commit-formatter (Conventional Commits)."}'
  fi
fi
exit 0
