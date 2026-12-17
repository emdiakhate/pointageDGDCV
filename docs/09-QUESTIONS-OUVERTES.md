# 09 · Questions ouvertes

Claude Code n'invente jamais de réponse à ces questions : il applique la valeur provisoire indiquée, la rend paramétrable si possible, et le signale dans sa demande de fusion.

| # | Question | Valeur provisoire | Qui tranche | Statut |
|---|---|---|---|---|
| Q1 | Départs : la consigne est « les départs avant 17 h sont signalés à partir de 16 h 45 ». Interprétation retenue : 16:45–17:00 = signalé ; avant 16:45 = signalé + motif + à vérifier. Est-ce correct ? | Interprétation ci-contre (RG-DEP) | Propriétaire / RH | Ouverte |
| Q2 | Base légale exacte et qualification CDP (déclaration ou autorisation) | Déclaration | Juriste / CDP | Ouverte |
| Q3 | Domaine de production (`pointage.cadredevie.sn` ?) | — | Propriétaire / DG | Ouverte |
| Q4 | Hébergement de production : serveur DGCV (date ?) ou hébergeur national | — | DG | Ouverte |
| Q5 | Plages d'IP publiques du bureau (IPv4 et préfixe IPv6) et coordonnées GPS du siège. Attention : si l'accès Internet du bureau passe par une box 4G, son adresse peut être partagée avec beaucoup d'autres abonnés et ne prouve alors rien | À relever sur place | Service informatique | Ouverte |
| Q6 | Liste des services, des agents et des chefs de service (fichier CSV) | Jeu de données fictif | RH | Ouverte |
| Q7 | Horaires différents certains jours (vendredi, Ramadan) ? | Mêmes horaires toute l'année, paramétrables | RH | Ouverte |
| Q8 | Format attendu de l'export pour la paie (colonnes, ordre) | Format de 02-SPECIFICATIONS RG-MOI | RH / Compta | Ouverte |
| Q9 | Durée de conservation du navigateur du téléphone (`user_agent`) | 12 mois, comme l'IP | Propriétaire / juriste | Ouverte |
| Q10 | Conservation des comptes d'administration après la fin des fonctions | Désactivés, puis anonymisés 5 ans après (comme les agents) | Propriétaire / juriste | Ouverte |
| Q11 | Qui modifie les sites (coordonnées, rayon, plages d'IP) ? | ADMIN seulement ; le RH ne les modifie pas | Propriétaire | Ouverte |
| Q12 | Paliers intermédiaires du blocage progressif du PIN (la révocation à 10 échecs est décidée), et manière dont le RH réactive | 5 échecs consécutifs → 15 min ; 8 → 1 h. Compteur remis à zéro seulement par un PIN correct. Réactivation = nouveau code d'activation remis par le RH, l'agent choisit un nouveau PIN. Paliers réglés par l'ADMIN, révocation jamais au-delà de 10 | Propriétaire | Ouverte |
| Q13 | Demi-journées d'absence : effet sur le retard, le départ et le décompte | 0,5 jour dans la catégorie de l'absence ; l'autre moitié « Présent » si une arrivée est retenue, sinon « Absence non justifiée » ; pas de retard avec une absence le matin (la question « arrivée ou départ ? » reste posée) ; pas de départ anticipé, pas de motif ni de `A_VERIFIER` avec une absence l'après-midi ; une demi-journée porte sur un seul jour | Propriétaire / RH | Ouverte |
| Q14 | Réouverture : aussi pour un mois validé mais pas encore transmis ? Que voit la compta pendant la réouverture ? | Oui pour un mois validé ; la compta garde la dernière version transmise et voit « mois en cours de révision » | Propriétaire / RH / Compta | Ouverte |
| Q15 | Départ seul validé par le RH (arrivée manquante, sans arrivée ajoutée) : comment le compter ? Et un pointage ajouté à la main (RG-COR-02) : quel statut, compté en retard ? | Départ seul : « Présent », sans heures pointées ni retard, compté dans « arrivées non pointées ». Pointage manuel : `VALIDE` dès sa création, retard calculé avec l'heure saisie ; il ne valide pas le départ `A_VERIFIER`, qui reste à traiter | Propriétaire / RH | Ouverte |
| Q16 | Session de 30 jours de l'agent : à partir de quand ? | À partir de la dernière empreinte ou du dernier PIN vérifié (donc renouvelée à chaque pointage) | Propriétaire | Ouverte |
| Q17 | Technique : comment effacer l'IP du journal d'audit après 12 mois sans casser sa chaîne ni autoriser l'`UPDATE` du journal ? | IP dans une table annexe `journal_audit_ip`, hors de la chaîne | Propriétaire (ADR à la tâche 1.8) | Ouverte |
| Q18 | Technique : comment purger les données de plus de 5 ans alors que l'application n'a pas le droit `DELETE` sur les pointages, décisions et journal ? | Fonction SQL dédiée qui ne supprime que les lignes échues, exécutée par un rôle distinct de celui de l'application | Propriétaire (ADR à la tâche 4.4) | Ouverte |
| Q19 | Durée de validité du lien d'installation d'une borne | 24 h, usage unique | Propriétaire | Ouverte |
| Q20 | Cas combinés : départ choisi avant 16:45 après la question « arrivée ou départ ? », départ extérieur avec arrivée manquante, arrivée extérieure puis départ à la borne, absence d'une journée avec une arrivée retenue ; délai de réponse à la question | Ordre des statuts de RG-CTL-04 (refus, puis appareil partagé ou non reconnu → `A_VERIFIER`, puis `A_VALIDER`, puis les autres `A_VERIFIER`, puis `VALIDE`) ; RG-DEP-03 s'applique aussi (motif) ; départ extérieur avant 16:45 : le motif extérieur suffit, et une fois validé il n'est pas compté en départ anticipé (RG-DEP-05) ; tous les signalements sont gardés ; arrivée extérieure puis borne = « Présent » ; absence + arrivée = « Présent » avec anomalie ; 2 minutes pour répondre, sinon rien n'est enregistré | Propriétaire / RH | Ouverte |
| Q21 | Jours fériés annoncés tard : motif ; jours concernés ; retrait ou déplacement ; correction d'un jour passé ; départs faits après la déclaration | Motif obligatoire. Jour même ou futur ; jour passé seulement dans un mois non verrouillé, ou après réouverture d'un mois verrouillé (les jours touchés sont recalculés). Retrait et déplacement avec la même exception. Sur un jour férié, aucun départ n'est anticipé (pas de motif, pas de `A_VERIFIER`) | Propriétaire / RH | Ouverte |
| Q22 | L'agent voit-il dans l'application sa position et son adresse IP, ou seulement sur demande ? | Sur demande au RH ; l'application montre seulement « présence prouvée par le réseau du site / par GPS » | Propriétaire / juriste | Ouverte |
| Q23 | Durée des journaux techniques (Caddy, application) et des sauvegardes ; lieu de la copie de sauvegarde hors du serveur | Journaux : 30 jours. Sauvegardes : 30 jours, toutes au Sénégal en production | Propriétaire / service informatique | Ouverte |
| Q24 | Durée de conservation des codes d'activation | Effacés 30 jours après utilisation, remplacement ou expiration | Propriétaire | Ouverte |
| Q25 | Absence « Mission » annulée après avoir validé automatiquement des pointages extérieurs ; mission d'une demi-journée | Les pointages ne changent pas seuls : le RH les traite un par un par décision tracée ; une mission d'une demi-journée valide les pointages extérieurs de ce jour | Propriétaire / RH | Ouverte |
| Q26 | Largeur des plages d'IP de site | `/32` en IPv4 par défaut ; plus large avec un motif ; jamais plus large que `/24` en IPv4 ni `/48` en IPv6 ; jamais de plage privée si le serveur est hébergé hors du réseau du bureau | Service informatique | Ouverte |
| Q27 | Un même téléphone peut-il porter plusieurs agents ? (risque : un collègue active la passkey d'un absent sur son propre téléphone) | Non : identifiant d'appareil lié à un seul agent ; activation ou pointage depuis un appareil déjà lié à un autre agent → signalé « appareil partagé », pointage `A_VERIFIER` | Propriétaire / RH | Tranchée (2026-12-17) |
| Q28 | Détails de « un téléphone = un seul agent » (Q27) : activation d'un second agent sur un navigateur déjà lié ; pointage sans identifiant d'appareil (cookies effacés, navigation privée, autre navigateur) | Activation refusée tant que l'appareil de l'autre agent est actif, signalée au RH. Pointage sans identifiant connu : enregistré en `A_VERIFIER` « appareil non reconnu », nouvel identifiant lié à l'agent. Ni l'un ni l'autre n'est validé automatiquement par une mission | Propriétaire / RH | Ouverte |

## Mesures à faire pendant la recette et le pilote

| Sujet | Quand | Où consigner |
|---|---|---|
| Temps de pointage < 10 s (EF-PTG-07) sur la vraie borne et de vrais téléphones | Recette (tâche 3.3) | `docs/recette/` |
| Part des agents sans accès au Wi-Fi du bureau, taux de `A_VERIFIER` dû à l'absence de preuve de présence | Pilote (tâche 3.5) | `docs/recette/pilote.md` |
| Acceptation du certificat HTTPS par la borne après chaque renouvellement | Pilote puis production | `docs/recette/pilote.md` |

## Questions tranchées

| Date | Question | Décision |
|---|---|---|
| 2026-12-17 | Minutes de retard | Comptées à partir de 08:30 |
| 2026-12-17 | Durées de conservation | Pointages 5 ans, positions 12 mois, journal 5 ans |
| 2026-12-17 | Double authentification des administrateurs | Obligatoire (passkey) |
| 2026-12-17 | Téléphones incompatibles | Mode PIN obligatoire + pointage assisté par le RH |
| 2026-12-17 | Support des téléphones perdus | Service informatique (profil ADMIN) |
| 2026-12-17 | Plusieurs institutions dans une installation | Non |
| 2026-12-17 | Agents de terrain | Plus tard, mais modèle prêt dès la V1 |
| 2026-12-17 | Versions des composants | Dernières versions stables compatibles ; ADR si l'une diffère de 03-ARCHITECTURE |
| 2026-12-17 | Nom et visibilité du dépôt | `pointageDGDCV`, privé |
| 2026-12-17 | Relecture du code | Le propriétaire (développeur Java senior) relit lui-même les parties sensibles : sécurité, règles de pointage, migrations. Le reste repose sur les relecteurs automatiques |
| 2026-12-17 | Version d'Android de la borne | 7.1.2 : le certificat Let's Encrypt est accepté. Le risque d'un changement de chaîne reste suivi |
| 2026-12-17 | Wi-Fi non accessible à tous | GPS en secours ; des `A_VERIFIER` acceptés au début ; mesure pendant le pilote |
| 2026-12-17 | Maquettes ou spécifications ? | Les spécifications font foi (écarts listés dans `docs/maquettes/README.md`) |
| 2026-12-17 | Notifications | Aucune en V1 |
| 2026-12-17 | Gestion des bornes | ADMIN uniquement ; le RH consulte leur état |
| 2026-12-17 | Téléchargement de l'état par la compta | Seulement s'il a été transmis |
| 2026-12-17 | Durée du QR | Fixe à 20 s en V1, retirée des paramètres |
| 2026-12-17 | « Code n° » sur la borne | Supprimé |
| 2026-12-17 | Noms sur la borne | Aucun : initiales et heure seulement (« M.D. · Pointage reçu — 08:12 ») |
| 2026-12-17 | Adresses IP | Données personnelles listées ; conservées 12 mois, comme le GPS ; jamais dans l'API externe |
| 2026-12-17 | Coordonnées et plages d'IP | Portées par le site, avec historique : une seule source |
| 2026-12-17 | Arrivée oubliée | Premier pointage après 12:00 (paramètre) → « arrivée ou départ ? » ; « départ » → arrivée manquante, `A_VERIFIER` |
| 2026-12-17 | Jour férié annoncé tard | Le RH ou l'ADMIN peut le déclarer avec effet immédiat (exception tracée) |
| 2026-12-17 | Granularité des absences | Journée ou demi-journée (matin / après-midi) ; pas à l'heure en V1 |
| 2026-12-17 | Mois déjà transmis | Réouverture par le RH avec motif, tracée, nouvelle version de l'export |
| 2026-12-17 | Absence saisie par erreur | Statut `ANNULE` avec motif, jamais supprimée |
| 2026-12-17 | Journée mixte (arrivée à la borne, départ à l'extérieur) | « Présent » |
| 2026-12-17 | Session de l'agent | 30 jours pour consulter ; empreinte ou PIN seulement pour pointer |
| 2026-12-17 | Agents partis | Désactivés au départ, anonymisés automatiquement 5 ans après |
| 2026-12-17 | API externe | Jamais d'IP ni de GPS |
| 2026-12-17 | PIN faux répétés | Blocage progressif, puis révocation après 10 échecs ; le RH réactive |
| 2026-12-17 | IP derrière Caddy | Seul l'en-tête posé par Caddy fait foi ; IPv6 gérée |
| 2026-12-17 | Un téléphone pour plusieurs agents ? (Q27) | Non : un téléphone = un seul agent. Activation ou pointage depuis un appareil déjà lié à un autre agent → signalé « appareil partagé », pointage `A_VERIFIER` |
