#!/bin/sh
set -e

if [ ! -f .env ]; then
    cp .env.example .env
fi

# Reinstall npm packages whenever package-lock.json changes (node_modules lives in a Docker volume).
if ! cmp -s package-lock.json node_modules/.docker-package-lock.json; then
    npm ci
    cp package-lock.json node_modules/.docker-package-lock.json
fi

if ! grep -q '^APP_KEY=.' .env; then
    cargo run --quiet -- key:generate
fi

cargo run --quiet -- migrate --force --no-interaction

exec "$@"
