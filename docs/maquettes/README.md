# Maquettes validées

Captures des écrans validés (prototype interactif : canevas « Badge Pro · Maquettes pointage DGCV »). Les noms, chiffres et adresses sont fictifs.

| Fichier | Écran | Exigences |
|---|---|---|
| 01-borne-totem.png | La borne du hall avec l'application | EF-BOR-01 |
| 02-borne-ecran.png | Écran de la borne : QR, compte à rebours, derniers pointages | EF-BOR-01, 02 |
| 10 à 13 | Activation : matricule et code, explication, empreinte, terminé | EF-ACT-01 à 04 |
| 20-accueil-avant-pointage.png | Accueil de l'agent avant pointage | EF-ACC-01, 02 |
| 21-scan-qr.png | Scan du QR | EF-PTG-01 |
| 22-confirmation-empreinte.png | Demande d'empreinte | EF-PTG-03 |
| 23-arrivee-enregistree.png | Confirmation d'arrivée avec contrôles | EF-PTG-05 |
| 24-accueil-present.png | Accueil après l'arrivée | EF-ACC-01 |
| 25-depart-enregistre.png | Confirmation de départ | EF-PTG-05 |
| 30, 31 | Pointage extérieur : formulaire, envoyé | EF-EXT-01 à 03 |
| 40-admin-presences-du-jour.png | Présences du jour | EF-ADM-02 |
| 41-admin-validations.png | Validations et corrections | EF-ADM-03 |
| 42-admin-etat-mensuel.png | État mensuel | EF-ADM-05 |
| 43-admin-parametres.png | Paramètres | EF-ADM-06 |

## Écarts entre maquettes et spécifications

**Les spécifications (`docs/02-SPECIFICATIONS.md`) font foi sur les maquettes.** Quand une maquette contredit une exigence, on code l'exigence et on garde le style de la maquette. Décision du propriétaire du 17/12/2026.

| Maquette | Ce qu'elle montre | Ce qu'il faut faire (exigence) |
|---|---|---|
| Écrans qui affichent un retard | Retard compté depuis 08:00 (« retard de 41 min » pour 08:41) | Retard compté **depuis 08:30** : 08:41 → 11 min (RG-RET-02) |
| 02 (borne) | « Code n° 4812 » sous le QR | **Supprimé** : aucun code affiché en clair (EF-BOR-01) |
| 02 (borne) | Prénom et nom des derniers pointages, avec le type | **Aucun nom** : « M.D. · Pointage reçu — 08:12 » (initiales et heure seulement, EF-BOR-01) |
| 43 (paramètres) | « Rappel aux non-pointés » et « Alerte départ non pointé » (notifications) | **Aucune notification en V1** : ces deux champs disparaissent (01-CADRAGE §4) |
| 43 (paramètres) | « Durée de validité du QR » modifiable | **Fixe à 20 s** en V1 : le champ disparaît (RG-CTL-01) |
| 43 (paramètres) | Bloc « Bornes » dans les paramètres du RH, avec « Ajouter une borne » et « Changer la clé » | Bornes **gérées par l'ADMIN uniquement** ; le RH voit seulement leur état (en ligne, dernière activité), sans bouton (EF-ADM-07) |
| 43 (paramètres) | Adresse IP du bureau et zone GPS dans les paramètres du RH | Coordonnées, rayon et **plages d'IP** (IPv4 et IPv6) **portés par le site**, avec historique, gérés par l'ADMIN (EF-ADM-08, Q11) |
| 43 (paramètres) | Tableau « Profils et accès » : la compta télécharge l'état sans condition ; seul le RH gère les agents | La matrice **EF-DRT-01** fait foi : la compta ne télécharge l'état **que s'il est transmis** ; l'ADMIN gère aussi les agents |
| 42 (état mensuel) | « Un mois transmis ne se modifie plus » | Réouverture possible par le RH avec motif, nouvelle version de l'export (RG-COR-04) |
| 42 (état mensuel) | Absences en jours entiers | Absences par journée ou **demi-journée** (RG-ABS), colonne « Arrivées non pointées » en plus (RG-MOI) |

## Écrans sans maquette (à concevoir dans le même style)

- Profil RH : écrans « Agents » (avec absences et leur annulation) ; profil ADMIN : « Bornes », « Sites », « Comptes », « Clés d'API », « Journal d'audit ».
- Connexion admin (mot de passe + passkey, codes de récupération) : dans le même style que l'activation.
- Question « Arrivée ou départ ? » après 12:00 (RG-TYP-04) et saisie du motif d'un départ avant 16:45 (RG-DEP-03).
- Réouverture d'un mois (motif) et liste des versions de l'export.
- Déclaration ou retrait d'un jour férié avec effet immédiat (motif), dans l'espace du RH **et** dans celui de l'ADMIN.
- Rappel « aucune information médicale » sous chaque champ de texte libre (motifs, commentaire d'absence).
