# 05 · Données personnelles

Base du dossier à déposer auprès de la Commission de protection des données personnelles (CDP), au titre de la loi n° 2008-12 du 25 janvier 2008. **À relire par un juriste avant dépôt.** Ce document guide aussi les choix du code : toute nouvelle donnée collectée doit y être ajoutée d'abord.

## 1. Fiche du traitement

| Rubrique | Contenu |
|---|---|
| Nom | Badge Pro · gestion des présences du personnel de la DGCV |
| Responsable du traitement | Direction Générale du Cadre de Vie, représentée par le Directeur général |
| Finalités | Enregistrer les arrivées et départs ; justifier les sorties professionnelles ; établir l'état mensuel des présences utilisé pour la paie et la gestion du personnel |
| Base légale | Gestion du personnel par l'employeur public (à confirmer par le juriste) ; note de service du DG |
| Personnes concernées | Agents de la DGCV (100 à 150), comptes d'administration |
| Destinataires | Service RH (toutes données), DG (présences, sans positions), Comptabilité (état mensuel transmis), service informatique (support) |
| Transferts hors du Sénégal | Aucun en production. Phase de prototype : serveur hors du Sénégal, avec des volontaires informés uniquement |
| Sous-traitant | Hébergeur (à préciser) |

## 2. Données collectées (minimisation)

| Donnée | Pourquoi | Conservation |
|---|---|---|
| Matricule, nom, prénom, service, site | Identifier l'agent | Durée d'emploi + 5 ans |
| Clé publique de la passkey, identifiant technique | Vérifier l'identité au pointage | Jusqu'à révocation |
| Hash du PIN et du jeton d'appareil (mode secours) | Idem | Jusqu'à révocation |
| Heure et type de chaque pointage, statut, contrôles | Finalité principale | 5 ans |
| Adresse IP au moment du pointage | Prouver la présence au bureau | 5 ans (avec le pointage) |
| Position GPS et précision (seulement hors réseau du bureau, ou en mission) | Prouver la présence ou la mission | **12 mois**, puis effacement des coordonnées |
| Lieu et objet d'une sortie | Justifier l'absence du bureau | 5 ans |
| Décisions du RH (auteur, motif) | Traçabilité | 5 ans |
| Journal d'audit | Sécurité, preuve | 5 ans |

**Données que l'on ne collecte pas** : aucune empreinte digitale, aucune image du visage, aucune donnée biométrique. La passkey est créée et vérifiée par le téléphone ; le serveur ne reçoit qu'une **clé publique** et une signature. Aucune position n'est collectée en dehors du geste de pointage (pas de suivi continu).

## 3. Droits des agents

- **Information** : note d'information remise à chaque agent avant l'activation (modèle à rédiger, phase 5), et rappel dans l'écran d'activation.
- **Accès** : chaque agent voit dans l'application tous ses pointages, statuts et décisions le concernant.
- **Rectification** : demande auprès du RH, traitée par une décision tracée (jamais par suppression).
- **Opposition** : non applicable au pointage obligatoire décidé par note de service (à confirmer par le juriste) ; un agent sans téléphone compatible utilise le PIN ou le pointage assisté.
- **Procédure écrite** de traitement des demandes : à rédiger (phase 5), avec un délai de réponse.

## 4. Sécurité (renvoi)

Voir `04-SECURITE.md` : chiffrement des échanges (HTTPS), accès par rôle, double authentification des administrateurs, journal infalsifiable, droits restreints en base, sauvegardes chiffrées, hébergement au Sénégal en production.

## 5. Prototype et pilote

- Avant le dépôt à la CDP : uniquement des **volontaires** informés par écrit, puis le service pilote.
- Données de test fictives partout ailleurs (seed).
- À la fin du pilote : export des données utiles vers la production, puis effacement du serveur de prototype.

## 6. Dossier CDP : pièces à produire

1. Formulaire de déclaration ou de demande d'autorisation (à confirmer selon la qualification retenue par la CDP).
2. Cette fiche, complétée.
3. Note de service du DG.
4. Note d'information des agents.
5. Description des mesures de sécurité (extrait de 04-SECURITE).
6. Procédure de gestion des droits des personnes.
