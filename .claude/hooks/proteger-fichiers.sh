#!/usr/bin/env bash
# Avant toute écriture : bloque les fichiers de secrets et les migrations Flyway existantes.
# Sortie 2 = action refusée ; le message sur stderr est renvoyé à Claude.
INPUT=$(cat)
FICHIER=$(printf '%s' "$INPUT" | jq -er '.tool_input.file_path // ""') || { echo "Bloqué : entrée du hook illisible." >&2; exit 2; }
# Sous Windows, les chemins arrivent avec des barres obliques inverses : on les normalise
# pour que les motifs ci-dessous s'appliquent aussi (sinon C:\…\.env passerait).
FICHIER=${FICHIER//\\//}

case "$FICHIER" in
  */.env|*/.env.*)
    case "$FICHIER" in */.env.example) exit 0 ;; esac
    echo "Bloqué : les fichiers .env contiennent des secrets. Modifie .env.example et demande à Malick de renseigner la valeur." >&2
    exit 2 ;;
  */deploy/secrets/*)
    echo "Bloqué : dossier de secrets." >&2
    exit 2 ;;
  */db/migration/V*.sql)
    if [ -f "$FICHIER" ]; then
      echo "Bloqué : une migration Flyway existante ne se modifie jamais. Crée une nouvelle migration (skill /migration)." >&2
      exit 2
    fi ;;
esac
exit 0
