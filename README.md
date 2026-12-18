# Badge Pro

Pointage du personnel par QR code et empreinte digitale (passkey), pour la Direction Générale du Cadre de Vie (Sénégal).

© 2026 Elhadji Malick Diakhate. Tous droits réservés. Mis à disposition gratuitement de la DGCV.

## En bref

- L'agent scanne le QR affiché sur la borne du hall, pose son doigt : son arrivée ou son départ est enregistré, à l'heure du serveur.
- En mission, il pointe depuis le lieu avec sa position ; le RH valide.
- Le RH, le DG et la comptabilité suivent les présences et produisent l'état mensuel pour la paie.
- Aucune donnée biométrique n'est stockée.

## Pour commencer

- Piloter le projet avec Claude Code : `docs/00-GUIDE-PILOTAGE.md`
- Comprendre le projet : `docs/01-CADRAGE.md` puis `docs/02-SPECIFICATIONS.md`
- Architecture : `docs/03-ARCHITECTURE.md` et `docs/adr/`

## Lancer en local

Prérequis : Docker. Pour développer : Java 25 et Node 26.

```
cp .env.example deploy/.env      # puis renseigner les mots de passe
docker compose -f deploy/compose.yaml up --build
```

Puis ouvrir http://localhost:8080 (agent), http://localhost:8080/admin (administration), http://localhost:8080/borne/ (borne). Ces deux dernières adresses arrivent avec leurs tâches du plan.

Si le port 8080 est déjà pris sur le poste : `BADGEPRO_PORT=18080 docker compose -f deploy/compose.yaml up --build`.

Développer les écrans avec rechargement immédiat : `cd backend && ./mvnw spring-boot:run`, puis, dans un autre terminal, `cd frontend && npm run dev` (les appels à `/api` sont transmis au serveur sur le port 8080).
