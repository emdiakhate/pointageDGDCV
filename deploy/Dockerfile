# syntax=docker/dockerfile:1
# Image unique de Badge Pro : serveur Spring Boot + écrans React compilés (ADR-0001).
# Construite depuis la racine du dépôt : docker build -f deploy/Dockerfile .

# 1. Écrans : compilation React (Vite). public/borne/ est copié tel quel dans dist/.
FROM node:26-alpine AS ecrans
WORKDIR /ecrans
COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY frontend/ ./
RUN npm run build

# 2. Serveur : les écrans compilés deviennent les ressources statiques servies par Spring Boot.
#    Les tests tournent dans l'intégration continue (./mvnw verify), pas ici.
FROM eclipse-temurin:25-jdk AS serveur
# unzip : sans lui, le wrapper Maven prend l'archive .tar.gz, dont l'empreinte diffère de celle
# du .zip vérifiée par distributionSha256Sum (le .zip est le seul format que mvnw.cmd sait lire).
RUN apt-get update \
 && apt-get install -y --no-install-recommends unzip \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /serveur
COPY backend/mvnw backend/pom.xml ./
COPY backend/.mvn .mvn
COPY backend/src src
COPY --from=ecrans /ecrans/dist src/main/resources/static
RUN --mount=type=cache,target=/root/.m2 \
    ./mvnw -B -q package -DskipTests -Djacoco.skip=true \
 && cp target/badge-pro-*.jar /serveur/application.jar

# 3. Exécution : JRE seul, utilisateur sans droits.
FROM eclipse-temurin:25-jre
RUN groupadd --system --gid 10001 badgepro && useradd --system --uid 10001 --gid badgepro --no-create-home badgepro
WORKDIR /application
COPY --from=serveur /serveur/application.jar application.jar
USER 10001:10001
EXPOSE 8080
# L'image n'a ni curl ni wget : la sonde passe par bash (/dev/tcp).
HEALTHCHECK --interval=10s --timeout=5s --start-period=60s --retries=5 \
  CMD ["bash", "-c", "exec 3<>/dev/tcp/127.0.0.1/8080 && printf 'GET /actuator/health HTTP/1.0\\r\\nHost: localhost\\r\\n\\r\\n' >&3 && grep -q '\"status\":\"UP\"' <&3"]
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75", "-jar", "/application/application.jar"]
