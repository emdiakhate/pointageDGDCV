# Badge Pro · pointage du personnel de la DGCV

Pointage des agents de la Direction Générale du Cadre de Vie (Sénégal) : l'agent scanne le QR de la borne du hall avec son téléphone, confirme avec son empreinte (passkey), et son arrivée ou son départ est enregistré. RH, DG et comptabilité suivent et exploitent les données. **Application sensible** : les pointages servent à la paie et aux sanctions ; une première dans l'administration sénégalaise.

Le propriétaire du produit (Malick) ne code pas sur ce projet : tu écris tout. Mais il est **développeur Java senior** : il relit lui-même le code des **parties sensibles** (sécurité, règles de pointage, migrations). Le reste repose sur les relecteurs automatiques (sous-agents, CI, CodeQL) et sur ton résumé. Dans chaque demande de fusion, indique si elle touche une partie sensible et liste les fichiers qu'il doit relire. Écris tes résumés et explications en français simple, et ne simplifie pas à l'excès les explications techniques des parties sensibles.

## Documents de référence (lis ceux qui concernent ta tâche avant de coder)

- `docs/01-CADRAGE.md` : périmètre (ce qui est dans la V1 et ce qui n'y est pas). Il fait foi.
- `docs/02-SPECIFICATIONS.md` : exigences `EF-…` et règles `RG-…` avec critères d'acceptation.
- `docs/03-ARCHITECTURE.md` + `docs/adr/` : stack, modules, modèle de données, parcours techniques.
- `docs/04-SECURITE.md` : menaces et exigences `SEC-…`.
- `docs/05-DONNEES-PERSONNELLES.md` : données autorisées et durées de conservation.
- `docs/06-TESTS.md` : stratégie et parcours de test obligatoires.
- `docs/08-PLAN.md` : tâches dans l'ordre, définition de « terminé ».
- `docs/09-QUESTIONS-OUVERTES.md` : ce qui n'est pas tranché (n'invente pas la réponse).
- `docs/maquettes/` : écrans validés.

## Commandes

- Tout vérifier (obligatoire avant chaque commit) : `./scripts/verifier.sh`
- Serveur : `cd backend && ./mvnw verify` · un test : `./mvnw test -Dtest=NomDuTest` · formater : `./mvnw spotless:apply`
- Écrans : `cd frontend && npm run dev` · `npm run check` (types + lint + tests) · un test : `npx vitest run chemin`
- Bout en bout : `cd e2e && npx playwright test` · un fichier : `npx playwright test parcours/arrivee.spec.ts`
- Lancer tout en local : `docker compose -f deploy/compose.yaml up --build`

## Façon de travailler

- **Une tâche du plan à la fois**, sur sa branche `tache/<id>-<nom>`, avec le skill `/tache <id>`. Pas de travail hors plan sans le demander.
- Pour toute tâche marquée 🧾 : écris d'abord les tests des critères d'acceptation, vérifie qu'ils échouent, puis code.
- Cite les identifiants (`EF-`, `RG-`, `SEC-`) dans les noms ou descriptions de tests et dans la demande de fusion.
- Prouve ce que tu affirmes : montre la commande lancée et le résultat. Ne dis jamais « les tests passent » sans les avoir lancés.
- **Le plus simple d'abord** : priorité absolue à un pointage qui marche de bout en bout (borne → scan → empreinte ou PIN → enregistrement → visible côté RH). Ce qui n'y sert pas attend sa phase dans `08-PLAN.md`.
- Question encore ouverte dans `09-QUESTIONS-OUVERTES.md` : applique sa valeur provisoire et signale-la. Détail non prévu par la doc : **n'ouvre pas de nouvelle question** ; prends la valeur la plus simple, note-la dans la demande de fusion (section « Valeurs les plus simples retenues ») et continue.
- Relecteurs (sous-agents) : **une seule fois par tâche, en fin de tâche** (via `/revue`).
- Choix technique non couvert par la doc : crée un ADR avec `/adr` avant de l'appliquer. Nouvelle dépendance : ADR obligatoire.
- Avant d'ouvrir une demande de fusion : `/revue`. Ne fusionne jamais toi-même dans `main`.

## Règles absolues

1. **Heure** : toujours celle du `Clock` injecté du serveur. Jamais `Instant.now()`, `LocalDateTime.now()`, `new Date()` directs, jamais une heure venue du client.
2. **Aucune suppression ni modification des faits** d'un pointage, d'une décision ou du journal. Une correction = une décision tracée (auteur, date, motif).
3. **Droits vérifiés côté serveur** sur chaque route et chaque service (`@PreAuthorize`), selon la matrice EF-DRT-01. Refus par défaut.
4. **L'identité au pointage vient uniquement d'une assertion WebAuthn vérifiée** (ou PIN + jeton d'appareil), jamais d'un identifiant envoyé par le client.
5. **Aucune donnée biométrique**, aucune donnée personnelle hors de la liste de `05-DONNEES-PERSONNELLES.md`.
6. **Aucun secret ni donnée sensible** dans le code, les logs, les messages d'erreur ou les commits.
7. **Migrations Flyway** : jamais modifier une migration existante ; toujours additives (skill `/migration`).
8. Les positions GPS et les adresses IP ne sortent que vers les rôles RH et ADMIN ; jamais dans l'API externe ni dans les exports.

## Conventions

- Java : modules Spring Modulith (`sn.dgcv.badgepro.<module>`), records pour les données, pas de Lombok, exceptions métier explicites. Le domaine est en français (`Pointage`, `Agent`, `Borne`, `Decision`) ; le technique peut être en anglais.
- Règles de gestion = fonctions pures dans le package `regles` du module, testées sans Spring.
- Les tests qui ont besoin de Docker (Testcontainers, `@SpringBootTest`) portent `@Tag("integration")` : la vérification rapide les saute, la complète les lance.
- TypeScript strict, pas de `any`, validation des formulaires avec zod. Interface **uniquement en français**, heures affichées en `Africa/Dakar`.
- Écrans agent mobile d'abord (360 px), cibles de 44 px, vrais `<button>` et `<label>`. Couleurs et polices : voir `frontend/src/commun/theme.ts` (reprises des maquettes).
- Base : `snake_case`, `timestamptz`, clés `uuid`.

## Pièges connus

- **Borne** (`frontend/public/borne/`) : tablette Android 7.1.2, navigateur ancien. N'affiche aucun nom (initiales et heure seulement) ni aucun code en clair. ES5 uniquement, pas de build, `XMLHttpRequest`, aucune bibliothèque chargée depuis Internet.
- **Spring Security 7** : la configuration des passkeys (`spring-security-webauthn`) et le MFA (`@EnableMultiFactorAuthentication`) ont changé par rapport à la version 6. Vérifie avec Context7 (`use context7`) avant d'écrire la configuration.
- **Passkeys liées au domaine** (`RP_ID`) : celles créées en local ou en test ne marchent pas ailleurs. C'est normal.
- **Tests de passkeys** : authentificateur virtuel Playwright (`e2e/helpers/authentificateur.ts`).
- **Heure en bout en bout** : profil `e2e` uniquement (voir ADR-0006).
- **Adresse IP du client** : seul l'en-tête posé par Caddy fait foi, et seulement s'il vient de Caddy ; comparer aux plages CIDR du site en IPv4 et IPv6 (03-ARCHITECTURE §5.6).
