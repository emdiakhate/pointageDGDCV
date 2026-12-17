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
| Destinataires | Service RH (toutes données) ; service informatique, profil ADMIN (toutes données, y compris positions, adresses IP et navigateur, pour le support et la sécurité) ; DG (présences, sans positions, adresses IP ni navigateur) ; Comptabilité (état mensuel transmis, sans positions, adresses IP ni navigateur) ; applications autorisées par clé d'API, dont la liste et la finalité sont tenues par l'ADMIN (matricule, nom, prénom, service, site, heure, type et statut des pointages, états mensuels transmis ; jamais de position, d'adresse IP, de navigateur ni de texte libre) |
| Transferts hors du Sénégal | Aucun en production. Phase de prototype : serveur hors du Sénégal, avec des volontaires informés uniquement |
| Sous-traitant | Hébergeur (à préciser) |

## 2. Données collectées (minimisation)

**Agents**

| Donnée | Pourquoi | Conservation |
|---|---|---|
| Matricule, nom, prénom, service, site | Identifier l'agent | Pendant l'emploi ; compte **désactivé** au départ, puis **anonymisé automatiquement 5 ans après** le départ |
| Clé publique de la passkey, identifiant technique | Vérifier l'identité au pointage | Jusqu'à révocation ; la ligne révoquée est conservée pour la preuve des pointages passés, puis effacée à l'anonymisation de l'agent |
| Hash du PIN et du jeton d'appareil (mode secours), compteur d'échecs | Idem ; bloquer les essais répétés | Idem |
| Heure et type de chaque pointage, statut, contrôles, motif d'un départ anticipé, réponse à « arrivée ou départ ? » | Finalité principale | 5 ans |
| Adresse IP au moment du pointage | Prouver la présence au bureau | **12 mois**, puis effacement de l'adresse (on garde seulement « IP du site : oui/non ») |
| Position GPS, précision et distance au site (seulement si l'IP n'est dans aucune plage du site, ou pour un pointage extérieur) | Prouver la présence ou la mission | **12 mois**, puis effacement des coordonnées, de la précision et de la distance (on garde seulement « présence prouvée : oui/non ») |
| Navigateur du téléphone (`user_agent`) | Support technique, analyse d'un pointage contesté | 12 mois *(provisoire, Q9)*, puis effacement |
| Adresse IP des actions de l'agent dans le journal d'audit (activation, pointage) | Sécurité, preuve | **12 mois**, puis effacement de l'adresse |
| Code d'activation (haché), dates d'expiration et d'utilisation, compteur d'échecs | Activer le téléphone ; bloquer les essais répétés | Effacé 30 jours après son utilisation, son remplacement ou son expiration *(provisoire, Q24)* |
| Identifiant d'appareil (cookie technique aléatoire, stocké haché côté serveur) | Vérifier qu'un téléphone ne porte qu'un seul agent (EF-ACT-07, Q27 décidée le 2026-12-17) | Jusqu'à révocation de l'appareil ; effacé à l'anonymisation |
| Session de consultation (cookie technique lié à l'agent) | Consulter ses propres données | 30 jours au plus ; fermée à la révocation de l'appareil, à la réinitialisation d'accès ou à la désactivation |
| Lieu et objet d'une sortie | Justifier l'absence du bureau | 5 ans |
| Absences justifiées (journée ou demi-journée, type, commentaire, annulation et son motif) | Décompte mensuel | 5 ans |
| Motifs saisis (départ anticipé, refus, annulation, saisie manuelle, commentaire d'absence) | Justifier | 5 ans. **Aucune information médicale** (donnée sensible, loi 2008-12) : l'écran le rappelle sous chaque champ libre |
| Décisions du RH (auteur, motif), réouvertures de mois | Traçabilité | 5 ans |
| États mensuels et leurs exports transmis (toutes versions) | Paie, preuve | 5 ans |

**Comptes d'administration (RH, DG, Compta, Admin)**

| Donnée | Pourquoi | Conservation |
|---|---|---|
| E-mail, nom, rôle, service | Identifier l'administrateur, tracer ses décisions | Pendant les fonctions ; compte désactivé ensuite, anonymisé 5 ans après *(provisoire, Q10)* |
| Hash du mot de passe, compteur d'échecs, blocage | Authentification, protection contre les essais répétés | Jusqu'à désactivation |
| Clé publique de la passkey, hash des codes de récupération | Double authentification | Jusqu'à révocation ou désactivation |
| Adresse IP des connexions et des actions (journal d'audit) | Sécurité, preuve | **12 mois**, puis effacement de l'adresse *(mécanisme : Q17)* |

**Journal d'audit** : qui a fait quoi, quand (sans IP au-delà de 12 mois) : 5 ans. Le contenu d'une entrée ne contient que des identifiants et des valeurs métier : **jamais** d'adresse IP (table séparée), de position, de navigateur, de nom ni d'e-mail.

**Journaux techniques** (Caddy, application) : adresse IP, date, adresse appelée, code de réponse ; jamais de code, PIN, jeton, mot de passe, cookie, position ni navigateur. Suppression automatique après **30 jours** *(provisoire, Q23)*.

**Sauvegardes** : chiffrées, conservées 30 jours ; en production, toutes les copies (y compris la copie hors du serveur) restent **au Sénégal** *(provisoire, Q23)*. Une donnée effacée ou anonymisée en base disparaît des sauvegardes au plus tard 30 jours après.

**Exports** (CSV des présences, état mensuel Excel, toutes versions) : jamais de position, de précision, de distance, d'adresse IP ni de navigateur, quel que soit le rôle qui les télécharge.

**Durées maximales** : les durées de ce document sont des **maximums** déclarés à la CDP. Le paramétrage peut seulement les raccourcir ; les allonger exige de mettre à jour ce document et le dossier CDP.

**Départ d'un agent** : à la désactivation, sa passkey et son jeton d'appareil sont révoqués et sa session est fermée. La clé publique et les hachages sont effacés au plus tard à l'anonymisation.

**Borne du hall** : elle n'affiche **aucun nom**. Les derniers pointages apparaissent seulement sous la forme « M.D. · Pointage reçu — 08:12 » (initiales et heure). La tablette ne stocke aucune donnée personnelle.

**API externe** : elle ne transmet **jamais** d'adresse IP, de position GPS, de précision, de distance, de navigateur ni de texte libre (motifs, lieu, objet, commentaires).

**Données que l'on ne collecte pas** : aucune empreinte digitale, aucune image du visage, aucune donnée biométrique. La passkey est créée et vérifiée par le téléphone ; le serveur ne reçoit qu'une **clé publique** et une signature. Aucune position n'est collectée en dehors du geste de pointage (pas de suivi continu). Aucune donnée personnelle sensible dans les événements internes (`event_publication`) ni dans les journaux applicatifs.

**Anonymisation** : le nom, le prénom, le matricule (et l'e-mail pour un compte d'administration) sont remplacés par un identifiant neutre ; les pointages et décisions restants ne permettent plus d'identifier la personne. Les exports figés qui contiennent le nom (états mensuels transmis) sont purgés à leur propre échéance de 5 ans (Q18), donc parfois quelques semaines après l'anonymisation.

## 3. Droits des agents

- **Information** : note d'information remise à chaque agent avant l'activation (modèle à rédiger, phase 5), et rappel dans l'écran d'activation : ce qui est collecté (heure, IP, navigateur, GPS seulement hors réseau du site ou en mission) et combien de temps (EF-ACT-03).
- **Accès** : chaque agent voit dans l'application tous ses pointages, leurs statuts et contrôles (dont « présence prouvée par le réseau du site / par GPS »), les décisions du RH et ses absences. Sur simple demande au RH, il reçoit une copie de **toutes** ses données, y compris positions, adresses IP, navigateur et entrées du journal le concernant, dans le délai de la procédure écrite *(provisoire, Q22)*.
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
