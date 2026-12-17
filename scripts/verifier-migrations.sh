#!/usr/bin/env bash
# Refuse toute modification, suppression ou renommage d'une migration Flyway déjà présente
# sur la branche de référence (origin/main par défaut). Seuls les ajouts sont permis.
# Couvre aussi ce que le crochet de Claude ne voit pas (commande shell, éditeur, autre personne).
#   ./scripts/verifier-migrations.sh [référence]
set -uo pipefail
RACINE="$(cd "$(dirname "$0")/.." && pwd)"
cd "$RACINE"
REF="${1:-origin/main}"

if ! git rev-parse --verify -q "$REF^{commit}" >/dev/null; then
  if [ -n "${CI:-}" ]; then
    echo "ÉCHEC : référence $REF introuvable ; impossible de contrôler les migrations (checkout avec fetch-depth: 0 ?)."
    exit 1
  fi
  echo "(référence $REF absente : contrôle des migrations sauté)"
  exit 0
fi

BASE=$(git merge-base "$REF" HEAD)
# Comparaison avec le dossier de travail (commits + modifications non commitées).
# --no-renames : un renommage apparaît comme suppression + ajout, donc il est refusé.
FAUTES=$(git -c core.quotepath=false diff --no-renames --name-status "$BASE" -- ':(glob,icase)**/db/migration/**' \
  | awk '$1 != "A"')

if [ -n "$FAUTES" ]; then
  echo "ÉCHEC : migrations Flyway existantes modifiées, supprimées ou renommées depuis $REF :"
  printf '%s\n' "$FAUTES" | sed 's/^/  /'
  echo "Une migration existante ne se modifie jamais : crée une nouvelle migration (skill /migration)."
  exit 1
fi
echo "Migrations : aucune migration existante modifiée"
