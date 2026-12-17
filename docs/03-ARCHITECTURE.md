# 03 · Architecture technique

Les raisons de chaque grand choix sont dans `docs/adr/`. Ce document décrit le « quoi » ; les ADR expliquent le « pourquoi ».

## 1. Vue d'ensemble

```
 Borne du hall (Android 7.1)     Téléphone de l'agent          PC du RH / DG / Compta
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
| Framework | Spring Boot | 4.2.x |
| Sécurité | Spring Security (WebAuthn/passkeys, MFA) | 7.2.x (aligné par Boot) |
| Architecture modulaire | Spring Modulith | 2.2.x |
| Persistance | Spring Data JPA + PostgreSQL | PostgreSQL 17 |
| Migrations | Flyway | aligné par Boot |
| Validation | Jakarta Bean Validation | |
| Excel | Apache POI | |
| Limitation des tentatives | Bucket4j | |
| Doc de l'API | springdoc-openapi | |
| Supervision | Actuator + Micrometer, logs JSON | |
| Build | Maven (wrapper `./mvnw`), Spotless (format), JaCoCo (couverture) | |
| Tests serveur | JUnit 5, AssertJ, Testcontainers (PostgreSQL), Spring Modulith Test, ArchUnit | |
| Écrans | React 19, TypeScript strict, Vite, Tailwind CSS 4 | |
| Données côté écrans | TanStack Query, React Router, react-hook-form + zod | |
| Passkeys côté navigateur | `@simplewebauthn/browser` (format JSON standard WebAuthn) | |
| QR de secours | `html5-qrcode` ; carte : Leaflet + OpenStreetMap | |
| Tests écrans | Vitest + Testing Library ; bout en bout : Playwright | |
| Borne | HTML + JavaScript ES5 sans build ; `qrcode-generator` et `jsSHA` copiés localement | |
| Conteneurs | Docker (multi-étapes), Docker Compose, Caddy (HTTPS automatique) | |

**Règle** : aucune autre dépendance sans ADR. Vérifier les versions exactes et les API avec le serveur MCP Context7 : Spring Security 7 a changé la configuration des passkeys et ajouté le MFA.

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

Toutes les tables : clé `id uuid`, `cree_le timestamptz`. Heures en `timestamptz` (UTC en base, affichage `Africa/Dakar`).

| Table | Colonnes principales |
|---|---|
| `service` | nom |
| `site` | nom, type (`SIEGE`, `TERRAIN`), latitude, longitude, rayon_m, actif |
| `agent` | matricule (unique), nom, prenom, service_id, site_id, actif, webauthn_user_id (unique), tentatives_echouees, bloque_jusqu_a |
| `code_activation` | agent_id, code_hash, expire_le, utilise_le, cree_par |
| `passkey_agent` | credential_id (unique), agent_id, cle_publique, compteur, transports, sauvegardee, derniere_utilisation, revoquee_le |
| `appareil_pin` | agent_id, pin_hash, jeton_hash, tentatives_echouees, bloque_jusqu_a, revoque_le |
| `point_pointage` | site_id, nom, type (`BORNE_DYNAMIQUE`, `QR_FIXE`), secret_chiffre, actif, derniere_activite |
| `pointage` | agent_id, jour, type (`ARRIVEE`,`DEPART`), horodatage (serveur), source (`BORNE`,`EXTERIEUR`,`MANUEL`), methode (`PASSKEY`,`PIN`,`MANUEL`), point_pointage_id, qr_valide, ip, ip_bureau, latitude, longitude, precision_m, distance_m, presence_prouvee, motif_ext, lieu, objet, ecart_min, retard_min, depart_anticipe, statut, saisi_par, motif_saisie, user_agent |
| `decision` | pointage_id, auteur_id, action (`VALIDER`,`REFUSER`,`ANNULER`), motif |
| `absence` | agent_id, du, au, type (`CONGE`,`MISSION`,`PERMISSION`,`AUTRE`), commentaire, saisie_par |
| `compte_admin` | email (unique), nom, role, service_id, mot_de_passe_hash, actif, agent_id |
| `passkey_admin` | (tables Spring Security WebAuthn pour les comptes admin) |
| `parametres` | valeurs jsonb (validé par un record Java), applicable_le, cree_par |
| `jour_ferie` | jour (unique), libelle |
| `etat_mensuel` | mois (`AAAA-MM`, unique), statut (`BROUILLON`,`VALIDE`,`TRANSMIS`), valide_par, valide_le, transmis_par, transmis_le |
| `cle_api` | nom, prefixe, cle_hash, actif, derniere_utilisation |
| `journal_audit` | sequence (bigserial), acteur_type, acteur_id, action, cible_type, cible_id, details jsonb, ip, hash_precedent, hash |

**Protections dans la base même** (migrations Flyway) :
- L'utilisateur de l'application n'a **pas** le droit `DELETE` sur `pointage`, `decision`, `journal_audit`, et pas `UPDATE` sur `journal_audit`.
- Un déclencheur interdit la modification des colonnes de faits de `pointage` (agent, horodatage, contrôles) : seuls `statut` (et l'effacement des coordonnées par la tâche de conservation) peuvent changer.
- Une tâche planifiée vérifie chaque nuit la chaîne du journal et alerte si un maillon est cassé.

## 5. Parcours techniques clés

### 5.1 Code de la borne (ADR-0003)
- Secret par point de pointage : 20 octets aléatoires (base32), stocké chiffré (AES-GCM, clé dans les variables d'environnement).
- Fenêtre `t = floor(epoch_secondes / 20)` ; code = HOTP-SHA1(secret, t) sur **8 chiffres** (RFC 4226/6238).
- QR : `https://<ORIGINE>/p?b=<id court du point>&t=<t>&c=<code>`.
- Vérification : point actif, `t` ∈ {courante, précédente}, comparaison à temps constant. Tests avec les vecteurs des RFC.
- Borne : secret installé via un lien à usage unique `https://<ORIGINE>/borne/#i=<id>&s=<secret>` (le fragment n'est jamais envoyé au serveur), mémorisé dans `localStorage`. Recalage de l'horloge via `GET /api/borne/heure`. Flux des derniers pointages via `GET /api/borne/flux`, authentifié par un code HMAC du moment.

### 5.2 Pointage à la borne
1. `POST /api/pointage/preparer` `{b, t, c}` → vérifie le code (RG-CTL-01) ; renvoie les options WebAuthn (défi aléatoire à usage unique, lié en session au code scanné, valable 2 min) ou indique le mode PIN.
2. Le navigateur appelle `navigator.credentials.get` (`userVerification: "required"`, clé découvrable).
3. `POST /api/pointage/confirmer` `{assertion | pin, position?}` → vérifie l'assertion avec les opérations « relying party » de Spring Security (compteur, origine, `rpId`, vérification de l'utilisateur), applique RG-TYP, RG-RET, RG-DEP, RG-CTL, enregistre, publie `PointageEnregistre`, renvoie la confirmation.
L'identité vient **uniquement** de l'assertion vérifiée (ou du PIN + jeton), jamais d'un identifiant envoyé par le téléphone.

### 5.3 Heure (ADR-0006)
Un seul bean `java.time.Clock` (zone `Africa/Dakar`) injecté partout. Interdiction d'appeler `LocalDateTime.now()`, `Instant.now()`, `new Date()` sans ce `Clock` (règle ArchUnit). En profil `e2e` uniquement, un point d'entrée permet de fixer l'heure pour les tests.

### 5.4 Comptes d'administration (ADR-0007)
Formulaire e-mail + mot de passe (Argon2 ou BCrypt via `DelegatingPasswordEncoder`), puis passkey obligatoire grâce au MFA natif de Spring Security 7 (`@EnableMultiFactorAuthentication` avec les facteurs mot de passe + WebAuthn). Autorisations par `@PreAuthorize` sur chaque service applicatif **et** règles d'URL. Codes de récupération à usage unique remis à la création du compte.

### 5.5 Écrans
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
