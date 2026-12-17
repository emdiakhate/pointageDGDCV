# ADR-0008 · Modèle multi-sites dès la V1

- Statut : acceptée
- Date : 2026-12-17

## Contexte
Les agents de terrain (programme Emploi des jeunes, environ 2000 personnes sur de nombreux sites) utiliseront l'application plus tard. Une seule institution par installation.

## Décision
Le modèle contient dès la V1 les **sites** (coordonnées, rayon) et les **points de pointage** (`BORNE_DYNAMIQUE`, `QR_FIXE`), et chaque agent est rattaché à un site. La V1 n'utilise que le siège et la borne du hall. Pas de notion d'institution dans la base.

## Conséquences
- L'ajout du terrain ne demandera pas de refonte du modèle.
- Les contrôles de présence se calculent toujours par rapport au site du point de pointage.
