# syntax=docker/dockerfile:1

# ---------------------------------------------------------------------------
# Development image: Rust + Node, used by compose.yaml to run `npm run dev`
# (web server, queue worker and Vite) against the bind-mounted source.
# ---------------------------------------------------------------------------
FROM rust:1-trixie AS dev

ARG UID=1000
ARG GID=1000

COPY --from=node:24-trixie-slim /usr/local/bin/node /usr/local/bin/node
COPY --from=node:24-trixie-slim /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx \
    && rustup component add rustfmt clippy

# Run as the host user's UID/GID so files written to the bind mount (storage/, .env) stay editable on the host.
RUN groupadd --non-unique --gid "$GID" app \
    && useradd --non-unique --uid "$UID" --gid "$GID" --create-home --shell /bin/bash app \
    && mkdir -p /app/target /app/node_modules /home/app/.cargo \
    && chown -R app:app /app /home/app

ENV CARGO_HOME=/home/app/.cargo \
    PATH=/home/app/.cargo/bin:/usr/local/cargo/bin:$PATH \
    CARGO_TARGET_DIR=/app/target

USER app
WORKDIR /app

COPY --chmod=755 docker/dev-entrypoint.sh /usr/local/bin/dev-entrypoint
ENTRYPOINT ["dev-entrypoint"]
CMD ["npm", "run", "dev"]

# ---------------------------------------------------------------------------
# Production build stages
# ---------------------------------------------------------------------------
FROM node:24-trixie-slim AS assets
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM rust:1-trixie AS builder
WORKDIR /app
COPY . .
RUN --mount=type=cache,target=/usr/local/cargo/registry \
    --mount=type=cache,target=/app/target \
    cargo build --release --locked \
    && cp target/release/laravel-rust-boilerplate /app/server

# ---------------------------------------------------------------------------
# Production image: the release binary plus the directories it reads at runtime.
# Run migrations on deploy with: docker run --rm <image> ./server migrate --force
# ---------------------------------------------------------------------------
FROM debian:trixie-slim AS production

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --shell /usr/sbin/nologin app

WORKDIR /app
COPY --from=builder /app/server ./server
COPY --from=assets /app/public ./public
COPY resources/views ./resources/views
COPY --chown=app:app storage ./storage

ENV APP_ENV=production \
    APP_DEBUG=false \
    SERVER_HOST=0.0.0.0 \
    SERVER_PORT=8000

USER app
EXPOSE 8000
HEALTHCHECK --interval=10s --timeout=3s --start-period=10s CMD curl -fsS http://127.0.0.1:8000/up || exit 1
CMD ["./server"]
