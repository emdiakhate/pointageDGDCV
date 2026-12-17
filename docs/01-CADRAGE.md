# 01 · Cadrage du projet Badge Pro

Document de référence. En cas de doute sur le périmètre, ce document fait foi.
Version 1.1 · 17 décembre 2026 (décisions du cadrage v2) · Auteur et propriétaire du produit : Elhadji Malick Diakhate

## 1. Contexte

La Direction Générale du Cadre de Vie (DGCV) n'a pas d'outil fiable pour suivre les arrivées et départs de ses agents de bureau (100 à 150 personnes). Le Directeur général a demandé une solution. Badge Pro est une première au Sénégal dans une administration publique : un pointage par smartphone, confirmé par l'empreinte digitale de l'agent, sans stocker aucune donnée biométrique.

Le produit appartient à son auteur (Elhadji Malick Diakhate), qui le met gratuitement à disposition de la DGCV. Il doit pouvoir être proposé ensuite à d'autres institutions, sous forme de code source ou de service. Le code n'est pas publié en logiciel libre.

## 2. Objectifs

1. Chaque agent pointe son arrivée et son départ **en moins de 10 secondes**, depuis la borne du hall.
2. Un agent en mission, réunion ou visite pointe **depuis le lieu**, avec sa position.
3. Le RH, le DG et la comptabilité disposent de données **fiables, traçables et incontestables**, qui peuvent servir de base à des retenues sur salaire ou à des mesures disciplinaires.
4. Le RH produit chaque mois un **état des présences** exportable (Excel) pour la paie.
5. Le système est **conforme** à la loi sénégalaise sur les données personnelles et prêt pour la déclaration à la CDP.

## 3. Critères de succès

| Critère | Cible |
|---|---|
| Temps de pointage (scan → confirmation) | < 10 s pour 95 % des pointages |
| Agents actifs (au moins un pointage par jour ouvré) après 1 mois de généralisation | > 90 % |
| Pointages contestés impossibles à trancher avec les données | 0 |
| Incidents de sécurité ou fuite de données | 0 |
| Disponibilité de 07:00 à 18:00 les jours ouvrés | > 99 % |

## 4. Périmètre

### Dans le périmètre (V1)
- Activation du téléphone de l'agent par passkey (empreinte), et **mode code PIN** pour les téléphones incompatibles.
- Borne du hall affichant un QR renouvelé toutes les 20 secondes.
- Pointage d'arrivée et de départ à la borne, avec contrôles (code, identité, présence au bureau).
- Pointage extérieur (mission, réunion, visite, formation) avec position GPS, validé par le RH.
- Espace admin multi-profils : RH, DG, Comptabilité, Admin (service informatique).
- Validations, corrections tracées, absences justifiées, journal d'audit infalsifiable.
- État mensuel avec circuit de validation (Brouillon → Validé RH → Transmis compta) et export Excel.
- Paramètres modifiables (horaires, tolérances, contrôles, jours fériés).
- API en lecture pour d'autres applications (back-office RH/paie existant).

### Hors périmètre de la V1 (mais l'architecture doit le permettre)
- **Agents de terrain** (programme Emploi des jeunes, environ 2000 agents, plusieurs sites) : le modèle de données gère dès la V1 plusieurs **sites** et plusieurs **points de pointage** ; le parcours terrain sera développé ensuite.
- Profil Chef de service actif (modélisé, désactivé).
- Notifications (rappel aux non-pointés, alerte de départ non pointé) : **aucune notification en V1**.

### Exclu
- Plusieurs institutions dans la même installation (une installation = une institution).
- Interface en wolof.
- Connexion via Microsoft 365.
- Lecteur d'empreinte physique sur la borne.

## 5. Parties prenantes

| Rôle | Qui | Attente |
|---|---|---|
| Commanditaire | Directeur général de la DGCV | « Un pointage qui fonctionne » |
| Propriétaire du produit, spécifications, recette | Elhadji Malick Diakhate | Qualité, conformité, réutilisabilité |
| Développement | Claude Code, piloté par le propriétaire | Spécifications claires |
| Maintenance et support (téléphones perdus, comptes) | Service informatique, digitalisation et IA | Outils d'administration simples |
| Utilisateurs métier | RH, DG, Comptabilité | Données fiables, exports |
| Utilisateurs finaux | Agents de bureau | Rapidité, simplicité, respect de la vie privée |
| Régulateur | Commission de protection des données personnelles (CDP) | Conformité à la loi 2008-12 |

## 6. Contraintes

- **Légales** : loi n° 2008-12 sur les données personnelles (déclaration ou demande d'autorisation à la CDP avant la généralisation) ; loi de 2026 sur la sécurité numérique, qui imposerait l'hébergement des données publiques au Sénégal (à confirmer par un juriste). Note de service du DG et information écrite des agents avant la mise en service.
- **Hébergement** : prototype sur un serveur simple hors du Sénégal, avec des volontaires informés ; **production hébergée au Sénégal** (serveur interne de la DGCV demandé, sinon hébergeur national).
- **Matériel** : borne = tablette Android 7.1.2, 2 Go de RAM, tactile. Téléphones des agents très variés, y compris anciens.
- **Réseau** : le bureau dispose d'une IP publique fixe. Le Wi-Fi du bureau n'est **pas accessible à tous les agents** : le GPS sert de secours, et des pointages « à vérifier » sont acceptés au début (mesure pendant le pilote).
- **Équipe** : le code est écrit par Claude Code. Le propriétaire, développeur Java senior, relit lui-même les parties sensibles (sécurité, règles de pointage, migrations) et valide chaque demande de fusion ; le reste repose sur les relecteurs automatiques. L'équipe du service informatique maintient.
- **Calendrier** : pilote opérationnel en un mois ; généralisation après la déclaration CDP.
- **Pas d'audit de sécurité externe prévu** : la sécurité repose sur les contrôles automatiques, les relectures indépendantes et un scan de vulnérabilités avant le pilote.

## 7. Risques principaux

| Risque | Parade |
|---|---|
| Un agent pointe pour un collègue absent | QR qui expire en 20 s + empreinte + contrôle de présence (Wi-Fi ou GPS) |
| Téléphone incompatible utilisé comme excuse | Mode code PIN + pointage assisté par le RH, tracé |
| Contestation d'une retenue sur salaire | Journal infalsifiable, détail jour par jour, motif de chaque correction |
| Fuite de données (positions, présences) | Accès restreints, chiffrement, journal, durées de conservation, hébergement national |
| Borne en panne ou hors réseau | QR calculé localement ; secours : pointage extérieur validé ou pointage assisté |
| Navigateur ancien de la borne (Android 7.1.2, magasin de certificats figé) : un changement futur de la chaîne de certificats Let's Encrypt pourrait rendre le site inaccessible depuis la borne | Version 7.1.2 confirmée (certificat actuel accepté) ; vérification de la borne après chaque renouvellement ; alerte si la borne n'appelle plus le serveur (07-EXPLOITATION) ; plan B : autre navigateur ou autre tablette |
| Wi-Fi du bureau non accessible à tous : beaucoup de « à vérifier » | GPS en secours ; taux mesuré pendant le pilote ; ajustement des plages d'IP ou du Wi-Fi ensuite |
| Rejet par les agents | Information, rapidité du geste, transparence (chaque agent voit ses propres données) |
| Dépendance à une seule personne | Documentation, décisions d'architecture écrites, code testé |
