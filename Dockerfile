# ---- Build: compila o Flutter Web ----
# O Flutter é instalado a partir da tag oficial (mesma versão do CI) em vez de uma imagem de terceiros:
# as imagens prontas (ex.: cirruslabs/flutter) não publicam todas as versões, o que quebrava o build.
FROM debian:bookworm-slim AS build

ARG FLUTTER_VERSION=3.50.1

RUN apt-get update \
    && apt-get install -y --no-install-recommends git curl unzip xz-utils ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 --branch ${FLUTTER_VERSION} https://github.com/flutter/flutter.git /opt/flutter
ENV PATH="/opt/flutter/bin:/opt/flutter/bin/cache/dart-sdk/bin:${PATH}" \
    FLUTTER_SUPPRESS_ANALYTICS=true \
    CI=true
RUN git config --global --add safe.directory /opt/flutter \
    && flutter config --no-analytics --enable-web \
    && flutter precache --web

WORKDIR /app

COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .

# Vazio = o app chama /api na própria origem (o nginx faz o proxy para o backend).
ARG API_BASE_URL=
RUN flutter build web --release --dart-define=API_BASE_URL=${API_BASE_URL}

# ---- Runtime: serve os arquivos estáticos com nginx ----
FROM nginx:1.27-alpine

# Backend para onde o nginx encaminha /api (pode ser trocado em tempo de execução).
ENV API_UPSTREAM=http://host.docker.internal:8080

COPY nginx/default.conf.template /etc/nginx/templates/default.conf.template
COPY --from=build /app/build/web /usr/share/nginx/html

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD wget -q --spider http://localhost/ || exit 1
