# ADR-0009 · Versions retenues au démarrage et outils de développement

- Statut : acceptée (accord de Malick du 2026-12-18 sur le plan de la tâche 0.1, qui listait ces versions et ces outils)
- Date : 2026-12-18

## Contexte
Le tableau de 03-ARCHITECTURE §2 donne des versions cibles. À la tâche 0.1, on retient la dernière version stable compatible de chaque composant, et tout écart avec le tableau demande un ADR. Le projet est sensible (paie, sanctions), il sera hébergé au Sénégal sur un serveur classique (ADR-0005) et maintenu des années par une petite équipe : on veut des versions supportées longtemps, peu d'outils, et aucun service extérieur nécessaire au build. La borne (Android 7.1.2) n'est pas concernée : sa page reste en ES5 sans build.

`scripts/verifier.sh` et le crochet de formatage de Claude Code appellent déjà un lint, un formateur et des tests d'écrans : il faut des outils pour ces commandes, absents du tableau.

## Décision

**Versions (vérifiées sur Maven Central et npm le 2026-12-18) :**

| Composant | Cible du tableau | Retenu | Pourquoi |
|---|---|---|---|
| Spring Boot | 4.2.x | 4.2.1 | conforme |
| Maven (wrapper) | | 3.10.2 | celui de start.spring.io pour Boot 4.2.1 |
| PostgreSQL | 17 | **18** | dernière version majeure stable, support jusqu'en 2030. Image `postgres:18` : volume monté sur `/var/lib/postgresql` (plus sur `.../data`) |
| TypeScript | | **6.0.3** (pas 7.1) | typescript-eslint 8.76 exige TypeScript < 6.1 ; on montera en 7 quand le lint la prendra en charge |
| Node | 22 (CI) | **26** (LTS) | jsdom 31 et Vitest 5 exigent un Node 22 très récent ; 26 est la LTS active (fin 2029). Même version en CI et dans le Dockerfile |
| Vite / Vitest | | 8.4 / 5.1 | dernières stables |
| React / Tailwind | 19 / 4 | 19.3 / 4.3 (plugin `@tailwindcss/vite`) | conforme |
| Playwright | | 1.66 | dernière stable |
| Caddy | | 2 | |

**Outils de développement ajoutés** (aucun n'est livré dans l'image) :
- écrans : ESLint 10 + `@eslint/js` + typescript-eslint (règles `strictTypeChecked`, qui interdisent `any`) + `eslint-plugin-react-hooks` ; Prettier ; jsdom et Testing Library (`@testing-library/react`, `dom`, `jest-dom`) pour Vitest ;
- serveur : google-java-format 2.0 appelé par Spotless (`./mvnw spotless:apply`), JaCoCo 0.8.16 (seuils de 06-TESTS §2 : 75 % des lignes au total, 90 % dans les packages `regles`).

**Assemblage de l'image** : le `Dockerfile` compile les écrans (étape Node), copie `dist/` dans `src/main/resources/static`, puis construit le `jar` (étape Maven). Pas de plugin Maven qui pilote npm.

## Options écartées
- **Garder PostgreSQL 17** : encore supporté, mais on démarre un projet de plusieurs années ; 18 repousse la première montée de version majeure d'un an.
- **TypeScript 7.1 (compilateur natif)** : plus rapide, mais le lint typé (typescript-eslint) ne le prend pas encore en charge. Lint et vérification de types doivent utiliser la même version.
- **Rester sur Node 22 en CI** : risque d'échec dès qu'une 22.x trop ancienne est servie ; et Node 22 n'est plus qu'en maintenance.
- **Plugin Maven qui lance npm (`frontend-maven-plugin`)** : une dépendance de plus, un téléchargement de Node pendant le build Maven et des builds Java plus lents. Le Dockerfile fait la même chose avec des étapes séparées et du cache.
- **Biome à la place d'ESLint + Prettier** : un seul outil, mais pas de règles typées équivalentes à `strictTypeChecked` ni de règles des hooks React aussi complètes.

## Conséquences
- `./mvnw verify` ne construit pas les écrans : l'application lancée par `./mvnw spring-boot:run` sert l'API seule. Pour travailler les écrans, on utilise `npm run dev` (proxy vers le port 8080). L'image Docker, elle, contient tout.
- La distribution Maven téléchargée par le wrapper est vérifiée par son empreinte SHA-256 (`distributionSha256Sum`), celle de l'archive `.zip`, seul format que `mvnw.cmd` sait lire. Sous Linux, `mvnw` ne prend le `.zip` que si `unzip` est installé (sinon il prend le `.tar.gz`, et la vérification échoue) : l'étape de construction du Dockerfile installe donc `unzip`, et un poste Linux doit l'avoir.
- L'image d'exécution (`eclipse-temurin:25-jre`, Ubuntu) n'a ni `curl` ni `wget` : la sonde de santé du conteneur passe par `bash` (`/dev/tcp`), sans outil ajouté.
- Montées de version à surveiller (Dependabot) : TypeScript 7 quand typescript-eslint le prendra en charge ; Spring Boot 4.2 supporté jusqu'à fin 2027 (ADR-0001).
- Ces versions remplacent les cibles du tableau de 03-ARCHITECTURE §2, mis à jour dans la même demande de fusion.
