# 03 · Architecture technique

Les raisons de chaque grand choix sont dans `docs/adr/`. Ce document décrit le « quoi » ; les ADR expliquent le « pourquoi ».

## 1. Vue d'ensemble

```
 Borne du hall (Android 7.1.2)   Téléphone de l'agent          PC du RH / DG / Compta
 page statique ES5 : QR          application web (PWA)         espace d'administration
            \                          |                          /
             \________________ HTTPS (Caddy) ____________________/
                                       |
                    Badge Pro : une seule application Spring Boot
                    (API REST + écrans React compilés + page borne)
                                       |
                                  PostgreSQL
```

Un seul livrable : **une image Docker** qui contient le serveur Java et les écrans déjà compilés. Elle tourne à l'identique en local, sur le serveur de prototype et sur le serveur de production au Sénégal (ADR-0001, ADR-0005).

## 2. Stack

| Couche | Choix | Version |
|---|---|---|
| Langage serveur | Java | 25 (LTS) |
| Framework | Spring Boot | 4.2.x (4.2.1 au démarrage) |
| Sécurité | Spring Security (WebAuthn/passkeys, MFA) | 7.2.x (aligné par Boot) |
| Architecture modulaire | Spring Modulith | 2.2.x |
| Persistance | Spring Data JPA + PostgreSQL | PostgreSQL 18 (ADR-0009) |
| Migrations | Flyway | aligné par Boot |
| Validation | Jakarta Bean Validation | |
| Excel | Apache POI | |
| Limitation des tentatives | Bucket4j | |
| Doc de l'API | springdoc-openapi | |
| Supervision | Actuator + Micrometer, logs JSON | |
| Build | Maven (wrapper `./mvnw`), Spotless + google-java-format (format), JaCoCo (couverture) | Maven 3.10, google-java-format 2.0, JaCoCo 0.8.16 |
| Tests serveur | JUnit 5, AssertJ, Testcontainers (PostgreSQL), Spring Modulith Test, ArchUnit | |
| Écrans | React 19, TypeScript strict, Vite, Tailwind CSS 4 ; lint ESLint + typescript-eslint, format Prettier | React 19.3, TypeScript 6.0 (pas 7 : ADR-0009), Vite 8, Tailwind 4.3, Node 26 |
| Données côté écrans | TanStack Query, React Router, react-hook-form + zod | |
| Passkeys côté navigateur | `@simplewebauthn/browser` (format JSON standard WebAuthn) | |
| QR de secours | `html5-qrcode` ; carte : Leaflet + OpenStreetMap | |
| Tests écrans | Vitest + Testing Library (jsdom) ; bout en bout : Playwright | Vitest 5, Playwright 1.66 |
| Borne | HTML + JavaScript ES5 sans build ; `qrcode-generator` et `jsSHA` copiés localement | |
| Conteneurs | Docker (multi-étapes), Docker Compose, Caddy (HTTPS automatique) | Caddy 2 |

**Règle** : aucune autre dépendance sans ADR. Vérifier les versions exactes et les API avec le serveur MCP Context7 : Spring Security 7 a changé la configuration des passkeys et ajouté le MFA.

**Versions** : les versions du tableau sont des cibles. À la tâche 0.1 (et à chaque montée de version), on retient la **dernière version stable compatible** de chaque composant. Si elle diffère de ce tableau (autre version majeure ou mineure), on écrit un ADR et on met ce tableau à jour dans la même demande de fusion.

## 3. Organisation du dépôt

```
backend/                       application Spring Boot (Maven)
  src/main/java/sn/dgcv/badgepro/
    BadgeProApplication.java
    commun/                    noyau partagé : Horloge, erreurs, types (Matricule…), sécurité de base
    agents/                    agents, services, sites, import CSV
    enrolement/                codes d'activation, passkeys agents, appareils PIN
    bornes/                    bornes, points de pointage, code QR (TOTP), flux
    pointage/                  pointages, règles RG-TYP / RG-RET / RG-DEP / RG-CTL, parcours borne et extérieur
    validation/                décisions, corrections, absences
    etats/                     décompte mensuel RG-MOI, circuit de validation, export Excel
    parametres/                paramètres versionnés, jours fériés
    administration/            comptes admin, rôles, MFA
    audit/                     journal d'audit chaîné
    apiexterne/                API v1 en lecture, clés d'API
  src/main/resources/db/migration/   migrations Flyway V001__…sql
  src/test/java/…              tests unitaires, de module, d'intégration
frontend/                      React (agent + admin), compilé dans l'image
  src/agent/  src/admin/  src/commun/
  public/borne/                page de la borne (ES5, pas de build)
e2e/                           tests Playwright
deploy/                        Dockerfile, compose.yaml, Caddyfile, scripts de sauvegarde
docs/                          cette documentation
```

Chaque package de premier niveau est un **module Spring Modulith** : il n'expose que ses classes publiques de niveau racine ; les autres modules n'accèdent jamais à ses sous-packages `internal`. Les échanges entre modules passent par des appels d'interface ou des **événements** (ex. `PointageEnregistre` → `audit`). Un test `ModularityTests` vérifie ces règles à chaque build.

## 4. Modèle de données

Toutes les tables : clé `id uuid`, `cree_le timestamptz`. Heures en `timestamptz` (UTC en base, affichage `Africa/Dakar`). Exception : `event_publication`, dont le schéma est imposé par Spring Modulith.

| Table | Colonnes principales |
|---|---|
| `service` | nom |
| `site` | nom, type (`SIEGE`, `TERRAIN`), actif |
| `site_version` | site_id, latitude, longitude, rayon_m, plages_ip (`cidr[]`, IPv4 et IPv6), applicable_le, cree_par. **Seule source** des coordonnées et des plages d'IP ; une ligne par modification (historique), la version en vigueur un jour donné est la plus récente dont `applicable_le` ≤ ce jour |
| `agent` | matricule (unique), nom, prenom, service_id, site_id, actif, desactive_le, anonymise_le, webauthn_user_id (unique), tentatives_echouees, bloque_jusqu_a (échecs du code d'activation) |
| `code_activation` | agent_id, code_hash, expire_le, utilise_le, cree_par |
| `passkey_agent` | credential_id (unique), agent_id, appareil_id_hash, cle_publique, compteur, transports, sauvegardee, derniere_utilisation, revoquee_le |
| `appareil_pin` | agent_id, appareil_id_hash, pin_hash, jeton_hash, echecs_consecutifs, bloque_jusqu_a, revoque_le, motif_revocation (`REACTIVATION`, `ECHECS_PIN`, `REINITIALISATION`) |
| `point_pointage` | site_id, nom, type (`BORNE_DYNAMIQUE`, `QR_FIXE`), secret_chiffre, actif, derniere_activite |
| `lien_installation_borne` | point_pointage_id, jeton_hash, expire_le, utilise_le, cree_par (lien à usage unique, EF-BOR-03) |
| `pointage` | agent_id, jour, type (`ARRIVEE`,`DEPART`), horodatage (serveur), source (`BORNE`,`EXTERIEUR`,`MANUEL`), methode (`PASSKEY`,`PIN`,`MANUEL`), point_pointage_id, site_version_id, qr_valide, ip, ip_site, latitude, longitude, precision_m, distance_m, presence_prouvee, motif_ext, lieu, objet, ecart_min, retard_min, depart_anticipe, motif_depart, appareil_partage, appareil_non_reconnu (EF-ACT-07), type_demande (l'agent a répondu à « arrivée ou départ ? », RG-TYP-04), arrivee_manquante, statut, saisi_par, motif_saisie, user_agent |
| `decision` | pointage_id, auteur_type (`UTILISATEUR`,`SYSTEME`), auteur_id (vide si `SYSTEME`), absence_id (référence de l'absence « Mission » pour une validation automatique, EF-EXT-04 ; sert aussi à lister les pointages à revoir quand elle est annulée, RG-ABS-05), action (`VALIDER`,`REFUSER`,`ANNULER`), motif. Contrainte : `auteur_type = SYSTEME` ⇔ `auteur_id` vide et `absence_id` renseigné |
| `absence` | agent_id, du, au, periode (`JOURNEE`, `MATIN`, `APRES_MIDI` ; demi-journée seulement si du = au), type (`CONGE`,`MISSION`,`PERMISSION`,`AUTRE`), commentaire, saisie_par, statut (`ACTIVE`,`ANNULE`), annulee_par, annulee_le, motif_annulation |
| `compte_admin` | email (unique), nom, role, service_id, mot_de_passe_hash, actif, desactive_le, anonymise_le, agent_id, tentatives_echouees, bloque_jusqu_a |
| `code_recuperation` | compte_admin_id, code_hash, utilise_le (codes à usage unique, SEC-ADM-02) |
| `passkey_admin` | (tables Spring Security WebAuthn pour les comptes admin) |
| `parametres` | valeurs jsonb (validé par un record Java), applicable_le, cree_par |
| `jour_ferie` | jour, libelle, effet_immediat, motif (obligatoire si effet immédiat), cree_par, retire_le, retire_par, motif_retrait (un retrait ou un déplacement ne supprime rien : la ligne est marquée retirée, et un déplacement crée une nouvelle ligne ; Q21). Un seul jour férié actif par date |
| `etat_mensuel` | mois (`AAAA-MM`, unique), statut (`BROUILLON`,`VALIDE`,`TRANSMIS`,`EN_REVISION`), version_courante |
| `etat_mensuel_version` | etat_mensuel_id, version, valide_par, valide_le, transmis_par, transmis_le, fichier (export Excel figé), fichier_sha256. Ligne **figée** dès la transmission (jamais modifiée ni supprimée) |
| `reouverture_etat` | etat_mensuel_id, version_rouverte, motif, auteur_id, rouvert_le (RG-COR-04) |
| `cle_api` | nom, prefixe, cle_hash, actif, derniere_utilisation |
| `journal_audit` | sequence (bigserial), acteur_type, acteur_id, action, cible_type, cible_id, details jsonb, hash_precedent, hash. `details` ne contient **que des identifiants et des valeurs métier** : jamais d'IP, de position, de navigateur, de nom ni d'e-mail (sinon ces données ne pourraient plus être effacées ni anonymisées) |
| `journal_audit_ip` | journal_audit_id, ip : adresse IP d'une entrée du journal, **hors de la chaîne** pour pouvoir l'effacer après 12 mois sans casser la chaîne *(décidé, Q17 : ADR à la tâche 5.3 ; option à étudier : mettre dans la chaîne une empreinte de l'IP avec un sel propre à l'entrée, effacés ensemble à 12 mois)* |
| `event_publication` | table technique de Spring Modulith (registre des événements entre modules). Schéma de la version de Spring Modulith retenue, créé par une migration Flyway (pas par la bibliothèque). Les événements ne contiennent **aucune** donnée personnelle sensible (ni IP, ni position, ni nom) : seulement des identifiants. Les publications terminées sont purgées après 7 jours, celles en échec signalées à l'ADMIN |

**Protections dans la base même** (migrations Flyway) :
- L'utilisateur de l'application n'a **pas** le droit `DELETE` sur `pointage`, `decision`, `absence`, `etat_mensuel`, `etat_mensuel_version`, `reouverture_etat`, `jour_ferie`, `site_version`, `parametres`, `agent`, `compte_admin`, `journal_audit`, `journal_audit_ip`, et pas `UPDATE` sur `journal_audit`, `decision`, `reouverture_etat`, `site_version`, `parametres` (tables en ajout seul).
- Un déclencheur interdit la modification des colonnes de faits de `pointage` (agent, horodatage, contrôles) : seul `statut` peut changer, et `latitude`, `longitude`, `precision_m`, `distance_m`, `ip`, `user_agent` peuvent seulement **passer à `NULL`**, et seulement pour un pointage plus ancien que la durée de conservation en vigueur (12 mois au plus ; tâche de conservation). Ce déclencheur lit l'heure de la base (pas le `Clock`) ; ses tests insèrent des pointages anciens. Même règle pour `journal_audit_ip.ip`.
- Des déclencheurs limitent aussi : sur `absence`, seules les colonnes d'annulation changent, une seule fois ; sur `etat_mensuel_version`, rien ne change après la transmission ; sur `jour_ferie`, seules les colonnes de retrait changent, une seule fois.
- La purge des données de plus de 5 ans (RG-CON) ne passe pas par l'utilisateur de l'application *(décidé, Q18 : fonction SQL dédiée exécutée par un rôle distinct ; ADR à la tâche 5.3)*.
- Une tâche planifiée vérifie chaque nuit la chaîne du journal et alerte si un maillon est cassé.

## 5. Parcours techniques clés

### 5.1 Code de la borne (ADR-0003)
- Secret par point de pointage : 20 octets aléatoires (base32), stocké chiffré (AES-GCM, clé dans les variables d'environnement).
- Fenêtre `t = floor(epoch_secondes / 20)` ; code = HOTP-SHA1(secret, t) sur **8 chiffres** (RFC 4226/6238).
- QR : `https://<ORIGINE>/p?b=<id court du point>&t=<t>&c=<code>`.
- Vérification : point actif, `t` ∈ {courante, précédente}, comparaison à temps constant. Tests avec les vecteurs des RFC.
- La durée de 20 s est une **constante** en V1, pas un paramètre.
- Borne : installation par un lien à usage unique `https://<ORIGINE>/borne/#j=<jeton>` généré par l'ADMIN (jeton aléatoire d'au moins 128 bits, stocké seulement haché ; le fragment n'est jamais envoyé au serveur ni écrit dans ses journaux). La page lit le jeton, le retire aussitôt de l'adresse (`history.replaceState`), puis l'échange par `POST /api/borne/installer` (tentatives limitées, réponse `Cache-Control: no-store`). Le serveur :
  1. marque le lien utilisé en **une seule opération** (`UPDATE … SET utilise_le = :maintenant WHERE jeton_hash = :h AND utilise_le IS NULL AND expire_le > :maintenant RETURNING …`) : un lien ne sert jamais deux fois, même en cas d'accès simultanés ;
  2. **crée un nouveau secret** pour le point de pointage (l'ancien cesse aussitôt de fonctionner : un lien détourné ou une tablette volée se voient tout de suite, la vraie borne s'arrête) ;
  3. journalise l'installation (heure, IP, navigateur), visible par l'ADMIN.
  Le secret est mémorisé dans `localStorage`. Recalage de l'horloge via `GET /api/borne/heure`.
- Flux des derniers pointages via `GET /api/borne/flux`, authentifié par un code **distinct** de celui du QR (`HMAC(secret, "flux" ‖ t)`, mêmes fenêtres acceptées et comparaison à temps constant que SEC-QR-01), pour qu'une photo du QR ne permette pas de lire le flux. La réponse ne contient que les **initiales** et l'heure (« M.D. », 08:12) : ni nom, ni prénom, ni matricule, ni type. Aucun code n'est affiché en clair sur la borne.

### 5.2 Pointage à la borne
1. `POST /api/pointage/preparer` `{b, t, c}` → vérifie le code (RG-CTL-01) ; renvoie les options WebAuthn (défi aléatoire à usage unique, lié en session au code scanné, valable 2 min) ou indique le mode PIN.
2. Le navigateur appelle `navigator.credentials.get` (`userVerification: "required"`, clé découvrable).
   `preparer` indique aussi si une position est nécessaire (IP hors des plages du site, RG-CTL-03) : le téléphone ne la demande que dans ce cas.
3. `POST /api/pointage/confirmer` `{assertion | pin, position?}` → vérifie l'assertion avec les opérations « relying party » de Spring Security (compteur, origine, `rpId`, vérification de l'utilisateur), compare l'identifiant d'appareil (cookie, haché) au lien de l'agent (EF-ACT-07 : « appareil partagé » ou « non reconnu »), applique RG-TYP, RG-RET, RG-DEP, RG-CTL, enregistre, publie `PointageEnregistre`, renvoie la confirmation. Une position reçue alors que l'IP est dans une plage du site est ignorée et n'est pas enregistrée.
4. **Complément demandé à l'agent** : question « arrivée ou départ ? » (RG-TYP-04) ou motif d'un départ avant 16:45 (RG-DEP-03). À l'étape 3, le serveur n'enregistre rien encore. Il garde **côté serveur** (jamais dans un jeton renvoyé au téléphone), en session et pendant 2 minutes au plus *(décidé, Q20)*, le résultat de la vérification : agent, **heure serveur de la vérification** (qui fixe aussi la journée), contrôles, lié au défi WebAuthn ou au code déjà consommé. Il répond `COMPLEMENT_REQUIS` avec la liste des questions à poser (type, motif, ou les deux : un « départ » choisi à 14:00 demande aussi un motif ; dans ce cas le téléphone pose la question du type, puis celle du motif si la réponse est « départ »). Le téléphone envoie ensuite **toutes** les réponses en une seule fois par `POST /api/pointage/completer` `{type?, motif?}` :
   - retire le résultat de la session en une seule opération (il ne sert **qu'une fois**) ;
   - n'accepte que `ARRIVEE` ou `DEPART` pour le type, et seulement si la question a été posée ;
   - vérifie à nouveau l'état de la journée (le RH a pu ajouter un pointage entre-temps) ;
   - enregistre le pointage avec l'heure de la vérification.
   Sans réponse dans les 2 minutes, rien n'est enregistré. `confirmer` n'accepte **aucun** type envoyé par le téléphone.
L'identité vient **uniquement** de l'assertion vérifiée (ou du PIN + jeton), jamais d'un identifiant envoyé par le téléphone, ni de la session de consultation.

### 5.3 Heure (ADR-0006)
Un seul bean `java.time.Clock` (zone `Africa/Dakar`) injecté partout. Interdiction d'appeler `LocalDateTime.now()`, `Instant.now()`, `new Date()` sans ce `Clock` (règle ArchUnit). En profil `e2e` uniquement, un point d'entrée permet de fixer l'heure pour les tests.

### 5.4 Comptes d'administration (ADR-0007)
Formulaire e-mail + mot de passe (Argon2 ou BCrypt via `DelegatingPasswordEncoder`), puis passkey obligatoire grâce au MFA natif de Spring Security 7 (`@EnableMultiFactorAuthentication` avec les facteurs mot de passe + WebAuthn). Autorisations par `@PreAuthorize` sur chaque service applicatif **et** règles d'URL. Codes de récupération à usage unique remis à l'enrôlement de la passkey (table `code_recuperation`, stockés hachés). Échecs de mot de passe comptés sur le compte (`compte_admin.tentatives_echouees`, `bloque_jusqu_a`) en plus de la limitation par IP.

### 5.5 Session de consultation de l'agent (EF-ACC-05)
Après chaque vérification réussie de l'empreinte ou du PIN (activation, pointage, ou vérification faite pour consulter), le serveur ouvre une session de consultation de 30 jours, avec un **nouvel identifiant de session**, attachée à l'agent identifié par cette vérification.
- Cookie `HttpOnly`, `Secure`, **distinct** du cookie de session d'administration (8 h, SEC-ADM-03) : une personne qui a les deux comptes n'obtient jamais 30 jours côté administration.
- Elle donne accès en lecture aux seules données de l'agent (accueil, historique), sans IP, position ni navigateur.
- Elle ne sert **jamais** à identifier l'agent pour un pointage : `preparer` et `confirmer` exigent toujours une nouvelle assertion WebAuthn (ou PIN + jeton) liée au code de la borne. Le défi WebAuthn d'une vérification faite pour consulter est marqué « consultation » et `confirmer` le refuse. Un PIN saisi pour consulter compte dans le compteur d'échecs de RG-CTL-02 et dans la limitation par IP.
- Elle est invalidée à la révocation de l'appareil, à la réinitialisation d'accès et à la désactivation de l'agent.
- Une session de 30 jours qui survit aux redémarrages demande un stockage persistant des sessions (ou un jeton persistant dédié) : choix et éventuelle dépendance à trancher par un **ADR à la tâche 4.1**.
- La PWA ne garde pas l'historique en cache au-delà de la session.

### 5.6 Adresse IP réelle derrière Caddy (SEC-QR-04)
Caddy est le seul point d'entrée. Il **écrase** l'en-tête d'adresse du client (il ne transmet jamais celui que le téléphone aurait envoyé) et le pose avec l'adresse TCP réelle.
- L'application ne lit cet en-tête **que** si la requête vient de l'**adresse exacte** du conteneur Caddy (fixée dans `compose.yaml`, déclarée explicitement comme seul proxy de confiance). Jamais une plage entière du réseau Docker, ni la liste par défaut des proxys de confiance (qui accepte toutes les adresses privées). Sinon elle prend l'adresse TCP.
- Le port de l'application n'est **pas publié** à l'extérieur (`ports:` interdit pour le service applicatif dans `compose.yaml`) : seul Caddy est joignable.
- Tests : un en-tête forgé envoyé à travers Caddy est ignoré ; un en-tête forgé envoyé directement à l'application (sans Caddy) est ignoré.
- **IPv6** : Docker doit transmettre l'adresse IPv6 réelle jusqu'à Caddy (IPv6 activé sur le réseau Docker, sans `userland-proxy`). Le mode réseau `host` pour Caddy est **écarté** : il obligerait à publier le port de l'application et ferait perdre l'adresse exacte de Caddy (SEC-QR-04) ; s'il devenait nécessaire, ADR obligatoire. Sans IPv6 de bout en bout, tous les clients IPv6 apparaissent avec une seule adresse IPv4 de passerelle : la preuve par plage IPv6 ne marche jamais et un seul fautif bloque tout le monde. Vérifié en recette (tâche 3.1) : l'adresse IPv6 réelle d'un téléphone doit apparaître dans son pointage.
- Les adresses sont normalisées et comparées aux plages CIDR du site en **IPv4 comme en IPv6** (un téléphone en IPv6 change souvent d'adresse dans le préfixe du bureau : on compare au préfixe, jamais à une adresse unique). La limitation des tentatives par IP compte par préfixe `/64` en IPv6.
- La configuration exacte (Caddy et Spring Boot) est vérifiée avec Context7 à la tâche 0.3.
- Journaux de Caddy et de l'application : adresse IP, date, adresse appelée, code de réponse ; jamais de code, PIN, jeton, mot de passe, cookie, position ni navigateur (Caddy l'enregistre par défaut : à configurer à la tâche 0.3) ; supprimés après 30 jours *(décidé, Q23)*.

### 5.7 Écrans
- Application React unique, deux zones : `/` (agent, mobile d'abord) et `/admin` (bureau). Chargement séparé du code admin.
- Communication en JSON avec l'API ; cookies de session `HttpOnly`, `Secure`, `SameSite=Lax` ; protection CSRF par jeton (cookie + en-tête).
- PWA installable pour les agents ; **aucun pointage hors ligne** (l'heure doit venir du serveur).

## 6. Sécurité (résumé, détail dans 04-SECURITE.md)

En-têtes : CSP stricte, HSTS, `X-Content-Type-Options`, `Referrer-Policy: same-origin`, `Permissions-Policy` (géolocalisation et caméra seulement sur les pages qui en ont besoin). Limitation des tentatives (activation, PIN, connexion, préparation de pointage). Secrets uniquement en variables d'environnement. Dépendances surveillées (Dependabot). Scan de vulnérabilités ZAP avant le pilote.

## 7. Environnements et déploiement (détail dans 07-EXPLOITATION.md)

| Environnement | Où | Données |
|---|---|---|
| Local | Poste du développeur, Docker Compose | Fictives (seed) |
| Prototype / pilote | Petit serveur virtuel (Europe) + Docker Compose + Caddy, sous-domaine de test | Volontaires informés, puis service pilote |
| Production | Serveur au Sénégal (DGCV ou hébergeur national) | Réelles |

Déploiement : l'intégration continue construit l'image, la publie dans le registre GitHub ; le serveur la récupère (`docker compose pull && docker compose up -d`). Migrations Flyway au démarrage de l'application.

## 8. Évolutivité vers le terrain

Le modèle `site` / `point_pointage` / `agent.site_id` permet d'ajouter les agents de terrain sans refonte : un QR fixe signé par site, GPS obligatoire, rattachement de l'agent à son site, et des tableaux par site. Volume visé : 2 000 agents, 2 pointages par jour, sans difficulté pour une seule instance PostgreSQL.
