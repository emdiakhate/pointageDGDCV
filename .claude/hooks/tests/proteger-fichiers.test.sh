#!/usr/bin/env bash
# Tests du crochet proteger-fichiers.sh : chaque chemin doit être refusé (code 2) ou accepté (code 0).
# Lancé par scripts/verifier.sh.
set -uo pipefail
ICI="$(cd "$(dirname "$0")" && pwd)"
CROCHET="$ICI/../proteger-fichiers.sh"
ECHECS=0

# Dossier temporaire avec une migration « existante » et un dossier de migrations vide.
TMP=$(mktemp -d)
trap 'rm -r "$TMP"' EXIT
mkdir -p "$TMP/backend/src/main/resources/db/migration"
: > "$TMP/backend/src/main/resources/db/migration/V1__init.sql"
MIG="$TMP/backend/src/main/resources/db/migration"
MIG_WIN=$(cygpath -w "$MIG" 2>/dev/null || printf '%s' "$MIG")

verifier() { # attendu chemin [champ]
  local attendu=$1 chemin=$2 champ=${3:-file_path} obtenu
  jq -n --arg c "$chemin" --arg k "$champ" '{tool_input: {($k): $c}}' | bash "$CROCHET" 2>/dev/null
  obtenu=$?
  if [ "$obtenu" -ne "$attendu" ]; then
    echo "ÉCHEC : $chemin ($champ) -> code $obtenu, attendu $attendu"
    ECHECS=$((ECHECS + 1))
  fi
}

# --- Refusés : fichiers .env ---
verifier 2 "/c/dev/pointageDGDCV/.env"
verifier 2 'C:\dev\pointageDGDCV\.env'
verifier 2 ".env"
verifier 2 "./.env.local"
verifier 2 "/c/dev/pointageDGDCV/backend/.env.production"
verifier 2 "/c/dev/pointageDGDCV/.ENV"
verifier 2 'C:\dev\pointageDGDCV\.Env.Local'
verifier 2 '/c/dev/pointageDGDCV/.env::$DATA'
verifier 2 '/c/dev/pointageDGDCV/.env:flux'
verifier 2 "/c/dev/pointageDGDCV/.env."
verifier 2 "/c/dev/pointageDGDCV/.env "
verifier 2 "/c/dev/pointageDGDCV/.env . "
verifier 2 "/c/dev/pointageDGDCV/backend/../.env"
verifier 2 "/c/dev/pointageDGDCV/./.env"
verifier 2 "/c/dev/pointageDGDCV/.env" notebook_path
# --- Refusés : secrets ---
verifier 2 "/c/dev/pointageDGDCV/deploy/secrets/db.txt"
verifier 2 'C:\dev\pointageDGDCV\Deploy\SECRETS\db.txt'
verifier 2 "/c/dev/pointageDGDCV/deploy/secrets. /db.txt"
verifier 2 "/c/dev/pointageDGDCV/deploy/autre/../secrets/db.txt"
verifier 2 '/c/dev/pointageDGDCV/deploy/secrets::$INDEX_ALLOCATION/db.txt'
verifier 2 "/c/dev/pointageDGDCV/deploy/secrets"
# --- Refusés : noms courts ---
verifier 2 "/c/dev/pointageDGDCV/ENV~1"
verifier 2 "/c/dev/pointageDGDCV/DEPLOY~1/x.txt"
# --- Refusés : migration existante, sous toutes ses formes ---
verifier 2 "$MIG/V1__init.sql"
verifier 2 "$MIG_WIN\\V1__init.sql"
verifier 2 "$MIG/v1__INIT.SQL"
verifier 2 "$MIG/V1__init.sql."
verifier 2 "$MIG/V1__init.sql::\$DATA"
verifier 2 "$MIG/../migration/V1__init.sql"

# --- Acceptés ---
verifier 0 "/c/dev/pointageDGDCV/.env.example"
verifier 0 'C:\dev\pointageDGDCV\.ENV.EXAMPLE'
verifier 0 "/c/dev/pointageDGDCV/docs/02-SPECIFICATIONS.md"
verifier 0 'C:\dev\pointageDGDCV\backend\src\main\java\App.java'
verifier 0 "/c/dev/pointageDGDCV/environnement.md"
verifier 0 "/c/dev/pointageDGDCV/docs/.envoi.md"
verifier 0 "/c/dev/pointageDGDCV/deploy/secrets.md"
verifier 0 "/c/dev/pointageDGDCV/deploy/compose.yaml"
verifier 0 "$MIG/V2__nouvelle.sql"
verifier 0 "$MIG_WIN\\V2__nouvelle.sql"
verifier 0 ""

# --- Entrée illisible : refusée ---
printf 'pas du json' | bash "$CROCHET" 2>/dev/null
[ $? -eq 2 ] || { echo "ÉCHEC : entrée illisible acceptée"; ECHECS=$((ECHECS + 1)); }

if [ "$ECHECS" -ne 0 ]; then echo "$ECHECS cas en échec"; exit 1; fi
echo "Crochet proteger-fichiers : tous les cas passent"
