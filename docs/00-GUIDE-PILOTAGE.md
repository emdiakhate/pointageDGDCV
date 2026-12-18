# 00 · Guide de pilotage avec Claude Code

Ce guide est pour toi, Malick : comment installer le projet, puis, étape par étape, **quoi demander à Claude Code** et **quoi vérifier**. Les prompts sont prêts à copier.

---

## A. Préparer ton poste (une fois)

À installer sur l'ordinateur où tu lances Claude Code :
- Git et la ligne de commande GitHub (`gh`), connectée : `gh auth login`
- Java 25 (Temurin), Node.js en version LTS (26 en décembre 2026), Docker Desktop (pour Testcontainers et le lancement local), `jq`
- Sous Windows : le dépôt dans un chemin court et sans espace (ex. `C:\dev\pointageDGDCV`), sans fichier `CLAUDE.md` dans les dossiers parents
- Claude Code, connecté à ton compte

### Commandes utiles (PowerShell)

Toutes les commandes se tapent dans PowerShell, depuis le dossier du dépôt (`cd C:\dev\pointageDGDCV`). Dans PowerShell 5.1, `&&` n'existe pas : une commande par ligne (ou `;`). Une variable d'environnement se pose avec `$env:NOM = "valeur"` et vaut pour toute la fenêtre.

Préparer les secrets (une fois) : copie le modèle, puis ouvre `deploy\.env` et renseigne les mots de passe, la clé et ton adresse e-mail. Ce fichier n'est jamais commité et Claude ne peut pas le lire.
```powershell
Copy-Item .env.example deploy\.env
notepad deploy\.env
```

Lancer, regarder, arrêter l'application (port 18080, celui de `deploy\.env`) :
```powershell
docker compose -f deploy/compose.yaml up -d --build --wait
Start-Process http://localhost:18080
Invoke-RestMethod http://localhost:18080/actuator/health    # doit afficher status : UP
docker compose -f deploy/compose.yaml down
```

Tout vérifier (le script est en bash : `bash` est celui de Git ; `(Get-Command bash).Source` doit afficher `C:\Program Files\Git\...`) :
```powershell
bash scripts/verifier.sh
```

Tests de bout en bout : l'application de test tourne à part (projet `badge-pro-e2e`, base jetable), puis on l'arrête en effaçant sa base :
```powershell
$env:BADGEPRO_PORT = "18080"
$env:BADGEPRO_E2E_ADRESSE = "http://localhost:18080"
docker compose -f deploy/compose.yaml -f deploy/compose.e2e.yaml up -d --build --wait
bash scripts/verifier.sh --e2e
docker compose -f deploy/compose.yaml -f deploy/compose.e2e.yaml down -v
```
La base de test et celle de développement ne peuvent pas tourner en même temps sur le même port : arrête l'une avant de lancer l'autre.

## B. Créer le dépôt (une fois, 20 minutes)

1. Sur GitHub : nouveau dépôt **privé** `pointageDGDCV` (le produit s'appelle Badge Pro, le dépôt garde ce nom). Copie dedans tout le contenu de ce dossier. Premier commit sur `main` : `docs: cadrage initial du projet`.
2. Dans *Settings › Branches*, protège `main` :
   - demande de fusion obligatoire ;
   - vérifications obligatoires : *Serveur (Java)*, *Écrans (TypeScript)*, *Détection de secrets* (elles apparaîtront après la première exécution) ;
   - pas de poussée forcée, pas de suppression.
3. Dans *Settings › Code security* : active Dependabot alerts, Secret scanning et **CodeQL default setup** (Java et JavaScript).
4. Optionnel : relecture automatique par Claude de chaque demande de fusion (voir `.github/workflows-optionnels/claude-revue.yml`).

## C. Premier lancement de Claude Code

Dans le dossier du dépôt : `claude`.
- Accepte de faire confiance au dossier et aux serveurs MCP du projet (Context7, Playwright).
- Vérifie avec `/hooks` que les 4 automatismes sont là, avec `/agents` que les 4 relecteurs sont là, et tape `/` pour voir les skills `tache`, `revue`, `migration`, `adr`, `recette`.

**Prompt 0 · Prise de connaissance**
```
Lis CLAUDE.md et tous les documents de docs/ (y compris les ADR), et regarde les maquettes.
Ne code rien. Donne-moi :
1) en 10 lignes, ta compréhension du projet et de ses enjeux ;
2) les incohérences ou manques que tu vois entre les documents ;
3) tes questions avant de commencer la phase 0 ;
4) les risques techniques que tu anticipes pour la phase 1 (passkeys Spring Security 7, borne Android 7, MFA).
```
Réponds à ses questions, corrige les documents si besoin (demande-lui de le faire dans une branche `docs/…`).

---

## D. La routine pour chaque tâche

1. Nouvelle session ou `/clear` (une tâche = un contexte propre).
2. `/tache <id>` (ex. `/tache 0.1`).
3. Claude présente son plan → tu le lis (2 minutes) → « OK » ou corrections.
4. Claude code, teste, fait relire, prépare la demande de fusion → il te demande l'autorisation de pousser : accepte.
5. Sur GitHub : lis le résumé, regarde que la CI est verte, fais le test « en 2 minutes » (ses commandes sont en PowerShell) → **Merge**.
6. Si Claude se trompe deux fois sur la même chose : demande-lui d'ajouter la règle dans `CLAUDE.md`.

Pour les tâches simples, tu peux écrire `/tache 0.6 sans validation` : il ne s'arrêtera pas après le plan.

---

## E. Les étapes et leurs prompts

### Phase 0 · Fondations

**0.1**
```
/tache 0.1
Points d'attention : Spring Boot 4.2 et Java 25 (vérifie les versions exactes et les plugins avec Context7) ; une seule image Docker qui sert l'API, les écrans compilés et la page de la borne ; utilisateur non root dans l'image ; compose.yaml avec PostgreSQL 18 et un utilisateur applicatif distinct du propriétaire de la base.
```
**0.2 à 0.6** : `/tache 0.2`, puis `/tache 0.3`, etc. Pour la 0.4, ajoute :
```
Applique le skill /migration. Montre-moi le test qui prouve qu'un DELETE sur pointage est refusé et qu'un UPDATE de l'horodatage déclenche une erreur.
```
**Contrôle de fin de phase 0**
```
Fais le bilan de la phase 0 : lance ./scripts/verifier.sh, lance l'application avec docker compose, et montre-moi la page d'accueil, la page /borne/ et /actuator/health. Liste ce qui n'est pas conforme à docs/03-ARCHITECTURE.md.
```

### Phase 1 · Le cœur du pointage

`/tache 1.1` à `/tache 1.9`, dans l'ordre. Pour les tâches sensibles, ajoute :

- 1.4 et 1.6 :
```
Avant d'écrire la configuration, consulte avec Context7 la documentation de Spring Security 7.2 sur les passkeys (spring-security-webauthn) et sur l'utilisation directe des opérations relying party pour un parcours personnalisé. Explique-moi en 10 lignes comment le défi WebAuthn sera lié au code QR scanné, avant de coder.
```
- 1.2 :
```
La page doit fonctionner sur le navigateur ancien de la tablette Android 7.1.2 (je te donnerai la version exacte du navigateur, relevée dans les réglages) : ES5 strict, XMLHttpRequest, pas de const/let ni de fonctions fléchées. Ajoute un test Playwright avec un user-agent Android 7 et vérifie que le code affiché est accepté par le serveur.
```
**Contrôle de fin de phase 1**
```
Bilan de la phase 1 : lance ./scripts/verifier.sh --e2e, puis lance relecteur-securite, gardien-donnees et controleur-metier sur l'ensemble de la phase (git diff depuis la fin de la phase 0). Donne-moi le tableau des exigences de la phase avec leur test, et la liste des écarts.
```
**Essai réel en local** (avant la phase 2) :
```
Explique-moi pas à pas comment tester en local avec mon propre téléphone : exposer l'application en HTTPS sur mon réseau (ou un tunnel), créer un agent de test, l'activer et pointer en scannant la borne affichée sur mon écran.
```

### Phase 2 · Administration et validations

`/tache 2.1` à `/tache 2.8`. Pour la 2.1 :
```
/tache 2.1
Utilise le MFA natif de Spring Security 7 (@EnableMultiFactorAuthentication, facteurs mot de passe + WebAuthn) ; vérifie l'API exacte avec Context7. Le premier compte ADMIN est créé au démarrage à partir des variables d'environnement, et doit enregistrer sa passkey à la première connexion.
```
Pour la 2.2 :
```
/tache 2.2
Génère un test paramétré qui appelle chaque route avec chaque profil (anonyme, AGENT, RH, DG, COMPTA, ADMIN) et compare au résultat attendu de la matrice EF-DRT-01. Montre-moi la matrice obtenue.
```

### Phase 3 · Prototype en ligne et pilote

Avant la 3.1, loue un petit serveur virtuel (Ubuntu, 2 vCPU, 4 Go) et un sous-domaine de test pointant vers lui. Garde les accès pour toi.
```
/tache 3.1
Le serveur est un Ubuntu 24.04 vierge. Prépare : un script d'installation (Docker, pare-feu n'ouvrant que 22/80/443, utilisateur de déploiement sans mot de passe root), le Caddyfile pour <sous-domaine>, le script deploy/deployer.sh avec sauvegarde avant déploiement et retour arrière, la sauvegarde nocturne chiffrée. Ne te connecte pas au serveur : donne-moi les commandes à exécuter, une par une, avec ce que je dois voir.
```
```
/tache 3.2
Prépare la commande Docker pour lancer OWASP ZAP baseline contre l'adresse de test, explique-moi comment lire le rapport, puis corrige les alertes que je te transmettrai.
```
```
/recette 3
```
Déroule la recette sur la borne et 3 téléphones, puis :
```
Voici mes résultats de recette : <colle tes résultats>. Consigne-les et propose les corrections, classées par gravité.
```

### Phase 4 · État mensuel et paramètres

`/tache 4.1` à `/tache 4.6`. Pour la 4.1 :
```
/tache 4.1
Écris d'abord un jeu de tests sur un mois complet réaliste (22 jours ouvrés, 1 jour férié, 3 agents : un exemplaire, un avec retards et départs anticipés, un avec congé, mission et pointage refusé), avec les résultats attendus calculés à la main dans le test. Montre-les-moi avant d'implémenter.
```

### Phase 5 · Conformité et production

```
/tache 5.1
Rédige en français juridique simple, à partir de docs/05-DONNEES-PERSONNELLES.md : la note d'information des agents (1 page), la procédure de gestion des droits, la description des mesures de sécurité pour la CDP. Mets les textes dans docs/conformite/. Signale ce qui doit être validé par un juriste.
```
Puis `/tache 5.2` à `/tache 5.4` quand le serveur de production est disponible.

---

## F. Relire une demande de fusion en 5 minutes

1. La CI est verte (sinon : ne pas fusionner).
2. Le résumé « En bref » correspond à ce que tu attendais.
3. Le tableau des exigences cite bien les exigences de la tâche, chacune avec un test.
4. Les verdicts des relecteurs sont favorables.
5. Tu as fait le test « en 2 minutes ».
6. Aucun fichier inattendu dans la liste des fichiers modifiés (surtout : migrations existantes, configuration de sécurité, workflows GitHub).
7. **Parties sensibles** (sécurité, règles de pointage, migrations) : tu relis toi-même le code des fichiers que Claude liste dans la demande de fusion. Pour le reste, tu t'appuies sur les relecteurs automatiques.

## G. Bonnes pratiques avec Claude Code

- **Un contexte propre par tâche** : `/clear` entre deux tâches ; `/compact` si une tâche est longue.
- **Le mode plan** (Maj+Tab) pour réfléchir sans modifier de fichier, quand un sujet est délicat.
- **Ne valide pas un plan que tu ne comprends pas** : demande « explique-moi ce point simplement ».
- **Quand une règle métier change** : modifie d'abord `docs/02-SPECIFICATIONS.md` (ou demande-le), puis lance la tâche.
- **Quand une décision tombe** (question ouverte tranchée) : mets à jour `docs/09-QUESTIONS-OUVERTES.md` et dis-le à Claude.
- **Ne donne jamais** de mot de passe, de clé ou de secret dans la conversation : ils vont dans `deploy\.env` (que Claude ne peut pas lire) ou dans les secrets du serveur.
