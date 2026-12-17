# ADR-0003 · QR dynamique calculé sur la borne (principe TOTP)

- Statut : acceptée
- Date : 2026-12-04

## Contexte
Le pointage doit prouver la présence physique devant la borne. La borne est une tablette Android 7.1.2 peu puissante, et le réseau peut tomber.

## Décision
La borne calcule toutes les **20 secondes** un code à 8 chiffres à partir d'un secret partagé avec le serveur et de l'heure (RFC 4226/6238), et l'affiche dans un QR contenant l'adresse de pointage. Le serveur accepte la fenêtre courante et la précédente. La présence est confirmée en plus par l'IP (plages du site) ou le GPS.

## Options écartées
- QR fixe : trop facile à photographier et partager.
- Code fourni par le serveur à la borne : la borne ne fonctionnerait plus sans réseau.

## Conséquences
- La borne fonctionne hors connexion ; son horloge doit être recalée régulièrement.
- Le secret de la borne doit être protégé et révocable (vol de la tablette).
- Le même mécanisme, avec un QR fixe signé et le GPS obligatoire, servira aux sites de terrain.
