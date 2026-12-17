---
name: revue
description: Revue complète avant une demande de fusion - vérification, relectures indépendantes par les sous-agents (sécurité, données, métier), et rédaction du résumé de la demande de fusion.
disable-model-invocation: true
---

Fais la revue de la branche courante avant sa demande de fusion.

1. Lance `./scripts/verifier.sh` (ajoute `--e2e` si des parcours sont touchés). Si ça échoue, corrige d'abord.
2. Regarde le diff (`git diff main...HEAD --stat` puis le détail) et choisis les relecteurs :
   - `relecteur-securite` si la tâche est marquée 🔒 ou touche enrolement, pointage, administration, audit, apiexterne, la configuration de sécurité ou les migrations ;
   - `gardien-donnees` si une donnée personnelle, un export, un log, l'API ou un droit d'accès change ;
   - `controleur-metier` si la tâche est marquée 🧾 ou touche un package `regles`.
   Lance-les en parallèle.
   Les relecteurs ne sont lancés **qu'une fois par tâche**, ici, en fin de tâche.
3. Corrige tous les points **Bloquant** et **Important**, sans relancer les relecteurs : liste dans la demande de fusion chaque point et sa correction. Pour un point que tu ne corriges pas, explique pourquoi. Un point qui demande une décision non prévue par la doc : prends la solution la plus simple et note-la.
4. Rédige la description de la demande de fusion en suivant `.github/pull_request_template.md` : en français simple, avec les exigences couvertes, les tests ajoutés, les verdicts des relecteurs, et « comment vérifier en 2 minutes ».
