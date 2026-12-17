#!/usr/bin/env bash
# Quand Claude veut s'arrêter : si du code a changé, lance la vérification rapide.
# En cas d'échec, Claude doit corriger avant de s'arrêter.
INPUT=$(cat)
if [ "$(printf '%s' "$INPUT" | jq -r '.stop_hook_active // false')" = "true" ]; then exit 0; fi
cd "$CLAUDE_PROJECT_DIR" || exit 0
CHANGEMENTS=$(git status --porcelain -- backend frontend e2e 2>/dev/null | grep -v '^??.*node_modules' || true)
[ -z "$CHANGEMENTS" ] && exit 0
[ -x ./scripts/verifier.sh ] || exit 0
SORTIE=$(./scripts/verifier.sh --rapide 2>&1)
if [ $? -ne 0 ]; then
  RESUME=$(printf '%s' "$SORTIE" | tail -n 40)
  jq -n --arg r "La vérification rapide échoue. Corrige avant de t'arrêter (ou explique pourquoi c'est attendu). Fin de la sortie :
$RESUME" '{decision: "block", reason: $r}'
  exit 0
fi
exit 0
