---
name: recette
description: Prépare la liste de recette manuelle d'une phase du plan, à dérouler par Malick sur la vraie borne et de vrais téléphones, puis consigne les résultats.
argument-hint: "[numéro de phase]"
disable-model-invocation: true
---

Prépare la recette de la phase **$ARGUMENTS** dans `docs/recette/phase-$ARGUMENTS.md`.

1. Liste les tâches cochées de la phase dans `docs/08-PLAN.md` et leurs exigences.
2. Pour chaque exigence visible par un utilisateur, écris un cas de recette numéroté :
   - préparation (compte, heure, appareil : borne Android 7.1.2, Android ancien, Android récent, iPhone) ;
   - étapes en langage simple, sans jargon ;
   - résultat attendu (texte exact affiché si possible) ;
   - case « OK / KO » et zone « remarque ».
3. Ajoute les cas d'erreur importants (code expiré, téléphone sans empreinte, hors réseau du bureau, pas de réseau sur la borne, droits refusés).
4. Ajoute en tête les prérequis (adresse de test, comptes de test, codes d'activation) **sans aucun mot de passe en clair**.
5. Quand Malick te transmet ses résultats, consigne-les dans le même fichier et crée une liste de corrections à faire, chacune rattachée à une exigence.
