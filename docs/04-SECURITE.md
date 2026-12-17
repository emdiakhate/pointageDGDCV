# 04 · Sécurité : menaces et exigences

Référentiel : **OWASP ASVS niveau 2**, adapté. Chaque exigence `SEC-…` doit avoir au moins un test ou un contrôle automatique.

## 1. Ce que l'on protège

| Bien | Pourquoi c'est sensible |
|---|---|
| Intégrité des pointages | Base de retenues sur salaire et de sanctions |
| Identité de l'agent au pointage | Empêcher le pointage pour autrui |
| Positions GPS | Vie privée, sécurité des personnes |
| Comptes RH, DG, Compta, Admin | Peuvent modifier des statuts, exporter des données |
| Journal d'audit | Preuve en cas de contestation |
| Secrets des bornes, clés d'API | Permettent de fabriquer des codes ou d'extraire des données |

## 2. Analyse des menaces (STRIDE)

| # | Menace | Exemple concret | Parades | Exigences |
|---|---|---|---|---|
| M1 | Usurpation | Un agent pointe pour un collègue avec le téléphone de celui-ci | Empreinte obligatoire (vérification de l'utilisateur) ; un seul appareil par agent | SEC-AUT-01, 02 |
| M2 | Usurpation | Photo du QR envoyée par WhatsApp à un agent encore chez lui | Code valable 40 s maximum ; contrôle de présence (IP du bureau ou GPS) sinon `A_VERIFIER` | SEC-QR-01, 02 |
| M3 | Usurpation | Fausse position GPS (application de simulation) | GPS seulement en second recours ; la précision et l'IP sont enregistrées ; les cas douteux passent en vérification | SEC-QR-02 |
| M4 | Usurpation | Vol du mot de passe d'un compte RH | 2ᵉ facteur passkey obligatoire ; blocage après échecs ; sessions courtes | SEC-ADM-01 à 03 |
| M5 | Altération | Un administrateur modifie l'heure d'un pointage en base | Droits SQL restreints, déclencheur anti-modification, journal chaîné vérifié chaque nuit | SEC-INT-01 à 03 |
| M6 | Altération | L'heure du téléphone ou de la borne est trafiquée | Heure toujours prise sur le serveur | SEC-INT-04 |
| M7 | Répudiation | « Je n'ai jamais validé ce pointage » (RH) | Chaque décision : auteur, heure, motif, dans le journal chaîné | SEC-AUD-01 |
| M8 | Divulgation | Un DG ou la compta voit des positions GPS | Positions réservées à RH et ADMIN, absentes des exports et de l'API | SEC-DON-01 |
| M9 | Divulgation | Fuite par les journaux applicatifs | Aucune donnée sensible dans les logs | SEC-DON-02 |
| M10 | Divulgation | Injection SQL, XSS | Requêtes paramétrées, échappement React, CSP | SEC-WEB-01 à 03 |
| M11 | Déni de service | Rafale de tentatives sur l'activation ou le PIN | Limitation des tentatives par matricule et par IP | SEC-AUT-03 |
| M12 | Élévation de privilège | Un agent appelle une route admin ; un DG appelle « valider » | Contrôle des rôles côté serveur sur chaque route et chaque service | SEC-ACC-01, 02 |
| M13 | Compromission | Dépendance vulnérable, secret commité | Dependabot, revue des dépendances, détection de secrets | SEC-CHA-01 à 03 |
| M14 | Compromission | Vol de la tablette de la borne | Secret de borne révocable ; la borne ne contient aucune donnée personnelle | SEC-QR-03 |

## 3. Exigences

**Authentification**
- SEC-AUT-01 Passkeys agents : `userVerification = required`, clé découvrable, vérification de l'origine, du `rpId` et du compteur ; une passkey révoquée est refusée.
- SEC-AUT-02 Un seul appareil actif par agent ; une réactivation révoque le précédent.
- SEC-AUT-03 5 échecs (code d'activation, PIN, mot de passe admin) → blocage 15 min ; limitation par IP en plus.
- SEC-AUT-04 Codes d'activation, PIN, mots de passe, jetons : stockés uniquement sous forme de hash (Argon2id ou BCrypt).
- SEC-AUT-05 Défis WebAuthn à usage unique, expirant en 2 minutes.

**Comptes d'administration**
- SEC-ADM-01 Mot de passe de 12 caractères minimum, vérifié contre une liste de mots de passe courants.
- SEC-ADM-02 Passkey obligatoire en 2ᵉ facteur (MFA Spring Security 7) ; codes de récupération à usage unique.
- SEC-ADM-03 Session admin : 8 h maximum, 30 min d'inactivité ; déconnexion à la fermeture.

**Contrôle d'accès**
- SEC-ACC-01 Refus par défaut : toute route non déclarée est interdite.
- SEC-ACC-02 Contrôle des rôles côté serveur (`@PreAuthorize` sur les services + règles d'URL), testé pour chaque rôle (matrice EF-DRT-01).
- SEC-ACC-03 Un agent ne voit que ses propres données.

**Code QR et présence**
- SEC-QR-01 Fenêtre de 20 s, acceptation de la courante et de la précédente seulement ; comparaison à temps constant.
- SEC-QR-02 Contrôle de présence (IP bureau ou GPS ≤ 150 m avec précision ≤ 100 m) ; sinon `A_VERIFIER`.
- SEC-QR-03 Secret de borne chiffré en base, révocable, renouvelable ; lien d'installation à usage unique.

**Intégrité**
- SEC-INT-01 Pas de `DELETE` sur `pointage`, `decision`, `journal_audit` pour l'utilisateur de l'application.
- SEC-INT-02 Déclencheur SQL interdisant la modification des faits d'un pointage.
- SEC-INT-03 Journal d'audit chaîné (hash SHA-256 de l'entrée précédente) ; vérification nocturne avec alerte.
- SEC-INT-04 Heure exclusivement fournie par le `Clock` du serveur.

**Audit**
- SEC-AUD-01 Journal pour : connexions admin (réussies et échouées), activations, réinitialisations, pointages, décisions, ajouts manuels, changements de paramètres, exports, appels d'API, modifications de comptes.

**Données**
- SEC-DON-01 Positions GPS visibles par RH et ADMIN seulement ; jamais dans l'API externe ni dans les exports destinés à la compta.
- SEC-DON-02 Les logs ne contiennent ni code, ni PIN, ni jeton, ni mot de passe, ni position.
- SEC-DON-03 Application automatique des durées de conservation (RG-CON).

**Web**
- SEC-WEB-01 Requêtes paramétrées uniquement (JPA, `JdbcClient` avec paramètres).
- SEC-WEB-02 En-têtes : CSP sans `unsafe-inline` pour les scripts, HSTS, `X-Content-Type-Options`, `Referrer-Policy`, `Permissions-Policy`, `frame-ancestors 'none'`.
- SEC-WEB-03 CSRF actif pour toutes les requêtes qui modifient des données.
- SEC-WEB-04 Messages d'erreur génériques côté client ; détail uniquement dans les logs serveur (sans donnée sensible).

**Chaîne de production**
- SEC-CHA-01 Dependabot (Maven, npm, Docker, GitHub Actions) ; revue des dépendances sur chaque demande de fusion.
- SEC-CHA-02 Détection de secrets (gitleaks) en intégration continue.
- SEC-CHA-03 Analyse statique CodeQL activée sur le dépôt.
- SEC-CHA-04 Scan dynamique OWASP ZAP (baseline) sur l'environnement de prototype avant le pilote, puis avant la production.
- SEC-CHA-05 Image Docker minimale, utilisateur non root, sans outils de compilation.
