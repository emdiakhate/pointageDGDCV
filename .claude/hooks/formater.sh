#!/usr/bin/env bash
# Après une écriture : formate les fichiers des écrans (rapide). Le Java est formaté par Spotless dans verifier.sh.
FICHIER=$(jq -r '.tool_input.file_path // ""')
case "$FICHIER" in
  */frontend/*.ts|*/frontend/*.tsx|*/frontend/*.css|*/frontend/*.json|*/e2e/*.ts)
    if [ -x "$CLAUDE_PROJECT_DIR/frontend/node_modules/.bin/prettier" ]; then
      "$CLAUDE_PROJECT_DIR/frontend/node_modules/.bin/prettier" --write --log-level silent "$FICHIER" || true
    fi ;;
esac
exit 0
