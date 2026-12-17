#!/usr/bin/env bash
# Vérification du projet.
#   ./scripts/verifier.sh           complète : format, compilation, tous les tests, couverture, lint, types
#   ./scripts/verifier.sh --rapide  rapide : format, compilation, tests unitaires (sans Docker), types et lint des écrans
#   ./scripts/verifier.sh --e2e     complète + tests de bout en bout Playwright
set -uo pipefail
MODE="${1:-complet}"
RACINE="$(cd "$(dirname "$0")/.." && pwd)"
ECHEC=0
etape() { echo; echo "=== $1 ==="; }

etape "Garde-fous : crochet de protection + migrations existantes"
bash "$RACINE/.claude/hooks/tests/proteger-fichiers.test.sh" || ECHEC=1
bash "$RACINE/scripts/verifier-migrations.sh" || ECHEC=1

if [ -x "$RACINE/backend/mvnw" ]; then
  cd "$RACINE/backend"
  if [ "$MODE" = "--rapide" ]; then
    etape "Serveur : format + compilation + tests unitaires"
    ./mvnw -q spotless:apply && ./mvnw -q test -Dsurefire.excludedGroups=integration || ECHEC=1
  else
    etape "Serveur : format + tests + couverture (mvn verify)"
    ./mvnw -q spotless:check verify || ECHEC=1
  fi
else
  echo "(pas encore de backend/)"
fi

if [ -f "$RACINE/frontend/package.json" ]; then
  cd "$RACINE/frontend"
  [ -d node_modules ] || npm ci --silent
  if [ "$MODE" = "--rapide" ]; then
    etape "Écrans : types + lint"
    npm run --silent typecheck && npm run --silent lint || ECHEC=1
  else
    etape "Écrans : types + lint + tests + build"
    npm run --silent check && npm run --silent build || ECHEC=1
  fi
else
  echo "(pas encore de frontend/)"
fi

if [ "$MODE" = "--e2e" ] && [ -f "$RACINE/e2e/package.json" ]; then
  etape "Bout en bout (Playwright)"
  cd "$RACINE/e2e" && { [ -d node_modules ] || npm ci --silent; } && npx playwright test || ECHEC=1
fi

echo
if [ $ECHEC -ne 0 ]; then echo "ÉCHEC de la vérification ($MODE)"; exit 1; fi
echo "Vérification réussie ($MODE)"
