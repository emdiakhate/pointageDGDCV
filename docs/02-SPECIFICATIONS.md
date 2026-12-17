# 02 · Spécifications fonctionnelles

Chaque exigence a un identifiant (`EF-…` pour une fonctionnalité, `RG-…` pour une règle de gestion). Le code, les tests et les demandes de fusion citent ces identifiants. Les critères d'acceptation sont écrits « Étant donné / Quand / Alors » et deviennent des tests.

Écrans de référence : `docs/maquettes/` (le numéro de maquette est indiqué entre crochets). **En cas d'écart, ces spécifications font foi sur les maquettes** (liste des écarts : `docs/maquettes/README.md`).

Les valeurs marquées *(provisoire, Qn)* sont des valeurs provisoires en attente de décision : voir `09-QUESTIONS-OUVERTES.md`. Les valeurs marquées *(décidé, Qn)* ont été tranchées par le propriétaire : voir « Questions tranchées » dans `09-QUESTIONS-OUVERTES.md`. L'ordre de réalisation est celui de `08-PLAN.md` : une exigence décrite ici peut n'être réalisée qu'en phase 4 ou 5.

---

## 1. Profils

| Profil | Qui | Connexion |
|---|---|---|
| AGENT | Tout membre du personnel qui pointe | Passkey (empreinte) ou code PIN de secours ; session de consultation de 30 jours sur son téléphone (EF-ACC-05) |
| RH | Service des ressources humaines | E-mail + mot de passe **+ passkey obligatoire** |
| DG | Directeur général et son cabinet | Idem |
| COMPTA | Comptabilité | Idem |
| ADMIN | Service informatique (support, paramétrage technique) | Idem |
| CHEF | Chef de service (désactivé en V1) | Idem |

Une personne peut avoir un compte AGENT et un compte d'administration (ex. : le RH pointe aussi). Les deux sessions sont distinctes (EF-ACC-05, EF-ADM-01).

### Matrice des droits (EF-DRT-01)

| Action | AGENT | RH | DG | COMPTA | ADMIN | CHEF* |
|---|---|---|---|---|---|---|
| Pointer, voir son propre historique | ✔ | | | | | |
| Voir les présences (jour, historique) | | ✔ | ✔ lecture | | ✔ | ses agents |
| Voir les positions GPS, les adresses IP et le navigateur | | ✔ | | | ✔ | |
| Valider / refuser un pointage | | ✔ | | | | ses agents* |
| Ajouter un pointage oublié, pointage assisté, annuler un pointage | | ✔ | | | | |
| Saisir ou annuler une absence justifiée | | ✔ | | | | |
| Valider puis transmettre l'état mensuel | | ✔ | lecture | | | |
| Rouvrir un mois transmis (motif obligatoire ; aussi un mois validé *(décidé, Q14)*) | | ✔ | | | | |
| Télécharger l'état mensuel | | ✔ | ✔ | ✔ si transmis | | |
| Gérer les agents (import, fiche, désactivation) ; les absences sont réservées au RH (ligne ci-dessus) | | ✔ | | | ✔ | |
| Générer un code d'activation pour un agent **sans appareil actif** (jamais activé, ou PIN révoqué après échecs) | | ✔ | | | ✔ | |
| Générer un code d'activation pour un agent **qui a un appareil actif** (réinitialisation d'accès : téléphone perdu ou changé) | | | | | ✔ | |
| Paramètres métier (horaires, tolérances, jours fériés) | | ✔ | | | | |
| Déclarer ou retirer un jour férié avec effet immédiat (RG-HOR-03) | | ✔ | | | ✔ | |
| Voir l'état des bornes (en ligne, dernière activité) | | ✔ lecture | | | ✔ | |
| Gérer les bornes (installer, désactiver, changer la clé) | | | | | ✔ | |
| Gérer les sites (coordonnées, rayon, plages d'IP) *(décidé, Q11)* | | | | | ✔ | |
| Paramètres techniques (dont les paliers du PIN), comptes, clés d'API, journal d'audit | | | | | ✔ | |

\* Profil CHEF activé plus tard par le paramètre `valideur = CHEF`.

La règle « le RH ne génère un code que pour un agent sans appareil actif » découle de « Réinitialiser l'accès = ADMIN seul » : sans elle, le RH pourrait activer son propre téléphone au nom d'un agent et pointer pour lui (04-SECURITE, SEC-AUT-07).

Critères d'acceptation :
- Étant donné un compte DG, quand il appelle l'action « valider un pointage », alors la réponse est un refus (403) et rien ne change.
- Étant donné un compte COMPTA, quand il ouvre « Présences du jour », alors l'accès est refusé.
- Étant donné un compte COMPTA, quand l'état d'un mois n'a jamais été « Transmis », alors il ne peut pas le télécharger.
- Étant donné un compte RH, quand il consulte les bornes, alors il voit leur état ; quand il tente d'en désactiver une ou d'en changer la clé, alors la réponse est un refus (403).
- Étant donné un compte DG, quand il consulte un pointage, alors ni la position GPS, ni l'adresse IP, ni le navigateur ne figurent dans la réponse.
- Étant donné un agent dont la passkey est active, quand un compte RH demande un code d'activation pour lui, alors la réponse est un refus (403) ; un compte ADMIN l'obtient, et l'action est journalisée.

---

## 2. Agent

### EF-ACT · Activation du téléphone [maquettes 10 à 13]

- **EF-ACT-01** Le RH ou l'ADMIN génère pour un agent un **code d'activation** de 6 chiffres, valable 7 jours, à usage unique (le RH seulement pour un agent sans appareil actif, EF-DRT-01). Il n'est affiché qu'une fois (imprimable). En générer un nouveau annule le précédent.
- **EF-ACT-02** L'agent ouvre `/activer`, saisit son matricule et le code. Après 5 échecs pour un matricule : blocage de 15 minutes.
- **EF-ACT-03** Écran d'explication : l'empreinte reste dans le téléphone, la Direction ne la reçoit jamais. L'écran dit aussi ce qui est collecté et combien de temps (heure de pointage, adresse IP, navigateur, position GPS seulement hors du réseau du site ou en mission), conformément à 05-DONNEES-PERSONNELLES.
- **EF-ACT-04** L'agent enregistre une **passkey** (vérification de l'utilisateur obligatoire). Écran « Téléphone enregistré » avec nom, service, horaires.
- **EF-ACT-05** Si le téléphone ne permet pas de créer une passkey, l'agent choisit un **code PIN** à 4 chiffres (refus des suites évidentes : 0000, 1234…). Le téléphone reçoit un jeton d'appareil. Au pointage, le PIN remplace l'empreinte. Ces pointages portent `methode = PIN`. Blocage et révocation après échecs : RG-CTL-02.
- **EF-ACT-06** Un agent a **un seul appareil actif**. Une nouvelle activation révoque l'ancienne passkey ou l'ancien jeton.
- **EF-ACT-07** Un téléphone ne porte qu'**un seul agent** *(décidé le 2026-12-17, Q27)* : à l'activation, le navigateur reçoit un identifiant d'appareil aléatoire (cookie technique), lié à cet agent. Sans cette règle, un agent pourrait confier son code d'activation à un collègue, qui pointerait pour les deux. Détails *(décidé, Q28)* :
  - **Activation** d'un agent depuis un navigateur déjà lié à un autre agent dont l'appareil est actif : **refusée** (« Ce téléphone est déjà enregistré pour un autre agent. Adressez-vous au RH. »), signalée au RH ; le lien existant n'est pas modifié. Le lien se libère quand l'appareil de l'autre agent est révoqué (EF-ACT-06, réinitialisation, désactivation).
  - **Pointage** depuis un navigateur lié à un autre agent : enregistré, signalé « appareil partagé », statut `A_VERIFIER` (RG-CTL-04).
  - **Pointage** sans identifiant d'appareil ou avec un identifiant inconnu (cookies effacés, navigation privée, autre navigateur) : enregistré, signalé « appareil non reconnu », statut `A_VERIFIER` ; le navigateur reçoit un nouvel identifiant, lié à cet agent à la place de l'ancien.
  - Ces deux signalements ne sont jamais levés par une validation automatique (EF-EXT-04) : seul le RH les traite.

Critères d'acceptation :
- Étant donné un code expiré ou déjà utilisé, quand l'agent le saisit, alors un message clair s'affiche et rien n'est créé.
- Étant donné 5 codes faux, quand l'agent en saisit un 6ᵉ (même juste), alors il est refusé jusqu'à la fin du blocage.
- Étant donné un téléphone sans support des passkeys, quand l'agent active, alors le parcours PIN lui est proposé.
- Étant donné un navigateur lié à l'agent A (appareil actif), quand l'agent B tente d'y activer son compte, alors l'activation est refusée, le navigateur reste lié à A et le RH voit le signalement.
- Étant donné un navigateur lié à l'agent A, quand un pointage y est confirmé avec la passkey de l'agent B, alors il est enregistré pour B en `A_VERIFIER` avec le signalement « appareil partagé », y compris s'il s'agit d'un pointage extérieur un jour d'absence « Mission ».
- Étant donné un pointage sans identifiant d'appareil, alors il est enregistré en `A_VERIFIER` avec le signalement « appareil non reconnu », et le pointage suivant depuis ce navigateur n'est plus signalé.

### EF-PTG · Pointage à la borne [maquettes 21 à 23, 25]

- **EF-PTG-01** L'agent scanne le QR de la borne (appareil photo du téléphone, ou lecteur intégré de secours dans l'accueil). Le QR ouvre `/p?b=<borne>&t=<fenêtre>&c=<code>`.
- **EF-PTG-02** Le serveur vérifie **d'abord** le code (RG-CTL-01). Code invalide ou expiré : « Ce code a expiré. Scannez à nouveau la borne. » Rien n'est enregistré.
- **EF-PTG-03** Le serveur prépare une demande d'empreinte liée à ce code. L'agent pose son doigt (ou saisit son PIN). L'empreinte ou le PIN est exigé à **chaque** pointage, même si la session de consultation est ouverte (EF-ACC-05).
- **EF-PTG-04** Le serveur indique au téléphone si une position est nécessaire : seulement si l'IP n'est dans aucune plage d'IP du site (RG-CTL-03). Le téléphone ne demande alors la position qu'avec l'accord de l'agent. Le serveur n'enregistre **jamais** une position reçue alors que l'IP est dans une plage du site.
- **EF-PTG-05** Le serveur enregistre le pointage (type selon RG-TYP, statut selon RG-CTL) et affiche : type, **heure serveur**, statut (« À l'heure », « Retard de 12 min », « Départ anticipé »), contrôles réussis.
- **EF-PTG-06** Si c'est le premier pointage retenu du jour et qu'il a lieu après le seuil `seuil_question_type` (12:00 par défaut), l'application demande « Arrivée ou départ ? » avant d'enregistrer (RG-TYP-04). De même, un départ avant 16:45 demande un motif avant d'enregistrer (RG-DEP-03).
- **EF-PTG-07** Le pointage complet (scan → confirmation) prend moins de 10 secondes sur un réseau mobile ordinaire. **Mesuré pendant la recette** (tâche 3.3) sur la vraie borne et de vrais téléphones.

Critères d'acceptation :
- Étant donné un code de la fenêtre précédente (moins de 40 s), quand l'agent confirme, alors le pointage est accepté.
- Étant donné un code de plus de 40 s, alors il est refusé.
- Étant donné une empreinte annulée par l'agent, alors rien n'est enregistré.
- Étant donné une IP dans une plage d'IP du site, alors aucune position n'est demandée, et une position envoyée quand même n'est pas enregistrée.

### EF-EXT · Pointage extérieur [maquettes 30, 31]

- **EF-EXT-01** Depuis l'accueil : « Je suis à l'extérieur ». Motif (Mission, Réunion, Visite, Formation), lieu et objet obligatoires.
- **EF-EXT-02** Position GPS **obligatoire** (précision affichée). Si l'agent la refuse : explication pour l'autoriser.
- **EF-EXT-03** Confirmation par empreinte ou PIN. Statut `A_VALIDER`. Écran « Pointage envoyé · en attente de validation ».
- **EF-EXT-04** Une absence de type « Mission » saisie à l'avance par le RH vaut validation automatique des pointages extérieurs de l'agent ces jours-là (décision `VALIDER` tracée, auteur « système », avec la référence de l'absence). Une mission d'une demi-journée valide les pointages extérieurs de tout ce jour *(décidé, Q25)*. **Exception** : un pointage signalé « appareil partagé » ou « appareil non reconnu » (EF-ACT-07) n'est jamais validé automatiquement ; il reste `A_VERIFIER`. Annulation de cette absence après coup : RG-ABS-05.
- **EF-EXT-05** Le type (arrivée ou départ) suit RG-TYP, y compris la question de RG-TYP-04. Une journée commencée à la borne peut se terminer par un départ extérieur (journée mixte, voir RG-MOI).

Critères d'acceptation :
- Étant donné une absence « Mission » saisie pour le 10, quand l'agent pointe à l'extérieur le 10, alors le pointage est `VALIDE` par une décision d'auteur « système » qui cite l'absence ; le 11, le même pointage reste `A_VALIDER`.
- Étant donné une absence « Mission » annulée après avoir validé deux pointages, alors ces deux pointages restent `VALIDE` et l'écran d'annulation les liste (RG-ABS-05).

### EF-ACC · Accueil et historique [maquettes 20, 24]

- **EF-ACC-01** Statut du jour : « Pas encore pointé », « Présent depuis 07:58 », « Journée terminée · 9 h 08 ».
- **EF-ACC-02** Bouton principal « Pointer mon arrivée » / « Pointer mon départ » (caché quand la journée est terminée) ; bouton « Je suis à l'extérieur ».
- **EF-ACC-03** « Ma semaine » puis historique du mois : heures, statuts, contrôles (« présence prouvée par le réseau du site » ou « par GPS »), décisions du RH (l'agent voit si un pointage a été refusé et pourquoi), absences (y compris annulées, avec le motif). Les réponses de l'espace agent ne contiennent **ni** adresse IP, **ni** coordonnées GPS, **ni** navigateur ; l'agent en obtient une copie sur demande au RH (05 §3, *décidé, Q22*).
- **EF-ACC-04** Toute l'interface agent fonctionne sur un écran de 360 px de large, avec des cibles tactiles de 44 px minimum.
- **EF-ACC-05 Session de consultation** : le téléphone de l'agent garde une session de **30 jours** qui permet seulement de **consulter** ses propres données (accueil, historique). Elle part de la dernière vérification réussie de l'empreinte ou du PIN *(décidé, Q16)*. Elle ne permet jamais de pointer : chaque pointage exige l'empreinte ou le PIN liés au code de la borne (EF-PTG-03). Session expirée : l'agent confirme son empreinte (ou son PIN) pour consulter ; cette vérification **ne vaut pas pointage** et un PIN faux saisi ici compte dans le même compteur d'échecs (RG-CTL-02). La session est fermée à la révocation de l'appareil, à la réinitialisation d'accès et à la désactivation de l'agent. Elle est distincte de toute session d'administration.

Critères d'acceptation :
- Étant donné une session de consultation valide sans nouvelle empreinte, quand le téléphone tente d'enregistrer un pointage, alors rien n'est enregistré.
- Étant donné une session de plus de 30 jours, quand l'agent ouvre l'accueil, alors l'empreinte (ou le PIN) lui est demandée avant tout affichage de ses données.
- Étant donné une empreinte vérifiée pour consulter, quand le téléphone la présente pour confirmer un pointage, alors elle est refusée.

---

## 3. Règles de gestion

Toutes les valeurs sont des paramètres (RG-PAR) ; les valeurs indiquées sont celles par défaut. Exception : la durée du QR est **fixe à 20 s** en V1 (RG-CTL-01), ce n'est pas un paramètre.

### RG-HOR · Horaires et jours fériés
- **RG-HOR-01** Arrivée **08:00**. Tolérance jusqu'à **08:30** inclus. Départ **17:00**. Jours travaillés : lundi à vendredi.
- **RG-HOR-02** La journée d'un pointage est la date en heure de Dakar (`Africa/Dakar`, UTC+0).
- **RG-HOR-03 Jours fériés** : saisis chaque année par le RH (y compris les fêtes religieuses à date variable) ; comme tout paramètre, une modification s'applique à partir du lendemain. **Exception** : un jour férié annoncé tard peut être déclaré par le RH ou l'ADMIN **avec effet immédiat** ; c'est une exception tracée dans le journal d'audit (auteur, date, motif). Détails *(décidé, Q21)* :
  - Motif obligatoire.
  - Jour concerné : le jour même ou un jour futur ; un jour passé seulement s'il appartient à un mois **non verrouillé** (mois en cours, ou mois précédent encore en brouillon), ou à un mois verrouillé **après réouverture** (RG-COR-04). C'est la seule exception à la règle « une journée passée se calcule avec la version des paramètres en vigueur ce jour-là » (EF-ADM-06) ; les jours touchés sont recalculés.
  - Un jour férié peut aussi être **retiré ou déplacé** avec la même exception (effet immédiat, motif, trace), par exemple quand une fête religieuse change de date.
  - Les pointages faits ce jour-là restent enregistrés (jamais supprimés) ; le jour n'est plus compté comme jour ouvré dans RG-MOI. Sur un jour férié, **aucun départ n'est anticipé**, y compris les départs faits après la déclaration : pas de motif demandé, pas de signalement « départ anticipé », pas de `A_VERIFIER` pour cette raison. Les pointages de ce jour **ne bloquent pas** la validation du mois.

Critères d'acceptation :
- Étant donné un jour ouvré avec 40 arrivées déjà enregistrées, quand le RH le déclare férié avec effet immédiat et un motif, alors les 40 pointages existent toujours, le jour sort des jours ouvrés du mois, et le journal contient la déclaration avec son motif.
- Étant donné un jour déclaré férié à 10:00, quand un agent pointe son départ à 10:30, alors aucun motif n'est demandé, le départ n'est pas signalé anticipé et il ne bloque pas la validation du mois.
- Étant donné une déclaration de jour férié sans motif, ou pour un jour d'un mois verrouillé non rouvert, alors elle est refusée.
- Étant donné un jour férié déclaré pour aujourd'hui, quand le RH le retire avec un motif, alors le jour redevient ouvré, et le journal contient le retrait et son motif.
- Étant donné un compte DG ou COMPTA, quand il déclare ou retire un jour férié, alors la réponse est un refus (403) ; un compte ADMIN y arrive.

### RG-TYP · Arrivée ou départ
- **RG-TYP-01** Le premier pointage retenu (non refusé, non annulé) de la journée est une **arrivée**, le suivant un **départ** (sauf RG-TYP-04).
- **RG-TYP-02** Après le départ, un nouveau scan affiche « Votre journée est déjà terminée. Contactez le RH en cas d'erreur. » et n'enregistre rien.
- **RG-TYP-03** Anti-doublon : un scan moins de 2 minutes après le précédent pointage du même agent ne crée rien et réaffiche la confirmation précédente.
- **RG-TYP-04 Arrivée oubliée** : si l'agent n'a encore aucun pointage retenu ce jour-là et pointe **après 12:00** (paramètre `seuil_question_type` ; comparaison à la minute, comme RG-RET-02 : 12:00:59 n'est pas « après 12:00 », 12:01:00 l'est), l'application demande « Arrivée ou départ ? ».
  - « Arrivée » : arrivée normale (comptée en retard selon RG-RET).
  - « Départ » : un **départ** est enregistré, l'arrivée est marquée **manquante** (`arrivee_manquante`) et le pointage est signalé au RH. Son statut suit RG-CTL-04 : `A_VERIFIER` à la borne, `A_VALIDER` à l'extérieur. Le RH ajoute l'arrivée oubliée (RG-COR-02), valide le départ seul, ou le refuse.
  - Si ce départ a lieu avant 16:45, RG-DEP-03 s'applique aussi : l'agent saisit un motif et le départ est signalé « départ anticipé » *(décidé, Q20)*.
  - Avec une absence justifiée le matin, la question est quand même posée ; une réponse « Arrivée » n'est pas comptée en retard (RG-RET-05) *(décidé, Q13)*.
  - L'heure retenue est l'heure serveur de la vérification de l'empreinte, pas celle de la réponse ; la journée est celle de cette heure. Sans réponse dans les 2 minutes, rien n'est enregistré *(décidé, Q20)*.
  - Au moment de la réponse, le serveur vérifie à nouveau que l'agent n'a toujours aucun pointage retenu ce jour-là.
  - La question ne peut pas être contournée : un type envoyé par le téléphone sans que le serveur ait posé la question est refusé.
  - Cas combinés (départ choisi avant 16:45, pointage extérieur) : RG-CTL-04 et Q20.

Critères d'acceptation :
- Étant donné un agent sans pointage ce jour, quand il pointe à 11:59 ou à 12:00:59, alors aucune question n'est posée et une arrivée est enregistrée.
- Étant donné un agent sans pointage ce jour, quand il pointe à 12:01, alors la question est posée.
- Étant donné un agent sans pointage ce jour, quand il pointe à 14:00 à la borne et répond « Départ », alors un motif lui est demandé, puis un départ `A_VERIFIER` est enregistré avec les signalements « arrivée manquante » et « départ anticipé ».
- Étant donné un agent sans pointage ce jour, quand il pointe à 14:00 et répond « Arrivée », alors une arrivée en retard de 330 min est enregistrée.
- Étant donné un agent déjà arrivé à 08:10, quand il pointe à 14:00, alors aucune question n'est posée et un départ est enregistré ; un type « arrivée » envoyé par le téléphone est refusé.

### RG-RET · Retard
- **RG-RET-01** Une arrivée est **en retard** si elle a lieu **après 08:30**.
- **RG-RET-02** **Minutes de retard = heure d'arrivée − 08:30.** Exemple : arrivée à 08:41 → retard de 11 min. Arrivée à 08:30:59 → à l'heure.
- **RG-RET-03** Entre 08:00 et 08:30, l'arrivée est « À l'heure » ; l'écart depuis 08:00 est affiché pour information dans l'admin.
- **RG-RET-04** Un pointage extérieur validé n'est jamais compté en retard.
- **RG-RET-05** Avec une absence justifiée le **matin** (RG-ABS), l'arrivée n'est pas comptée en retard *(décidé, Q13)*.

### RG-DEP · Départ
- **RG-DEP-01** Départ à 17:00 ou après : normal.
- **RG-DEP-02** Départ entre **16:45 et 17:00** : enregistré et **signalé** « départ anticipé ».
- **RG-DEP-03** Départ **avant 16:45** : l'agent doit confirmer et saisir un motif (texte court, sans information médicale, enregistré avec le pointage) ; le départ est enregistré, signalé « départ anticipé », statut selon RG-CTL-04 (`A_VERIFIER` à la borne). L'heure retenue est celle de la vérification de l'empreinte. S'applique aussi à un départ choisi après la question de RG-TYP-04 *(décidé, Q20)*.
- **RG-DEP-04** Avec une absence justifiée l'**après-midi** (RG-ABS), le départ n'est pas compté anticipé, aucun motif n'est demandé et il n'est pas mis en `A_VERIFIER` pour cette raison *(décidé, Q13)*. Sur un jour férié : RG-HOR-03.
- **RG-DEP-05** Départ **extérieur** avant 16:45 : le motif du pointage extérieur (EF-EXT-01) tient lieu de motif. Le départ est signalé « départ anticipé » au RH, mais une fois validé il n'est **pas compté** dans l'indicateur « départs anticipés » de RG-MOI (même logique que RG-RET-04) *(décidé, Q20)*.
- *Interprétation retenue de la consigne « les départs avant 17 h sont signalés à partir de 16 h 45 » : à confirmer (voir 09-QUESTIONS-OUVERTES, Q1).*

### RG-CTL · Contrôles et statut
- **RG-CTL-01 Code de la borne** : valable pour la fenêtre de **20 s** en cours ou la précédente (durée fixe en V1) ; borne active. Obligatoire.
- **RG-CTL-02 Identité** : passkey vérifiée avec vérification de l'utilisateur, ou PIN correct avec jeton d'appareil valide. Obligatoire.
  - PIN faux : **blocage progressif**, puis **révocation après 10 échecs consécutifs** (décidé). Paliers intermédiaires *(décidé, Q12)* : 5 échecs → blocage 15 min ; 8 → blocage 1 h. Pendant un blocage, même un PIN correct est refusé. À 10 échecs, le jeton d'appareil est révoqué (le téléphone ne peut plus pointer). Le compteur ne repart à zéro qu'après un PIN correct ; les blocages ne le remettent pas à zéro. Les PIN saisis pour consulter (EF-ACC-05) comptent aussi.
  - Après révocation, **le RH réactive** l'agent en lui remettant un nouveau code d'activation (EF-ACT-01) ; l'agent choisit un nouveau PIN.
  - Les paliers sont des paramètres **techniques** (ADMIN), plafonnés : la révocation ne peut pas être repoussée au-delà de 10 échecs.
- **RG-CTL-03 Présence** : IP réelle du client (SEC-QR-04) dans une des **plages d'IP du site** (IPv4 ou IPv6, notation CIDR), **ou** position à moins du **rayon du site** (150 m par défaut) avec une précision ≤ **100 m**. Les plages d'IP, les coordonnées et le rayon viennent **uniquement du site** (version en vigueur ce jour-là, EF-ADM-08).
- **RG-CTL-04 Statut** : on applique la **première** ligne qui correspond, dans cet ordre *(ordre décidé, Q20 ; la ligne 2 découle de Q27, décidée)* :
  1. Présence non prouvée et `si_presence_non_prouvee = REFUSER` (pointage à la borne seulement) → `REFUSE`
  2. Appareil partagé ou appareil non reconnu (EF-ACT-07), **y compris pour un pointage extérieur** → `A_VERIFIER` (jamais validé automatiquement, EF-EXT-04)
  3. Pointage extérieur (y compris un départ extérieur avec arrivée manquante ou avant 16:45) → `A_VALIDER`
  4. Départ avec arrivée manquante (RG-TYP-04) → `A_VERIFIER`
  5. Départ avant 16:45, sauf absence justifiée l'après-midi (RG-DEP-04) et sauf jour férié (RG-HOR-03) → `A_VERIFIER`
  6. Présence non prouvée ou position refusée (`si_presence_non_prouvee = A_VERIFIER`, par défaut) → `A_VERIFIER`
  7. CTL-01, 02, 03 réussis → `VALIDE`
  - Les signalements (« arrivée manquante », « départ anticipé », « présence non prouvée », « appareil partagé », « appareil non reconnu ») sont tous enregistrés et affichés au RH, quel que soit le statut retenu.
- Statuts possibles : `VALIDE`, `A_VERIFIER`, `A_VALIDER`, `REFUSE`, `ANNULE`.
- *Le Wi-Fi du bureau n'est pas accessible à tous les agents : le GPS reste le secours et des `A_VERIFIER` sont acceptés au début. Leur taux est mesuré pendant le pilote (tâche 3.5).*

Critères d'acceptation :
- Étant donné 4 PIN faux consécutifs, quand l'agent saisit un 5ᵉ PIN faux, alors il est bloqué 15 min et un PIN correct est refusé pendant ce temps.
- Étant donné un blocage de 15 min terminé après 5 échecs, quand l'agent saisit 3 nouveaux PIN faux, alors il est bloqué 1 h (le compteur est à 8 : le blocage ne l'a pas remis à zéro).
- Étant donné 9 PIN faux consécutifs, quand l'agent saisit un 10ᵉ PIN faux, alors le jeton est révoqué et un PIN correct est ensuite refusé.
- Étant donné un PIN révoqué, quand le RH génère un nouveau code d'activation et que l'agent active à nouveau, alors il peut pointer avec son nouveau PIN.
- Étant donné une plage IPv6 `/56` du site, quand le téléphone a une adresse IPv6 dans cette plage, alors la présence est prouvée sans GPS.
- Étant donné un départ extérieur à 14:00 avec arrivée manquante, alors le statut est `A_VALIDER` et les signalements « arrivée manquante » et « départ anticipé » sont enregistrés.
- Étant donné un pointage extérieur depuis un appareil partagé, alors le statut est `A_VERIFIER` (et non `A_VALIDER`).
- Étant donné une absence justifiée l'après-midi, quand l'agent pointe son départ à la borne à 12:30, alors aucun motif n'est demandé et, la présence étant prouvée, le départ est `VALIDE`.

### RG-ABS · Absences justifiées
- **RG-ABS-01** Une absence se saisit **par journée** (du … au …) ou **par demi-journée** (un seul jour, `MATIN` ou `APRES_MIDI` ; *décidé, Q13*). Pas d'absence à l'heure en V1.
- **RG-ABS-02** Types : congé, mission, permission, autre. Le commentaire ne doit contenir **aucune information médicale** (rappel sous le champ).
- **RG-ABS-03** Une absence saisie par erreur n'est **jamais supprimée** : elle passe au statut `ANNULE` avec un motif obligatoire, l'auteur et la date.
- **RG-ABS-04** Aucune saisie ni annulation sur un jour d'un mois verrouillé (RG-COR-03) ; une absence à cheval sur un mois verrouillé est refusée.
- **RG-ABS-05** Annuler une absence « Mission » ne change pas seul les pointages qu'elle avait validés automatiquement : l'écran d'annulation les liste, et le RH les traite un par un par décision tracée *(décidé, Q25)*.

Critères d'acceptation :
- Étant donné une absence saisie par erreur, quand le RH l'annule avec un motif, alors elle reste visible avec le statut `ANNULE` et n'est plus comptée dans RG-MOI.
- Étant donné une absence l'après-midi et une arrivée retenue le matin, alors le jour compte 0,5 « Présent » et 0,5 « Absence justifiée ».
- Étant donné un mois validé, quand le RH saisit une absence sur ce mois, alors elle est refusée.
- Étant donné un mois de janvier validé, quand le RH saisit une absence du 30 janvier au 3 février, alors elle est refusée en entier (rien n'est enregistré pour février).

### RG-COR · Corrections
- **RG-COR-01** Aucun pointage n'est jamais supprimé ni modifié dans ses faits (heure, agent, contrôles). Seul son **statut** évolue, par une **décision** (VALIDER, REFUSER, ANNULER) portant un auteur, une date et un motif.
- **RG-COR-02** « Ajouter un pointage oublié » et « pointage assisté » (agent présent au bureau du RH sans téléphone utilisable) créent un pointage `source = MANUEL`, avec l'heure saisie, le motif obligatoire et l'auteur. Il est `VALIDE` dès sa création et une arrivée ajoutée est comptée en retard selon RG-RET avec l'heure saisie ; ajouter l'arrivée ne valide pas le départ `A_VERIFIER`, qui reste à traiter *(décidé, Q15)*.
- **RG-COR-03** Un mois **validé** est verrouillé : plus aucune décision, ajout ni absence sur ce mois, sauf réouverture (RG-COR-04).
- **RG-COR-04 Réouverture** : le RH peut rouvrir un mois transmis (et un mois validé, *décidé, Q14*), avec un **motif obligatoire**. La réouverture est tracée (auteur, date, motif, journal d'audit) et le mois passe « en révision » : il redevient modifiable. Une nouvelle validation puis transmission produit une **nouvelle version** de l'export (« Version 2 », qui remplace la version 1). Les versions précédentes transmises sont conservées, jamais supprimées ; la comptabilité voit toujours la dernière version transmise, et voit que le mois est en cours de révision *(décidé, Q14)*.

Critères d'acceptation :
- Étant donné un départ `A_VERIFIER` avec arrivée manquante, quand le RH ajoute l'arrivée oubliée à 08:45 avec un motif, alors l'arrivée est `VALIDE`, `source = MANUEL`, comptée en retard de 15 min, et le départ reste `A_VERIFIER`.
- Étant donné un mois transmis en version 1, quand le RH le rouvre sans motif, alors c'est refusé ; avec un motif, alors le mois redevient modifiable, et après nouvelle validation et transmission, la comptabilité télécharge la version 2 et peut encore consulter la version 1.

### RG-MOI · Décompte mensuel
Pour chaque agent actif et chaque jour ouvré du mois, on applique la **première** ligne qui correspond :

| Situation | Classement |
|---|---|
| Arrivée retenue **à la borne** (`VALIDE`, ou validée après vérification), quel que soit le lieu du départ (journée mixte : arrivée à la borne, départ à l'extérieur) | Présent |
| Arrivée extérieure validée puis départ à la borne | Présent *(décidé, Q20)* |
| Départ seul **à la borne** validé par le RH (arrivée manquante, RG-TYP-04) | Présent, sans heures pointées ni retard, compté dans « arrivées non pointées » *(décidé, Q15)* |
| Pointages uniquement extérieurs et validés (arrivée et/ou départ, y compris un départ extérieur seul avec arrivée manquante), ou absence « Mission » | Mission |
| Absence justifiée (congé, permission, autre) non annulée | Absence justifiée |
| Ni pointage retenu, ni absence | Absence non justifiée |

Une absence d'une journée entière avec une arrivée retenue le même jour compte « Présent » et apparaît en anomalie au RH *(décidé, Q20)*.

Critères d'acceptation :
- Étant donné une journée avec seulement une arrivée et un départ extérieurs validés, alors elle compte « Mission ».
- Étant donné un congé d'une journée et une arrivée retenue à la borne le même jour, alors le jour compte « Présent » et figure dans les anomalies du RH.

**Demi-journées** *(décidé, Q13)* : une absence d'une demi-journée compte **0,5 jour** dans sa catégorie ; l'autre demi-journée compte 0,5 jour « Présent » si une arrivée est retenue ce jour-là, sinon 0,5 jour « Absence non justifiée ». Les indicateurs en jours acceptent donc des demi-jours.

Indicateurs par agent : jours ouvrés, présents, missions, absences justifiées, absences non justifiées, nombre de retards, minutes de retard (somme RG-RET-02), départs anticipés, départs non pointés, arrivées non pointées, heures pointées (départ − arrivée). Un pointage `A_VERIFIER` ou `A_VALIDER` non traité **bloque** la validation du mois, sauf sur un jour devenu férié (RG-HOR-03).

### RG-CON · Conservation
Durées appliquées par une tâche planifiée. Ce sont des **maximums** (déclarés à la CDP, 05-DONNEES-PERSONNELLES) : le paramétrage peut les raccourcir, jamais les allonger.

| Donnée | Durée | Ce qui se passe à l'échéance |
|---|---|---|
| Pointages, décisions, absences, états mensuels et leurs exports | 5 ans | Purge (mécanisme : Q18) |
| Positions GPS, précision et distance au site | 12 mois | Effacement ; on garde « présence prouvée par GPS : oui/non » |
| Adresses IP (pointages, journal d'audit) | 12 mois | Effacement de l'adresse ; on garde « IP du site : oui/non » (journal : Q17) |
| Navigateur du téléphone (`user_agent`) | 12 mois *(décidé, Q9)* | Effacement |
| Codes d'activation | 30 jours après utilisation, remplacement ou expiration *(décidé, Q24)* | Effacement |
| Journaux techniques (Caddy, application) | 30 jours *(décidé, Q23)* | Effacement |
| Journal d'audit | 5 ans | Purge (Q18) |
| Agent parti | Désactivé le jour de son départ (passkey, PIN et session révoqués) ; **anonymisé automatiquement 5 ans après** | Nom, prénom et matricule remplacés par un identifiant neutre ; clé publique et hachages effacés |
| Compte d'administration | Désactivé à la fin des fonctions ; anonymisé 5 ans après *(décidé, Q10)* | Idem |

---

## 4. Borne du hall [maquettes 01, 02]

- **EF-BOR-01** Affiche : logo, heure, date, QR renouvelé toutes les 20 s avec compte à rebours, les 3 étapes, les 3 derniers pointages, l'état en ligne / hors connexion.
  - Les derniers pointages n'affichent **aucun nom** : seulement les **initiales** (première lettre du prénom et du nom) et l'heure, sous la forme « M.D. · Pointage reçu — 08:12 ». Ni nom, ni prénom, ni type de pointage.
  - **Aucun code n'est affiché en clair** (pas de « Code n° … ») : le code n'existe que dans le QR.
- **EF-BOR-02** Le QR est calculé sur la borne (fonctionne sans réseau) ; l'horloge de la borne se recale sur le serveur toutes les 10 minutes quand le réseau est là.
- **EF-BOR-03** Installation par un **lien à usage unique** généré par l'ADMIN, valable 1 h *(décidé, Q19)*. Chaque installation **crée un nouveau secret** (l'ancien cesse aussitôt de fonctionner) ; l'heure, l'IP et le navigateur de l'installation sont journalisés et montrés à l'ADMIN. Désactivation et régénération du secret possibles (ADMIN uniquement).
- **EF-BOR-04** Fonctionne sur la tablette **Android 7.1.2** de la borne (navigateur ancien) en mode kiosque. Le certificat HTTPS (Let's Encrypt) est accepté par cette version ; le risque d'un changement futur de la chaîne de certificats reste suivi (01-CADRAGE §7).

Critères d'acceptation :
- Étant donné un pointage de l'agent fictif Mamadou Dia à 08:12, quand la borne rafraîchit son flux, alors elle affiche « M.D. · Pointage reçu — 08:12 » et la réponse du serveur ne contient ni nom, ni prénom, ni matricule.
- Étant donné un lien d'installation déjà utilisé, quand il est ouvert une seconde fois (même au même instant que la première), alors une seule installation réussit.

---

## 5. Espace d'administration [maquettes 40 à 43]

- **EF-ADM-01 Connexion** : e-mail + mot de passe, puis passkey (2ᵉ facteur obligatoire). Enrôlement de la passkey à la première connexion. Codes de récupération à usage unique remis à l'enrôlement : ils s'utilisent **après** le mot de passe (jamais à sa place), leurs échecs sont comptés, chaque usage est journalisé, et une nouvelle passkey est exigée ensuite. Blocage après échecs (SEC-AUT-03). Session de 8 h, expiration après 30 min d'inactivité.
- **EF-ADM-02 Présences du jour** : compteurs (présents/attendus, retards, non pointés, à l'extérieur, absences justifiées), liste filtrable (statut, service, recherche), choix de la date, rafraîchissement toutes les 30 s, export CSV (sans position, IP ni navigateur).
- **EF-ADM-03 Validations** (RH) : pointages `A_VALIDER` et `A_VERIFIER` avec le détail et une carte (la carte est visible par le RH et l'ADMIN ; seul le RH valide) ; valider ; refuser (motif obligatoire) ; agents sans pointage → « ajouter un pointage » ; arrivées manquantes (RG-TYP-04) mises en évidence ; pointage assisté ; annuler (motif) ; journal des décisions.
- **EF-ADM-04 Agents** : liste, fiche, import CSV (`matricule;nom;prenom;service;site`), désactivation au départ (jamais de suppression ; anonymisation automatique RG-CON), codes d'activation (EF-DRT-01), réactivation d'un PIN révoqué (RG-CTL-02), réinitialisation d'accès (ADMIN), absences justifiées par journée ou demi-journée et leur annulation (RH seulement, RG-ABS).
- **EF-ADM-05 État mensuel** : tableau RG-MOI ; circuit Brouillon → Validé par le RH (verrouillage) → Transmis à la comptabilité ; réouverture avec motif et nouvelle version (RG-COR-04) ; export Excel (onglets Synthèse et Détail jour par jour) portant le numéro de version, sans position, IP ni navigateur.
- **EF-ADM-06 Paramètres métier** (RH) : horaires, tolérances, jours travaillés, jours fériés (RG-HOR-03), seuil de la question « arrivée ou départ » (RG-TYP-04), comportement si présence non prouvée, valideur, durées de conservation (seulement plus courtes que les maximums de RG-CON). Chaque modification crée une **version** applicable à partir du lendemain ; une journée passée se calcule avec la version en vigueur ce jour-là. La durée du QR n'est **pas** un paramètre (fixe à 20 s en V1).
- **EF-ADM-07 ADMIN** : bornes, paramètres techniques (dont les paliers du PIN, RG-CTL-02), comptes, clés d'API, journal d'audit, déclaration ou retrait d'un jour férié avec effet immédiat (RG-HOR-03). Le RH consulte seulement l'état des bornes (en ligne, dernière activité).
- **EF-ADM-08 Sites** (ADMIN, *décidé, Q11*) : coordonnées, rayon et **plages d'IP** (IPv4 et IPv6) de chaque site. C'est la **seule source** de ces valeurs pour les contrôles de présence. Chaque modification crée une version applicable à partir du lendemain, avec l'historique (auteur, date). Par défaut une seule adresse IPv4 (`/32`) ; une plage plus large exige un motif ; une plage plus large que `/24` en IPv4 ou `/48` en IPv6 est refusée ; une plage privée (réseau local) est refusée si le serveur est hébergé hors du réseau du bureau *(décidé, Q26)*.
- **Pas de notification en V1** : ni rappel aux non-pointés, ni alerte de départ non pointé (hors périmètre, 01-CADRAGE §4).

## 6. API externe (EF-API)

- `GET /api/v1/pointages?du=AAAA-MM-JJ&au=AAAA-MM-JJ`, `GET /api/v1/etats-mensuels/{AAAA-MM}`, `GET /api/v1/agents`.
- Clé d'API en en-tête `Authorization: Bearer …`, créée par l'ADMIN, lecture seule. L'ADMIN tient la liste des applications autorisées et leur finalité. Chaque appel est journalisé.
- Champs renvoyés : matricule, nom, prénom, service, site ; pour un pointage : jour, type, heure, source, statut ; états mensuels : indicateurs RG-MOI. **Jamais** d'adresse IP, de position GPS, de précision, de distance, de navigateur (`user_agent`) ni de texte libre (motifs, lieu, objet, commentaires).
- Les états mensuels ne sont servis que s'ils ont été transmis (dernière version transmise).

## 7. Préparé pour le terrain (EF-TER, non développé en V1)

Le modèle gère des **sites** (siège, Palais, Corniche…) avec coordonnées, rayon et plages d'IP versionnés, et des **points de pointage** de deux types : `BORNE_DYNAMIQUE` (QR qui change) et `QR_FIXE` (affiche plastifiée sur un site, signée, **position GPS obligatoire**). Un agent est rattaché à un site. La V1 n'utilise que le siège et la borne du hall.
