# Image de l'API (LUM-148). À construire depuis la racine du dépôt :
#   docker build -f apps/server/Dockerfile --platform linux/arm64 .
# L'instance Oracle A1 est en ARM64. Ici la compilation retire le
# `resolution: workspace`, parce que le paquet mobile dépend de Flutter,
# absent de l'image Dart.
FROM dart:3.14.0 AS compilation
WORKDIR /src
COPY packages/domain /src/packages/domain
COPY apps/server /src/apps/server
RUN sed -i '/resolution: workspace/d' /src/packages/domain/pubspec.yaml \
 && sed -i '/resolution: workspace/d' /src/apps/server/pubspec.yaml
WORKDIR /src/apps/server
RUN dart pub get && dart compile exe bin/server.dart -o /serveur

FROM debian:stable-slim
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates \
 && rm -rf /var/lib/apt/lists/*
COPY --from=compilation /serveur /serveur
COPY apps/server/migrations /migrations
COPY apps/server/data /data
COPY apps/mobile/assets/corpus/corpus.sqlite.gz /data/corpus.sqlite.gz
WORKDIR /
EXPOSE 8080
USER nobody
CMD ["/serveur"]
