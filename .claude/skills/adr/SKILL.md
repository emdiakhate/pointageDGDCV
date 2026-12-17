---
name: adr
description: Rédige un enregistrement de décision d'architecture (ADR) dans docs/adr/ avant d'appliquer un choix technique non couvert par la documentation, ou l'ajout d'une dépendance.
argument-hint: "[titre de la décision]"
---

Rédige un ADR pour : **$ARGUMENTS**.

1. Copie `docs/adr/0000-modele.md` vers `docs/adr/<numéro suivant sur 4 chiffres>-<titre-en-kebab-case>.md`.
2. Remplis : contexte (contraintes du projet : sensibilité, hébergement au Sénégal, maintenance par une petite équipe, Android 7 pour la borne), décision, au moins deux options écartées avec la raison, conséquences.
3. Statut « proposée ». Présente l'ADR à Malick et attends son accord avant d'appliquer la décision ; passe alors le statut à « acceptée ».
4. Si l'ADR remplace une décision précédente, mets à jour le statut de l'ancien ADR.
