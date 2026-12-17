---
name: migration
description: Crée une migration de base de données Flyway sûre (nouveau fichier, additive, droits SQL, tests). À utiliser pour toute modification du schéma PostgreSQL.
argument-hint: "[description courte de la modification]"
---

Crée une migration Flyway pour : **$ARGUMENTS**.

Règles :
1. Ne modifie **jamais** un fichier `V*.sql` existant (un hook le bloque). Crée `backend/src/main/resources/db/migration/V<NNN>__<description_en_snake_case>.sql` avec le numéro suivant.
2. Migration **additive** : ajout de tables, colonnes (nullable ou avec valeur par défaut), index. Pour supprimer ou renommer : d'abord une version qui n'utilise plus l'ancien élément, puis une migration ultérieure.
3. Pour toute nouvelle table de preuve (pointages, décisions, journal) : `REVOKE DELETE` (et `UPDATE` si append-only) pour le rôle applicatif, et déclencheur de protection si nécessaire (voir ADR-0004).
4. Types : `uuid` pour les clés, `timestamptz` pour les heures, `text` plutôt que `varchar(n)` sauf contrainte métier, contraintes `NOT NULL` et `CHECK` pour les énumérations.
5. Si la migration ajoute une donnée personnelle : mets à jour `docs/05-DONNEES-PERSONNELLES.md` dans la même demande de fusion.
6. Ajoute ou adapte un test Testcontainers (`@Tag("integration")`) qui applique toutes les migrations sur une base vide et vérifie la nouvelle structure et les droits.
7. Mets à jour le tableau du modèle de données dans `docs/03-ARCHITECTURE.md` §4.
