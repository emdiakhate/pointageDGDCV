# 08 · Plan de réalisation

Une tâche = une branche `tache/<id>-<nom-court>` = une demande de fusion. Cocher la tâche (`[x]`) dans la même demande de fusion.

**Définition de « terminé »** pour toute tâche :
1. Le code respecte les exigences citées ; les critères d'acceptation correspondants sont des tests qui passent.
2. `./scripts/verifier.sh` passe (format, compilation, tests, couverture, lint, types).
3. Les écrans ressemblent à leur maquette.
4. Les documents touchés sont à jour (spécifications, ADR, données personnelles si une donnée change).
5. Relecture par le sous-agent pertinent faite pour les tâches marquées 🔒 (sécurité) ou 🧾 (règles de gestion).
6. Demande de fusion ouverte avec un résumé en français (modèle `.github/pull_request_template.md`).

Calendrier visé : **pilote opérationnel à J+30**.

---

## Phase 0 · Fondations (J1 à J3)

- [ ] **0.1** Squelette du dépôt : `backend/` Spring Boot 4.2 + Java 25 (Maven wrapper, Spotless, JaCoCo), `frontend/` React + Vite + TS strict + Tailwind, `e2e/` Playwright, `deploy/` (Dockerfile multi-étapes, compose.yaml avec PostgreSQL, Caddyfile), `scripts/verifier.sh`. L'application démarre et sert une page d'accueil.
- [ ] **0.2** Modules Spring Modulith vides (liste de 03-ARCHITECTURE §3) + `ModularityTests` + règles ArchUnit (dont l'interdiction de lire l'heure hors `Clock`).
- [ ] **0.3** 🔒 Socle de sécurité : refus par défaut, en-têtes (SEC-WEB-02), CSRF (SEC-WEB-03), gestion des erreurs génériques (SEC-WEB-04), logs JSON sans données sensibles, adresse IP réelle derrière Caddy en IPv4 et IPv6 (SEC-QR-04).
- [ ] **0.4** 🧾 Schéma de base complet (03-ARCHITECTURE §4, y compris `site_version`, `lien_installation_borne`, `code_recuperation`, `etat_mensuel_version`, `journal_audit_ip`, `event_publication`) en migrations Flyway, droits SQL restreints, déclencheur anti-modification, jeu de données `seed`. Tests SEC-INT-01 et 02.
- [ ] **0.5** Intégration continue GitHub Actions verte (`.github/workflows/ci.yml`) ; protection de la branche `main` documentée dans le guide.
- [ ] **0.6** Bases de l'interface : polices, couleurs, composants (bouton, carte, pastille de statut, champ) conformes aux maquettes.

## Phase 1 · Le cœur : un pointage complet (J4 à J12)

- [ ] **1.1** 🔒🧾 Code QR : génération et vérification (SEC-QR-01), vecteurs RFC, chiffrement des secrets (SEC-QR-03).
- [ ] **1.2** Page de la borne `frontend/public/borne/` (EF-BOR-01 à 04) : ES5, installation par lien à usage unique, QR 20 s, compte à rebours, recalage d'horloge, état hors connexion, derniers pointages en initiales, aucun code en clair. Maquette 02 (avec les écarts de `docs/maquettes/README.md`).
- [ ] **1.3** 🧾 Règles RG-TYP (dont la question « arrivée ou départ ? »), RG-RET, RG-DEP, RG-CTL (dont les paliers du PIN) en fonctions pures, avec **tous** les critères d'acceptation en tests ; paramètres en vigueur (RG-PAR, lecture seule pour l'instant). Les règles reçoivent les absences en entrée (liste vide tant que la tâche 2.6 n'est pas faite).
- [ ] **1.4** 🔒 Activation par passkey (EF-ACT-01 à 04, 06, 07 ; SEC-AUT-01 à 05, 07 et 09). Maquettes 10 à 13.
- [ ] **1.5** 🔒 Mode PIN (EF-ACT-05, RG-CTL-02).
- [ ] **1.6** 🔒🧾 Pointage à la borne (EF-PTG-01 à 06, SEC-AUT-08, SEC-AUT-09, parcours 03-ARCHITECTURE §5.2). Maquettes 21 à 23, 25.
- [ ] **1.7** 🔒 Accueil agent, historique et session de consultation de 30 jours (EF-ACC-01 à 05, SEC-AUT-06), avec un ADR pour le stockage des sessions de 30 jours. Maquettes 20, 24. Lecteur QR de secours.
- [ ] **1.8** 🔒 Journal d'audit chaîné (SEC-INT-03, SEC-AUD-01) branché sur les événements existants ; vérification nocturne.
- [ ] **1.9** Tests de bout en bout des parcours 1 à 5 de 06-TESTS.

## Phase 2 · Administration et validations (J13 à J18)

- [ ] **2.1** 🔒 Comptes admin : mot de passe + passkey obligatoire (MFA, EF-ADM-01, SEC-ADM-01 à 03), codes de récupération, création du premier compte ADMIN par variable d'environnement.
- [ ] **2.2** 🔒 Matrice des droits EF-DRT-01 appliquée et testée route par route.
- [ ] **2.3** Présences du jour (EF-ADM-02). Maquette 40.
- [ ] **2.4** 🧾 Pointage extérieur (EF-EXT-01 à 05). Maquettes 30, 31.
- [ ] **2.5** 🧾 Validations, refus, annulation, ajout manuel, pointage assisté (EF-ADM-03, RG-COR-01, 02). Maquette 41.
- [ ] **2.6** 🧾 Agents : import CSV, fiche, codes d'activation, réactivation d'un PIN révoqué, réinitialisation d'accès, désactivation, absences par journée ou demi-journée et leur annulation (EF-ADM-04, RG-ABS).
- [ ] **2.7** 🔒 Bornes et sites (ADMIN) : installation par lien à usage unique, désactivation, régénération du secret ; état des bornes en lecture pour le RH ; sites versionnés (coordonnées, rayon, plages d'IP) (EF-BOR-03, EF-ADM-07, EF-ADM-08).
- [ ] **2.8** Tests de bout en bout des parcours 6 à 9, 11, 12 et 13 de 06-TESTS.

## Phase 3 · Prototype en ligne et pilote (J19 à J22, puis pilote)

- [ ] **3.1** Serveur de prototype : déploiement Docker Compose + Caddy, script `deploy/deployer.sh` avec retour arrière, sauvegarde nocturne, supervision de `/actuator/health`.
- [ ] **3.2** 🔒 Scan OWASP ZAP baseline et correction des alertes ; relecture complète par `relecteur-securite` et `gardien-donnees`.
- [ ] **3.3** Recette sur la vraie borne et 3 téléphones (`/recette 3`), avec **mesure du temps de pointage** (< 10 s, EF-PTG-07), corrections.
- [ ] **3.4** Guide d'une page pour les agents et guide RH ; session d'activation des volontaires puis du service pilote.
- [ ] **3.5** Démarrage du pilote : suivi quotidien des `A_VERIFIER` (dont la part due à l'absence de Wi-Fi), des erreurs et des retours, consignés dans `docs/recette/pilote.md`.

## Phase 4 · État mensuel et paramètres (pendant le pilote)

- [ ] **4.1** 🧾 Décompte mensuel RG-MOI (fonction pure, testée sur des mois réalistes avec fériés, absences en journée et demi-journée, journées mixtes, arrivées manquantes, corrections).
- [ ] **4.2** 🧾 État mensuel : circuit Brouillon → Validé → Transmis, verrouillage (RG-COR-03), réouverture avec motif et versions de l'export (RG-COR-04), export Excel Synthèse + Détail (EF-ADM-05). Maquette 42.
- [ ] **4.3** 🧾 Paramètres versionnés et jours fériés, dont l'effet immédiat (EF-ADM-06, RG-HOR-03). Maquette 43 (sans durée du QR ni notifications).
- [ ] **4.4** 🧾 Durées de conservation automatiques : effacement des positions, IP et `user_agent` à 12 mois, anonymisation des agents et comptes partis, purge à 5 ans (RG-CON, SEC-DON-03 ; ADR pour Q18).
- [ ] **4.5** 🔒 API externe v1 et clés d'API (EF-API).
- [ ] **4.6** Tests de bout en bout des parcours 10 et 14.

## Phase 5 · Conformité et production

- [ ] **5.1** Pièces du dossier CDP (05-DONNEES-PERSONNELLES §6) : note d'information des agents, procédure de gestion des droits, description des mesures de sécurité.
- [ ] **5.2** Production au Sénégal : installation, domaine définitif, HTTPS, sauvegardes hors site, test de restauration, supervision.
- [ ] **5.3** 🔒 Nouveau scan ZAP sur la production, relecture finale.
- [ ] **5.4** Migration des données du pilote, sessions de réactivation de tous les agents (nouveau domaine), généralisation.

## Phase 6 · Agents de terrain (après la généralisation)

- [ ] **6.1** Points de pointage `QR_FIXE` signés par site, GPS obligatoire (EF-TER).
- [ ] **6.2** Activation de masse et rattachement des agents à leurs sites ; tableaux par site ; profil CHEF.
