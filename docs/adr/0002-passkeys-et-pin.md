# ADR-0002 · Identification des agents par passkey, code PIN en secours

- Statut : acceptée
- Date : 2026-12-04

## Contexte
Il faut prouver que c'est bien l'agent qui pointe, sans stocker de donnée biométrique (sensibilité CDP), avec une borne qui ne peut pas identifier 150 empreintes. Tous les agents ont un smartphone, mais certains sont anciens.

## Décision
- Chaque agent enregistre une **passkey** sur son téléphone (WebAuthn, vérification de l'utilisateur obligatoire : empreinte, visage ou code du téléphone). Le serveur ne garde que la clé publique.
- Les téléphones incompatibles utilisent un **code PIN** à 4 chiffres lié à un jeton d'appareil.
- Un agent sans téléphone utilisable un jour donné est **pointé par le RH** (pointage assisté, tracé).

## Options écartées
- Lecteur d'empreinte sur la borne : matériel et SDK incertains sur Android 7, stockage de gabarits biométriques.
- Pointeuse biométrique autonome : données biométriques stockées, dossier CDP plus lourd.

## Conséquences
- Aucune donnée biométrique traitée par la DGCV.
- Les passkeys sont liées au domaine : réactivation de tous les agents lors du passage au domaine de production.
- Le mode PIN est moins sûr : ses pointages sont marqués et peuvent être suivis.
