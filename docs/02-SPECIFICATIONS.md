# 02 · Spécifications fonctionnelles

Chaque exigence a un identifiant (`EF-…` pour une fonctionnalité, `RG-…` pour une règle de gestion). Le code, les tests et les demandes de fusion citent ces identifiants. Les critères d'acceptation sont écrits « Étant donné / Quand / Alors » et deviennent des tests.

Écrans de référence : `docs/maquettes/` (le numéro de maquette est indiqué entre crochets).

---

## 1. Profils

| Profil | Qui | Connexion |
|---|---|---|
| AGENT | Tout membre du personnel qui pointe | Passkey (empreinte) ou code PIN de secours |
| RH | Service des ressources humaines | E-mail + mot de passe **+ passkey obligatoire** |
| DG | Directeur général et son cabinet | Idem |
| COMPTA | Comptabilité | Idem |
| ADMIN | Service informatique (support, paramétrage technique) | Idem |
| CHEF | Chef de service (désactivé en V1) | Idem |

Une personne peut avoir un compte AGENT et un compte d'administration (ex. : le RH pointe aussi).

### Matrice des droits (EF-DRT-01)

| Action | AGENT | RH | DG | COMPTA | ADMIN | CHEF* |
|---|---|---|---|---|---|---|
| Pointer, voir son propre historique | ✔ | | | | | |
| Voir les présences (jour, historique) | | ✔ | ✔ lecture | | ✔ | ses agents |
| Voir les positions GPS | | ✔ | | | ✔ | |
| Valider / refuser un pointage | | ✔ | | | | ses agents* |
| Ajouter un pointage oublié, pointage assisté, annuler un pointage | | ✔ | | | | |
| Saisir une absence justifiée | | ✔ | | | | |
| Valider puis transmettre l'état mensuel | | ✔ | lecture | | | |
| Télécharger l'état mensuel | | ✔ | ✔ | ✔ si transmis | | |
| Gérer les agents (import, codes d'activation) | | ✔ | | | ✔ | |
| Réinitialiser l'accès d'un agent (téléphone perdu ou changé) | | | | | ✔ | |
| Paramètres métier (horaires, tolérances, jours fériés) | | ✔ | | | | |
| Paramètres techniques, bornes, comptes, clés d'API, journal d'audit | | | | | ✔ | |

\* Profil CHEF activé plus tard par le paramètre `valideur = CHEF`.

Critères d'acceptation :
- Étant donné un compte DG, quand il appelle l'action « valider un pointage », alors la réponse est un refus (403) et rien ne change.
- Étant donné un compte COMPTA, quand il ouvre « Présences du jour », alors l'accès est refusé.
- Étant donné un compte COMPTA, quand l'état d'un mois n'est pas « Transmis », alors il ne peut pas le télécharger.

---

## 2. Agent

### EF-ACT · Activation du téléphone [maquettes 10 à 13]

- **EF-ACT-01** Le RH ou l'ADMIN génère pour un agent un **code d'activation** de 6 chiffres, valable 7 jours, à usage unique. Il n'est affiché qu'une fois (imprimable). En générer un nouveau annule le précédent.
- **EF-ACT-02** L'agent ouvre `/activer`, saisit son matricule et le code. Après 5 échecs pour un matricule : blocage de 15 minutes.
- **EF-ACT-03** Écran d'explication : l'empreinte reste dans le téléphone, la Direction ne la reçoit jamais.
- **EF-ACT-04** L'agent enregistre une **passkey** (vérification de l'utilisateur obligatoire). Écran « Téléphone enregistré » avec nom, service, horaires.
- **EF-ACT-05** Si le téléphone ne permet pas de créer une passkey, l'agent choisit un **code PIN** à 4 chiffres (refus des suites évidentes : 0000, 1234…). Le téléphone reçoit un jeton d'appareil. Au pointage, le PIN remplace l'empreinte. Ces pointages portent `methode = PIN`.
- **EF-ACT-06** Un agent a **un seul appareil actif**. Une nouvelle activation révoque l'ancienne passkey ou l'ancien jeton.

Critères d'acceptation :
- Étant donné un code expiré ou déjà utilisé, quand l'agent le saisit, alors un message clair s'affiche et rien n'est créé.
- Étant donné 5 codes faux, quand l'agent en saisit un 6ᵉ (même juste), alors il est refusé jusqu'à la fin du blocage.
- Étant donné un téléphone sans support des passkeys, quand l'agent active, alors le parcours PIN lui est proposé.

### EF-PTG · Pointage à la borne [maquettes 21 à 23, 25]

- **EF-PTG-01** L'agent scanne le QR de la borne (appareil photo du téléphone, ou lecteur intégré de secours dans l'accueil). Le QR ouvre `/p?b=<borne>&t=<fenêtre>&c=<code>`.
- **EF-PTG-02** Le serveur vérifie **d'abord** le code (RG-CTL-01). Code invalide ou expiré : « Ce code a expiré. Scannez à nouveau la borne. » Rien n'est enregistré.
- **EF-PTG-03** Le serveur prépare une demande d'empreinte liée à ce code. L'agent pose son doigt (ou saisit son PIN).
- **EF-PTG-04** Si l'IP n'est pas celle du bureau, le téléphone envoie sa position GPS (avec l'accord de l'agent).
- **EF-PTG-05** Le serveur enregistre le pointage (type selon RG-TYP, statut selon RG-CTL) et affiche : type, **heure serveur**, statut (« À l'heure », « Retard de 12 min », « Départ anticipé »), contrôles réussis.
- **EF-PTG-06** Le pointage complet (scan → confirmation) prend moins de 10 secondes sur un réseau mobile ordinaire.

Critères d'acceptation :
- Étant donné un code de la fenêtre précédente (moins de 40 s), quand l'agent confirme, alors le pointage est accepté.
- Étant donné un code de plus de 40 s, alors il est refusé.
- Étant donné une empreinte annulée par l'agent, alors rien n'est enregistré.
- Étant donné l'IP du bureau, alors aucune position n'est demandée.

### EF-EXT · Pointage extérieur [maquettes 30, 31]

- **EF-EXT-01** Depuis l'accueil : « Je suis à l'extérieur ». Motif (Mission, Réunion, Visite, Formation), lieu et objet obligatoires.
- **EF-EXT-02** Position GPS **obligatoire** (précision affichée). Si l'agent la refuse : explication pour l'autoriser.
- **EF-EXT-03** Confirmation par empreinte ou PIN. Statut `A_VALIDER`. Écran « Pointage envoyé · en attente de validation ».
- **EF-EXT-04** Une absence de type « Mission » saisie à l'avance par le RH vaut validation automatique des pointages extérieurs de l'agent ces jours-là.

### EF-ACC · Accueil et historique [maquettes 20, 24]

- **EF-ACC-01** Statut du jour : « Pas encore pointé », « Présent depuis 07:58 », « Journée terminée · 9 h 08 ».
- **EF-ACC-02** Bouton principal « Pointer mon arrivée » / « Pointer mon départ » (caché quand la journée est terminée) ; bouton « Je suis à l'extérieur ».
- **EF-ACC-03** « Ma semaine » puis historique du mois : heures, statuts, décisions du RH (l'agent voit si un pointage a été refusé et pourquoi).
- **EF-ACC-04** Toute l'interface agent fonctionne sur un écran de 360 px de large, avec des cibles tactiles de 44 px minimum.

---

## 3. Règles de gestion

Toutes les valeurs sont des paramètres (RG-PAR) ; les valeurs indiquées sont celles par défaut.

### RG-HOR · Horaires
- Arrivée **08:00**. Tolérance jusqu'à **08:30** inclus. Départ **17:00**. Jours travaillés : lundi à vendredi. Jours fériés saisis chaque année par le RH (y compris les fêtes religieuses à date variable).
- La journée d'un pointage est la date en heure de Dakar (`Africa/Dakar`, UTC+0).

### RG-TYP · Arrivée ou départ
- **RG-TYP-01** Le premier pointage retenu (non refusé, non annulé) de la journée est une **arrivée**, le suivant un **départ**.
- **RG-TYP-02** Après le départ, un nouveau scan affiche « Votre journée est déjà terminée. Contactez le RH en cas d'erreur. » et n'enregistre rien.
- **RG-TYP-03** Anti-doublon : un scan moins de 2 minutes après le précédent pointage du même agent ne crée rien et réaffiche la confirmation précédente.

### RG-RET · Retard
- **RG-RET-01** Une arrivée est **en retard** si elle a lieu **après 08:30**.
- **RG-RET-02** **Minutes de retard = heure d'arrivée − 08:30.** Exemple : arrivée à 08:41 → retard de 11 min. Arrivée à 08:30:59 → à l'heure.
- **RG-RET-03** Entre 08:00 et 08:30, l'arrivée est « À l'heure » ; l'écart depuis 08:00 est affiché pour information dans l'admin.
- **RG-RET-04** Un pointage extérieur validé n'est jamais compté en retard.

### RG-DEP · Départ
- **RG-DEP-01** Départ à 17:00 ou après : normal.
- **RG-DEP-02** Départ entre **16:45 et 17:00** : enregistré et **signalé** « départ anticipé ».
- **RG-DEP-03** Départ **avant 16:45** : l'agent doit confirmer et choisir un motif ; le départ est enregistré, signalé « départ anticipé », statut `A_VERIFIER`.
- *Interprétation retenue de la consigne « les départs avant 17 h sont signalés à partir de 16 h 45 » : à confirmer (voir 09-QUESTIONS-OUVERTES).*

### RG-CTL · Contrôles et statut
- **RG-CTL-01 Code de la borne** : valable pour la fenêtre de 20 s en cours ou la précédente ; borne active. Obligatoire.
- **RG-CTL-02 Identité** : passkey vérifiée avec vérification de l'utilisateur, ou PIN correct avec jeton d'appareil valide. Obligatoire. 5 PIN faux → blocage 15 min.
- **RG-CTL-03 Présence** : IP du client dans la liste des IP du bureau, **ou** position à moins de **150 m** du site avec une précision ≤ **100 m**.
- **RG-CTL-04 Statut** :
  - CTL-01, 02, 03 réussis → `VALIDE`
  - CTL-01 et 02 réussis, CTL-03 échoué ou position refusée → `A_VERIFIER` (paramètre `si_presence_non_prouvee` = `A_VERIFIER` par défaut, ou `REFUSER`)
  - Pointage extérieur → `A_VALIDER`
  - Départ avant 16:45 → `A_VERIFIER`
- Statuts possibles : `VALIDE`, `A_VERIFIER`, `A_VALIDER`, `REFUSE`, `ANNULE`.

### RG-COR · Corrections
- **RG-COR-01** Aucun pointage n'est jamais supprimé ni modifié dans ses faits (heure, agent, contrôles). Seul son **statut** évolue, par une **décision** (VALIDER, REFUSER, ANNULER) portant un auteur, une date et un motif.
- **RG-COR-02** « Ajouter un pointage oublié » et « pointage assisté » (agent présent au bureau du RH sans téléphone utilisable) créent un pointage `source = MANUEL`, avec l'heure saisie, le motif obligatoire et l'auteur.
- **RG-COR-03** Un mois **validé** est verrouillé : plus aucune décision ni ajout sur ce mois.

### RG-MOI · Décompte mensuel
Pour chaque agent actif et chaque jour ouvré du mois :

| Situation | Classement |
|---|---|
| Arrivée retenue (`VALIDE`, ou validée après vérification) | Présent |
| Pointage extérieur validé, ou absence « Mission » | Mission |
| Absence justifiée (congé, permission, autre) | Absence justifiée |
| Ni pointage retenu, ni absence | Absence non justifiée |

Indicateurs par agent : jours ouvrés, présents, missions, absences justifiées, absences non justifiées, nombre de retards, minutes de retard (somme RG-RET-02), départs anticipés, départs non pointés, heures pointées (départ − arrivée). Un pointage `A_VERIFIER` ou `A_VALIDER` non traité **bloque** la validation du mois.

### RG-CON · Conservation
- Pointages, décisions, états mensuels : **5 ans**. Positions GPS : **12 mois**, puis effacement des coordonnées (on garde seulement « présence prouvée par GPS : oui/non »). Journal d'audit : **5 ans**. Ces durées sont paramétrables et appliquées par une tâche planifiée.

---

## 4. Borne du hall [maquettes 01, 02]

- **EF-BOR-01** Affiche : logo, heure, date, QR renouvelé toutes les 20 s avec compte à rebours, les 3 étapes, les 3 derniers pointages (prénom, nom, type, heure), l'état en ligne / hors connexion.
- **EF-BOR-02** Le QR est calculé sur la borne (fonctionne sans réseau) ; l'horloge de la borne se recale sur le serveur toutes les 10 minutes quand le réseau est là.
- **EF-BOR-03** Installation par un lien à usage unique généré par l'ADMIN ; désactivation et régénération du secret possibles.
- **EF-BOR-04** Fonctionne sur la tablette Android 7.1 de la borne (navigateur ancien) en mode kiosque.

---

## 5. Espace d'administration [maquettes 40 à 43]

- **EF-ADM-01 Connexion** : e-mail + mot de passe, puis passkey (2ᵉ facteur obligatoire). Enrôlement de la passkey à la première connexion. Session de 8 h, expiration après 30 min d'inactivité.
- **EF-ADM-02 Présences du jour** : compteurs (présents/attendus, retards, non pointés, à l'extérieur, absences justifiées), liste filtrable (statut, service, recherche), choix de la date, rafraîchissement toutes les 30 s, export CSV.
- **EF-ADM-03 Validations** : pointages `A_VALIDER` et `A_VERIFIER` avec le détail et une carte ; valider ; refuser (motif obligatoire) ; agents sans pointage → « ajouter un pointage » ; pointage assisté ; annuler (motif) ; journal des décisions.
- **EF-ADM-04 Agents** : liste, fiche, import CSV (`matricule;nom;prenom;service;site`), désactivation (jamais de suppression), codes d'activation, réinitialisation d'accès (ADMIN), absences justifiées.
- **EF-ADM-05 État mensuel** : tableau RG-MOI ; circuit Brouillon → Validé par le RH (verrouillage) → Transmis à la comptabilité ; export Excel (onglets Synthèse et Détail jour par jour).
- **EF-ADM-06 Paramètres** : horaires, tolérances, jours travaillés, jours fériés, IP du bureau, sites (coordonnées, rayon), durée du QR, comportement si présence non prouvée, valideur, durées de conservation. Chaque modification crée une **version** applicable à partir du lendemain ; une journée passée se calcule avec la version en vigueur ce jour-là.
- **EF-ADM-07 Bornes, comptes, clés d'API, journal d'audit** (ADMIN).

## 6. API externe (EF-API)

- `GET /api/v1/pointages?du=AAAA-MM-JJ&au=AAAA-MM-JJ`, `GET /api/v1/etats-mensuels/{AAAA-MM}`, `GET /api/v1/agents`.
- Clé d'API en en-tête `Authorization: Bearer …`, créée par l'ADMIN, lecture seule, sans coordonnées GPS. Chaque appel est journalisé.

## 7. Préparé pour le terrain (EF-TER, non développé en V1)

Le modèle gère des **sites** (siège, Palais, Corniche…) avec coordonnées et rayon, et des **points de pointage** de deux types : `BORNE_DYNAMIQUE` (QR qui change) et `QR_FIXE` (affiche plastifiée sur un site, signée, **position GPS obligatoire**). Un agent est rattaché à un site. La V1 n'utilise que le siège et la borne du hall.
