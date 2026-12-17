# ADR-0005 · Hébergement : prototype simple, production au Sénégal

- Statut : acceptée
- Date : 2026-12-17

## Contexte
La loi de 2026 sur la sécurité numérique imposerait l'hébergement des données publiques sur le territoire national (à confirmer par un juriste). Le serveur de la DGCV est demandé mais pas encore disponible. Le prototype doit être testable de bout en bout avec de vrais scans.

## Décision
- **Prototype et pilote** : petit serveur virtuel (Europe), Docker Compose + Caddy (HTTPS automatique), sous-domaine de test. Données : volontaires informés, puis service pilote.
- **Production** : même image et même Compose, sur le serveur de la DGCV ou chez un hébergeur au Sénégal.
- Aucune fonctionnalité propre à une plateforme d'hébergement.

## Options écartées
- Vercel : n'exécute pas Java ; dépendance à une plateforme.
- Plateformes « tout-en-un » (PaaS) : plus simples au départ, mais un environnement différent de la production.

## Conséquences
- Le prototype est déjà une répétition de la production.
- Il faut un minimum d'administration système (scripts fournis).
- Les agents réactivent leur téléphone au passage au domaine de production.
