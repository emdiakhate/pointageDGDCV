# 04 · Sécurité : menaces et exigences

Référentiel : **OWASP ASVS niveau 2**, adapté. Chaque exigence `SEC-…` doit avoir au moins un test ou un contrôle automatique.

## 1. Ce que l'on protège

| Bien | Pourquoi c'est sensible |
|---|---|
| Intégrité des pointages | Base de retenues sur salaire et de sanctions |
| Identité de l'agent au pointage | Empêcher le pointage pour autrui |
| Positions GPS, adresses IP | Vie privée, sécurité des personnes ; l'IP prouve la présence au bureau |
| Comptes RH, DG, Compta, Admin | Peuvent modifier des statuts, exporter des données |
| Journal d'audit | Preuve en cas de contestation |
| Secrets des bornes, clés d'API | Permettent de fabriquer des codes ou d'extraire des données |

## 2. Analyse des menaces (STRIDE)

| # | Menace | Exemple concret | Parades | Exigences |
|---|---|---|---|---|
| M1 | Usurpation | Un agent pointe pour un collègue avec le téléphone de celui-ci | Empreinte obligatoire (vérification de l'utilisateur) ; un seul appareil par agent | SEC-AUT-01, 02 |
| M2 | Usurpation | Photo du QR envoyée par WhatsApp à un agent encore chez lui | Code valable 40 s maximum ; contrôle de présence (IP du site ou GPS) sinon `A_VERIFIER` | SEC-QR-01, 02 |
| M3 | Usurpation | Fausse position GPS (application de simulation) | GPS seulement en second recours ; la précision et l'IP sont enregistrées ; les cas douteux passent en vérification | SEC-QR-02 |
| M4 | Usurpation | Vol du mot de passe d'un compte RH | 2ᵉ facteur passkey obligatoire ; blocage après échecs ; sessions courtes | SEC-ADM-01 à 03 |
| M5 | Altération | Un administrateur modifie l'heure d'un pointage en base | Droits SQL restreints, déclencheur anti-modification, journal chaîné vérifié chaque nuit | SEC-INT-01 à 03 |
| M6 | Altération | L'heure du téléphone ou de la borne est trafiquée | Heure toujours prise sur le serveur | SEC-INT-04 |
| M7 | Répudiation | « Je n'ai jamais validé ce pointage » (RH) | Chaque décision : auteur, heure, motif, dans le journal chaîné | SEC-AUD-01 |
| M8 | Divulgation | Un DG ou la compta voit des positions GPS ou des adresses IP ; un visiteur lit les noms sur la borne | Positions et IP réservées à RH et ADMIN, absentes des exports et de l'API ; initiales seulement sur la borne | SEC-DON-01, 04 |
| M9 | Divulgation | Fuite par les journaux applicatifs | Aucune donnée sensible dans les logs | SEC-DON-02 |
| M10 | Divulgation | Injection SQL, XSS | Requêtes paramétrées, échappement React, CSP | SEC-WEB-01 à 03 |
| M11 | Déni de service | Rafale de tentatives sur l'activation ou le PIN | Limitation des tentatives par matricule et par IP | SEC-AUT-03 |
| M12 | Élévation de privilège | Un agent appelle une route admin ; un DG appelle « valider » | Contrôle des rôles côté serveur sur chaque route et chaque service | SEC-ACC-01, 02 |
| M13 | Compromission | Dépendance vulnérable, secret commité | Dependabot, détection de secrets | SEC-CHA-01 à 03 |
| M14 | Compromission | Vol de la tablette de la borne, ou lien d'installation détourné | Secret de borne révocable ; nouveau secret à chaque installation ; lien à usage unique ; la borne ne contient aucune donnée personnelle | SEC-QR-03 |
| M15 | Usurpation | Un téléphone envoie un faux en-tête d'adresse IP pour paraître au bureau ; une plage d'IP trop large valide tout le monde | Seul l'en-tête posé par Caddy (adresse exacte) fait foi ; port de l'application non publié ; largeur des plages limitée | SEC-QR-04, 05 |
| M16 | Usurpation (interne) | Un RH génère un code d'activation au nom d'un agent qui a un téléphone actif, active son propre téléphone et pointe pour lui | Le RH ne génère un code que pour un agent sans appareil actif ; sinon ADMIN, journalisé | SEC-AUT-07 |
| M17 | Usurpation | Une empreinte vérifiée pour consulter, ou un type « arrivée » envoyé par le téléphone, est réutilisé pour pointer | Défi lié à son usage ; complément (type, motif) gardé côté serveur, à usage unique | SEC-AUT-06, 08 |

## 3. Exigences

**Authentification**
- SEC-AUT-01 Passkeys agents : `userVerification = required`, clé découvrable, vérification de l'origine, du `rpId` et du compteur ; une passkey révoquée est refusée.
- SEC-AUT-02 Un seul appareil actif par agent ; une réactivation révoque le précédent.
- SEC-AUT-03 5 échecs (code d'activation, mot de passe admin, code de récupération) → blocage 15 min ; limitation par IP en plus (par préfixe `/64` en IPv6). PIN : blocage progressif puis révocation du jeton après 10 échecs consécutifs (RG-CTL-02), y compris les PIN saisis pour consulter ; le RH réactive.
- SEC-AUT-04 Codes d'activation, PIN, mots de passe, jetons : stockés uniquement sous forme de hash (Argon2id ou BCrypt).
- SEC-AUT-05 Défis WebAuthn à usage unique, expirant en 2 minutes.
- SEC-AUT-06 La session de consultation de l'agent (30 jours, EF-ACC-05) ne donne accès qu'en lecture à ses propres données ; elle ne suffit jamais pour pointer ; un défi WebAuthn vérifié pour consulter est refusé au pointage ; nouvel identifiant de session à chaque vérification ; cookie distinct de la session d'administration ; invalidée à la révocation de l'appareil, à la réinitialisation d'accès et à la désactivation.
- SEC-AUT-07 Le RH ne génère un code d'activation que pour un agent sans appareil actif ; pour un agent qui en a un, seul l'ADMIN le peut (réinitialisation d'accès). Chaque génération et chaque activation sont journalisées, et l'ADMIN dispose d'une vue des activations récentes (qui a généré le code, quand, depuis quel appareil) pour repérer une activation anormale.
- SEC-AUT-08 Le complément d'un pointage (« arrivée ou départ ? », motif de départ) est gardé côté serveur, lié à la vérification déjà faite, valable 2 min *(décidé, Q20)*, utilisable une seule fois ; aucun type envoyé par le téléphone n'est accepté sans question posée par le serveur.
- SEC-AUT-09 Un même navigateur ne porte qu'un seul agent *(décidé le 2026-12-17, Q27)* : l'activation d'un second agent y est refusée ; un pointage venant d'un navigateur lié à un autre agent (« appareil partagé »), ou sans identifiant d'appareil connu (« appareil non reconnu »), est signalé au RH et passe en `A_VERIFIER`, même pour un pointage extérieur, et n'est jamais validé automatiquement (EF-ACT-07, détails *décidés, Q28*).

**Comptes d'administration**
- SEC-ADM-01 Mot de passe de 12 caractères minimum, vérifié contre une liste de mots de passe courants.
- SEC-ADM-02 Passkey obligatoire en 2ᵉ facteur (MFA Spring Security 7) ; codes de récupération à usage unique, stockés hachés, utilisables seulement après le mot de passe (jamais à sa place), échecs comptés, chaque usage journalisé, nouvelle passkey exigée ensuite.
- SEC-ADM-03 Session admin : 8 h maximum, 30 min d'inactivité ; déconnexion à la fermeture.

**Contrôle d'accès**
- SEC-ACC-01 Refus par défaut : toute route non déclarée est interdite.
- SEC-ACC-02 Contrôle des rôles côté serveur (`@PreAuthorize` sur les services + règles d'URL), testé pour chaque rôle (matrice EF-DRT-01).
- SEC-ACC-03 Un agent ne voit que ses propres données.

**Code QR et présence**
- SEC-QR-01 Fenêtre de 20 s, acceptation de la courante et de la précédente seulement ; comparaison à temps constant.
- SEC-QR-02 Contrôle de présence (IP dans une plage du site, ou GPS dans le rayon du site avec précision ≤ 100 m) ; sinon `A_VERIFIER`. Plages et coordonnées lues uniquement sur le site (version du jour).
- SEC-QR-03 Secret de borne chiffré en base, révocable, renouvelable ; lien d'installation à usage unique (consommé en une seule opération en base), à durée limitée, jeton d'au moins 128 bits stocké seulement haché ; chaque installation crée un nouveau secret et est journalisée. Le flux de la borne est authentifié par un code distinct de celui du QR.
- SEC-QR-04 Adresse IP réelle : seul l'en-tête posé par Caddy est pris en compte, et seulement s'il vient de l'adresse exacte du conteneur Caddy (jamais une plage, jamais la liste par défaut) ; le port de l'application n'est pas publié ; un en-tête envoyé par le client, à travers Caddy ou directement, est ignoré. IPv4 et IPv6 gérées de bout en bout (comparaison à des plages CIDR ; adresse IPv6 réelle vérifiée en recette).
- SEC-QR-05 Plages d'IP d'un site : `/32` en IPv4 par défaut (une adresse publique de bureau est souvent unique) ; une plage plus large exige un motif ; jamais plus large que `/24` en IPv4 et `/48` en IPv6 ; jamais de plage privée si le serveur est hébergé hors du réseau du bureau *(décidé, Q26)*. Les plages et coordonnées sont versionnées, jamais modifiées sur place.

**Intégrité**
- SEC-INT-01 Pas de `DELETE` pour l'utilisateur de l'application sur `pointage`, `decision`, `absence`, `etat_mensuel`, `etat_mensuel_version`, `reouverture_etat`, `jour_ferie`, `site_version`, `parametres`, `agent`, `compte_admin`, `journal_audit`, `journal_audit_ip` ; pas d'`UPDATE` sur les tables en ajout seul (`journal_audit`, `decision`, `reouverture_etat`, `site_version`, `parametres`). Liste exacte : 03-ARCHITECTURE §4.
- SEC-INT-02 Déclencheurs SQL interdisant la modification des faits : d'un pointage (seuls le statut change, et les coordonnées, la précision, la distance, l'IP et le navigateur peuvent seulement passer à `NULL`, une fois dépassée la durée de conservation en vigueur, 12 mois au plus) ; d'une absence (seule l'annulation, une fois) ; d'une version d'état mensuel transmise (rien) ; d'un jour férié (seul le retrait, une fois).
- SEC-INT-03 Journal d'audit chaîné (hash SHA-256 de l'entrée précédente) ; vérification nocturne avec alerte.
- SEC-INT-04 Heure exclusivement fournie par le `Clock` du serveur.

**Audit**
- SEC-AUD-01 Journal pour : connexions admin (réussies et échouées), activations, réinitialisations, révocations et réactivations de PIN, pointages, décisions, ajouts manuels, absences et leurs annulations, changements de paramètres et de sites, jours fériés à effet immédiat (déclaration, retrait), générations de codes d'activation, usages de codes de récupération, réouvertures de mois, exports, appels d'API, installations et désactivations de bornes, modifications de comptes.

**Données**
- SEC-DON-01 Positions GPS (et précision, distance), adresses IP et navigateur visibles par RH et ADMIN seulement ; jamais dans l'API externe, dans l'espace agent, ni dans **aucun** export (CSV, Excel, toutes versions). Aucune position enregistrée quand l'IP est dans une plage du site (sauf pointage extérieur, où elle est obligatoire, EF-EXT-02).
- SEC-DON-02 Les logs ne contiennent ni code, ni PIN, ni jeton, ni mot de passe, ni cookie, ni position, ni navigateur ; les journaux techniques (avec IP) sont supprimés après 30 jours *(décidé, Q23)*.
- SEC-DON-03 Application automatique des durées de conservation (RG-CON), y compris l'anonymisation des agents et des comptes partis.
- SEC-DON-04 La borne n'affiche et ne reçoit aucun nom : initiales et heure seulement ; aucun code en clair.
- SEC-DON-05 Les événements entre modules (`event_publication`) ne contiennent que des identifiants, jamais d'IP, de position ni de nom.
- SEC-DON-06 Le champ `details` du journal d'audit ne contient que des identifiants et des valeurs métier : jamais d'IP (table séparée), de position, de navigateur, de nom ni d'e-mail. Seule exception : le navigateur de la tablette lors de l'installation d'une borne (ce n'est pas une donnée d'agent).

**Web**
- SEC-WEB-01 Requêtes paramétrées uniquement (JPA, `JdbcClient` avec paramètres).
- SEC-WEB-02 En-têtes : CSP sans `unsafe-inline` pour les scripts, HSTS, `X-Content-Type-Options`, `Referrer-Policy`, `Permissions-Policy`, `frame-ancestors 'none'`.
- SEC-WEB-03 CSRF actif pour toutes les requêtes qui modifient des données.
- SEC-WEB-04 Messages d'erreur génériques côté client ; détail uniquement dans les logs serveur (sans donnée sensible).

**Chaîne de production**
- SEC-CHA-01 Dependabot (Maven, npm, Docker, GitHub Actions). La revue des dépendances sur chaque demande de fusion est retirée (graphe des dépendances non activé sur le dépôt ; retrait décidé par le propriétaire le 2026-12-17).
- SEC-CHA-02 Détection de secrets (gitleaks) en intégration continue.
- SEC-CHA-03 Analyse statique CodeQL activée sur le dépôt.
- SEC-CHA-04 Scan dynamique OWASP ZAP (baseline) sur l'environnement de prototype avant le pilote, puis avant la production.
- SEC-CHA-05 Image Docker minimale, utilisateur non root, sans outils de compilation.
