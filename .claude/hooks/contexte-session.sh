#!/usr/bin/env bash
# Au début de chaque session : rappelle la branche, la prochaine tâche du plan et les questions ouvertes.
cd "$CLAUDE_PROJECT_DIR" || exit 0
echo "Branche actuelle : $(git branch --show-current 2>/dev/null || echo inconnue)"
PROCHAINE=$(grep -m1 -E '^- \[ \] \*\*' docs/08-PLAN.md 2>/dev/null | sed -E 's/^- \[ \] //')
[ -n "$PROCHAINE" ] && echo "Prochaine tâche du plan : $PROCHAINE"
OUVERTES=$(grep -cE '\| Ouverte \|' docs/09-QUESTIONS-OUVERTES.md 2>/dev/null)
echo "Questions ouvertes : ${OUVERTES:-0} (docs/09-QUESTIONS-OUVERTES.md)"
echo "Rappel : une tâche à la fois (/tache <id>), tests d'abord pour les règles, /revue avant toute demande de fusion."
exit 0
