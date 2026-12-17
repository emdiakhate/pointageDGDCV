# ADR-0006 · Une seule source d'heure : l'horloge du serveur

- Statut : acceptée
- Date : 2026-12-17

## Contexte
L'heure d'un pointage est la donnée la plus contestable. Les téléphones et la borne peuvent être mal réglés ou trafiqués. Les tests doivent pouvoir simuler n'importe quelle heure.

## Décision
- L'heure d'un pointage est **toujours** celle du serveur au moment de la vérification.
- Un bean `java.time.Clock` (zone `Africa/Dakar`) est injecté partout ; une règle ArchUnit interdit toute lecture de l'heure qui ne passe pas par lui.
- En profil `e2e` uniquement, un point d'entrée permet de fixer l'heure.

## Conséquences
- Pas de pointage hors connexion côté téléphone.
- Tests déterministes.
- Le serveur doit être synchronisé par NTP (vérifié dans la supervision).
