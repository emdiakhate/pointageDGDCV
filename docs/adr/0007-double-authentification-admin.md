# ADR-0007 · Double authentification obligatoire pour l'administration

- Statut : acceptée
- Date : 2026-12-17

## Contexte
Les comptes RH, DG, Compta et Admin peuvent valider, corriger et exporter. Le vol d'un mot de passe ne doit pas suffire.

## Décision
Connexion par e-mail + mot de passe, puis **passkey obligatoire**, grâce au MFA natif de Spring Security 7 (`@EnableMultiFactorAuthentication`, facteurs mot de passe + WebAuthn). Codes de récupération à usage unique. Sessions de 8 h, 30 min d'inactivité.

## Options écartées
- Code par SMS : coût, fiabilité, détournement possible de la ligne.
- Application d'authentification (codes à 6 chiffres) : acceptable, mais la passkey est plus simple pour les utilisateurs et résiste à l'hameçonnage.

## Conséquences
- Chaque administrateur doit avoir un appareil compatible passkey (téléphone ou PC).
- Procédure de récupération à prévoir pour le service informatique.
