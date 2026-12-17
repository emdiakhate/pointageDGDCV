# 08 · Plan de réalisation

Une tâche = une branche `tache/<id>-<nom-court>` = une demande de fusion. Cocher la tâche (`[x]`) dans la même demande de fusion.

**Définition de « terminé »** pour toute tâche :
1. Le code respecte les exigences citées ; les critères d'acceptation correspondants sont des tests qui passent.
2. `./scripts/verifier.sh` passe (format, compilation, tests, couverture, lint, types).
3. Les écrans ressemblent à leur maquette.
4. Les documents touchés sont à jour (spécifications, ADR, données personnelles si une donnée change).
5. Relecture par les sous-agents pertinents (🔒 sécurité, 🧾 règles de gestion) : **une seule fois, en fin de tâche**, via `/revue`.
6. Demande de fusion ouverte avec un résumé en français (modèle `.github/pull_request_template.md`).

Calendrier visé : **pilote opérationnel à J+30**.

**Principe (décision du 2026-12-17) : le plus simple d'abord.** Priorité absolue à un pointage qui marche de bout en bout : borne → scan → empreinte ou PIN → enregistrement → visible côté RH (phase 1). La phase 2 ajoute seulement ce qu'il faut pour le pilote. Tout le reste est documenté dans les spécifications mais attend les phases 4 et 5. Un détail non prévu par la doc : valeur la plus simple, notée dans la demande de fusion, sans nouvelle question.

---

## Phase 0 · Fondations (J1 à J3)

- [ ] **0.1** Squelette du dépôt : `backend/` Spring Boot 4.2 + Java 25 (Maven wrapper, Spotless, JaCoCo), `frontend/` React + Vite + TS strict + Tailwind, `e2e/` Playwright, `deploy/` (Dockerfile multi-étapes, compose.yaml avec PostgreSQL, Caddyfile), `scripts/verifier.sh`. L'application démarre et sert une page d'accueil.
- [ ] **0.2** Modules Spring Modulith vides (liste de 03-ARCHITECTURE §3) + `ModularityTests` + règles ArchUnit (dont l'interdiction de lire l'heure hors `Clock`).
- [ ] **0.3** 🔒 Socle de sécurité : refus par défaut, en-têtes (SEC-WEB-02), CSRF (SEC-WEB-03), gestion des erreurs génériques (SEC-WEB-04), logs JSON sans données sensibles, adresse IP réelle derrière Caddy en IPv4 et IPv6 (SEC-QR-04).
- [ ] **0.4** 🧾 Schéma **minimal du pointage** en migrations Flyway : `service`, `agent`, `site`, `site_version`, `point_pointage`, `lien_installation_borne`, `code_activation`, `passkey_agent`, `appareil_pin`, `pointage`, `decision`, `compte_admin`, `passkey_admin`, `parametres`, `jour_ferie`, `event_publication`. Droits SQL restreints, déclencheur anti-modification sur `pointage` et `decision`, jeu de données `seed`. Tests SEC-INT-01 et 02 pour ces tables. Les autres tables de 03-ARCHITECTURE §4 arrivent avec leur tâche, par de nouvelles migrations.
- [ ] **0.5** Intégration continue GitHub Actions verte (`.github/workflows/ci.yml`) ; protection de la branche `main` documentée dans le guide.
- [ ] **0.6** Bases de l'interface : polices, couleurs, composants (bouton, carte, pastille de statut, champ) conformes aux maquettes.

## Phase 1 · Le cœur : un pointage de bout en bout (J4 à J12)

- [ ] **1.1** 🔒🧾 Code QR : génération et vérification (SEC-QR-01), vecteurs RFC, chiffrement des secrets (SEC-QR-03).
- [ ] **1.2** Page de la borne `frontend/public/borne/` (EF-BOR-01, 02, 04) : ES5, QR 20 s, compte à rebours, recalage d'horloge, état hors connexion, derniers pointages en initiales, aucun code en clair. Installation par lien à usage unique (EF-BOR-03) ; en attendant l'écran de la tâche 2.4, le lien est produit par une commande d'administration. Maquette 02 (avec les écarts de `docs/maquettes/README.md`).
- [ ] **1.3** 🧾 Règles RG-TYP (dont la question « arrivée ou départ ? »), RG-RET-01 à 04, RG-DEP-01 à 03, RG-CTL (dont les paliers du PIN) en fonctions pures, avec leurs critères d'acceptation en tests. Paramètres du jeu de données en lecture seule. Sans absences, demi-journées ni jour férié à effet immédiat (phases 4 et 5).
- [ ] **1.4** 🔒 Connexion admin : mot de passe + passkey obligatoire (MFA, EF-ADM-01, SEC-ADM-01 et 03), premier compte ADMIN par variable d'environnement. Codes de récupération : tâche 4.7.
- [ ] **1.5** 🔒 Activation par passkey (EF-ACT-01 à 04, 06 ; SEC-AUT-01 à 05, 07) ; le RH génère le code d'activation depuis un écran minimal. Maquettes 10 à 13.
- [ ] **1.6** 🔒 Mode PIN (EF-ACT-05, RG-CTL-02).
- [ ] **1.7** 🔒🧾 Pointage à la borne (EF-PTG-01 à 06, SEC-AUT-08, parcours 03-ARCHITECTURE §5.2) jusqu'à l'écran de confirmation. Maquettes 21 à 23, 25.
- [ ] **1.8** Présences du jour côté RH (EF-ADM-02) : le pointage enregistré est visible par le RH. Maquette 40.
- [ ] **1.9** Tests de bout en bout des parcours 1 à 5 de 06-TESTS, chacun jusqu'à l'affichage du pointage côté RH.

## Phase 2 · Le minimum pour le pilote (J13 à J18)

- [ ] **2.1** 🔒 Matrice des droits EF-DRT-01 appliquée et testée route par route pour les routes existantes ; chaque tâche suivante teste les siennes.
- [ ] **2.2** 🧾 Agents : import CSV, fiche, codes d'activation, réactivation d'un PIN révoqué, réinitialisation d'accès, désactivation (EF-ADM-04, sans les absences).
- [ ] **2.3** 🧾 Validations : traiter les `A_VERIFIER`, refus, annulation, ajout manuel, pointage assisté (EF-ADM-03, RG-COR-01, 02). Maquette 41.
- [ ] **2.4** 🔒 Bornes et sites (ADMIN) : lien d'installation à usage unique, désactivation, régénération du secret ; état des bornes en lecture pour le RH ; sites versionnés (coordonnées, rayon, plages d'IP) (EF-BOR-03, EF-ADM-07, EF-ADM-08).
- [ ] **2.5** 🔒 Un téléphone = un seul agent (EF-ACT-07, SEC-AUT-09).
- [ ] **2.6** Tests de bout en bout des parcours 7, 8, 9, 11, 12 et 13 de 06-TESTS.

## Phase 3 · Prototype en ligne et pilote (J19 à J22, puis pilote)

- [ ] **3.1** Serveur de prototype : déploiement Docker Compose + Caddy, script `deploy/deployer.sh` avec retour arrière, sauvegarde nocturne, supervision de `/actuator/health`.
- [ ] **3.2** 🔒 Scan OWASP ZAP baseline et correction des alertes ; relecture complète par `relecteur-securite` et `gardien-donnees`.
- [ ] **3.3** Recette sur la vraie borne et 3 téléphones (`/recette 3`), avec **mesure du temps de pointage** (< 10 s, EF-PTG-07), corrections.
- [ ] **3.4** Guide d'une page pour les agents et guide RH ; session d'activation des volontaires puis du service pilote.
- [ ] **3.5** Démarrage du pilote : suivi quotidien des `A_VERIFIER` (dont la part due à l'absence de Wi-Fi), des erreurs et des retours, consignés dans `docs/recette/pilote.md`.

## Phase 4 · Compléments (pendant le pilote)

- [ ] **4.1** 🔒 Accueil agent, historique et session de consultation de 30 jours (EF-ACC-01 à 05, SEC-AUT-06), avec un ADR pour le stockage des sessions de 30 jours. Maquettes 20, 24. Lecteur QR de secours.
- [ ] **4.2** 🧾 Pointage extérieur (EF-EXT-01 à 05). Maquettes 30, 31.
- [ ] **4.3** 🧾 Absences par **journée entière** et leur annulation (RG-ABS-01 à 05, sans les demi-journées), validation automatique des missions (EF-EXT-04).
- [ ] **4.4** 🧾 Décompte mensuel RG-MOI (fonction pure, testée sur des mois réalistes avec fériés, absences, journées mixtes, arrivées manquantes, corrections), sans demi-journées.
- [ ] **4.5** 🧾 État mensuel : circuit Brouillon → Validé → Transmis, verrouillage (RG-COR-03), export Excel Synthèse + Détail (EF-ADM-05), sans réouverture. Maquette 42.
- [ ] **4.6** 🧾 Paramètres versionnés et jours fériés, dont l'effet immédiat (EF-ADM-06, RG-HOR-03). Maquette 43 (sans durée du QR ni notifications).
- [ ] **4.7** 🔒 Journal d'audit chaîné (SEC-INT-03, SEC-AUD-01), sans adresse IP pour l'instant, branché sur les événements existants ; vérification nocturne. Codes de récupération des comptes admin (SEC-ADM-02).
- [ ] **4.8** Tests de bout en bout des parcours 6, 10 (sans réouverture) et 14.

## Phase 5 · Fonctions avancées, conformité et production

- [ ] **5.1** 🧾 Absences par demi-journée (RG-ABS-01, RG-RET-05, RG-DEP-04, demi-journées de RG-MOI).
- [ ] **5.2** 🧾 Réouverture d'un mois et versions de l'export (RG-COR-04) ; fin du parcours 10.
- [ ] **5.3** 🧾 Durées de conservation automatiques : effacement des positions, IP et `user_agent` à 12 mois, anonymisation des agents et comptes partis, purge à 5 ans (RG-CON, SEC-DON-03 ; ADR pour Q18) ; IP du journal d'audit dans la table annexe `journal_audit_ip` (ADR pour Q17). **À livrer avant que les premières données du pilote aient 12 mois.**
- [ ] **5.4** 🔒 API externe v1 et clés d'API (EF-API).
- [ ] **5.5** Pièces du dossier CDP (05-DONNEES-PERSONNELLES §6) : note d'information des agents, procédure de gestion des droits, description des mesures de sécurité.
- [ ] **5.6** Production au Sénégal : installation, domaine définitif, HTTPS, sauvegardes hors site, test de restauration, supervision.
- [ ] **5.7** 🔒 Nouveau scan ZAP sur la production, relecture finale.
- [ ] **5.8** Migration des données du pilote, sessions de réactivation de tous les agents (nouveau domaine), généralisation.

## Phase 6 · Agents de terrain (après la généralisation)

- [ ] **6.1** Points de pointage `QR_FIXE` signés par site, GPS obligatoire (EF-TER).
- [ ] **6.2** Activation de masse et rattachement des agents à leurs sites ; tableaux par site ; profil CHEF.
