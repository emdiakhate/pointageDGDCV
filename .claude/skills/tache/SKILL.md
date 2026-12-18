---
name: tache
description: Réalise une tâche de docs/08-PLAN.md de bout en bout selon la méthode du projet (lecture des exigences, plan, tests d'abord, code, vérification, relectures, documentation, demande de fusion).
argument-hint: "[identifiant de tâche, ex. 1.3]"
disable-model-invocation: true
---

Réalise la tâche **$ARGUMENTS** de `docs/08-PLAN.md`.

## 1. Comprendre
- Lis la ligne de la tâche dans `docs/08-PLAN.md` et chaque exigence qu'elle cite (`EF-`, `RG-`, `SEC-`) dans `docs/02-SPECIFICATIONS.md` et `docs/04-SECURITE.md`.
- Lis les parties utiles de `docs/03-ARCHITECTURE.md`, les ADR concernés, et la maquette s'il y en a une.
- Vérifie que les tâches dont elle dépend sont cochées. Sinon, arrête-toi et dis-le.

## 2. Préparer
- Crée la branche `tache/$ARGUMENTS-<nom-court>` depuis `main` à jour.
- Présente un plan court en français : fichiers créés ou modifiés, tests prévus (avec les identifiants d'exigences), points d'attention, questions ouvertes concernées, valeurs les plus simples retenues pour les détails non prévus (sans ouvrir de nouvelle question). **Attends la validation de Malick** avant de coder, sauf s'il a écrit « sans validation » dans sa demande.

## 3. Réaliser
- Tâche 🧾 : écris d'abord les tests des critères d'acceptation, lance-les et montre qu'ils échouent, puis implémente jusqu'à ce qu'ils passent.
- Pour une bibliothèque (Spring Security, Spring Modulith, Flyway, Vite, Playwright…), consulte la documentation à jour avec Context7 avant d'écrire la configuration.
- Respecte les règles absolues de `CLAUDE.md`.
- Commits petits et clairs : `feat(pointage): …`, `test(regles): …`, `fix(borne): …`.

## 4. Vérifier
- `./scripts/verifier.sh` (et `--e2e` si la tâche touche un parcours). Montre le résultat.
- Écrans : compare avec la maquette (capture Playwright si utile).

## 5. Faire relire et finir
- Lance `/revue` (seul moment où les relecteurs sont lancés pour cette tâche).
- Coche la tâche dans `docs/08-PLAN.md` ; mets à jour les documents touchés.
- Prépare la demande de fusion avec `.github/pull_request_template.md` et demande l'autorisation de pousser et de l'ouvrir.
- Termine par un résumé pour Malick : ce qui a été fait, comment le vérifier lui-même en 2 minutes (commandes PowerShell, son terminal ; voir `docs/00-GUIDE-PILOTAGE.md` §A), ce qui reste ouvert.
