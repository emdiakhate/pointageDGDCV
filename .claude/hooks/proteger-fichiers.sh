#!/usr/bin/env bash
# Avant toute écriture : bloque les fichiers de secrets et les migrations Flyway existantes.
# Sortie 2 = action refusée ; le message sur stderr est renvoyé à Claude.
#
# Windows accepte plusieurs écritures d'un même fichier. Avant de comparer, on ramène
# le chemin à sa forme canonique, sinon ces variantes passeraient :
#   - barres obliques inverses        C:\dev\x\.env
#   - majuscules                      .ENV, Deploy/Secrets
#   - flux de données alternatifs     .env::$DATA, .env:flux
#   - points et espaces en fin de nom ".env.", ".env ", "secrets. /x"
#   - segments « . » et « .. »        deploy/x/../secrets/y
#   - noms courts 8.3                 ENV~1 (refusés : on ne peut pas savoir à quoi ils renvoient)
set -uo pipefail

INPUT=$(cat)
FICHIER=$(printf '%s' "$INPUT" | jq -er '.tool_input.file_path // .tool_input.notebook_path // ""') \
  || { echo "Bloqué : entrée du hook illisible." >&2; exit 2; }
[ -z "$FICHIER" ] && exit 0

# 1. Barres obliques inverses -> barres obliques.
FICHIER=${FICHIER//\\//}

# 2. Découpage en segments, nettoyage de chaque segment, résolution de « . » et « .. ».
PREFIXE=""
case "$FICHIER" in /*) PREFIXE="/" ;; esac
IFS='/' read -r -a SEGMENTS <<< "$FICHIER"
NOM_COURT='~[0-9]+(\.|$)'
PROPRES=()
for i in "${!SEGMENTS[@]}"; do
  s=${SEGMENTS[$i]}
  case "$s" in
    ''|.) continue ;;
    ..) [ ${#PROPRES[@]} -gt 0 ] && unset 'PROPRES[${#PROPRES[@]}-1]'; continue ;;
  esac
  # Lettre de lecteur (« C: ») en tête : on la garde telle quelle.
  if [ ${#PROPRES[@]} -eq 0 ] && [ -z "$PREFIXE" ] && [[ "$s" =~ ^[A-Za-z]:$ ]]; then
    PROPRES+=("$s"); continue
  fi
  # Flux de données alternatif : tout ce qui suit le premier « : » est ignoré par Windows.
  s=${s%%:*}
  # Points et espaces en fin de nom : Windows les retire.
  while [[ "$s" == *[.\ ] ]]; do s=${s%?}; done
  [ -z "$s" ] && continue
  # Nom court 8.3 (ex. ENV~1) : impossible à vérifier, on refuse.
  if [[ "$s" =~ $NOM_COURT ]]; then
    echo "Bloqué : nom de fichier court Windows (${s}). Utilise le nom complet." >&2
    exit 2
  fi
  PROPRES+=("$s")
done
CANONIQUE="$PREFIXE$(IFS='/'; printf '%s' "${PROPRES[*]}")"
# Forme de comparaison : en minuscules, avec un « / » devant pour que */.env couvre aussi « .env » seul.
COMPARE="/${CANONIQUE,,}"
COMPARE=${COMPARE//\/\///}

case "$COMPARE" in
  */.env|*/.env.*)
    case "$COMPARE" in */.env.example) exit 0 ;; esac
    echo "Bloqué : les fichiers .env contiennent des secrets. Modifie .env.example et demande à Malick de renseigner la valeur." >&2
    exit 2 ;;
  */deploy/secrets|*/deploy/secrets/*)
    echo "Bloqué : dossier de secrets." >&2
    exit 2 ;;
  */db/migration/*)
    # Existence vérifiée sans tenir compte de la casse, pour que la règle soit la même
    # sous Windows (insensible) et sous Linux (sensible) : V1__init.sql bloque v1__INIT.SQL.
    DOSSIER=${CANONIQUE%/*}
    NOM=${CANONIQUE##*/}
    if [ -e "$CANONIQUE" ] || { [ -d "$DOSSIER" ] && ls -A -- "$DOSSIER" | grep -qixF -- "$NOM"; }; then
      echo "Bloqué : une migration Flyway existante ne se modifie jamais. Crée une nouvelle migration (skill /migration)." >&2
      exit 2
    fi ;;
esac
exit 0
