export UID := $(shell id -u)
export GID := $(shell id -g)

.PHONY: setup up down logs shell cmd test lint fresh

setup: ## First run: create .env, build the image and start everything
	@test -f .env || cp .env.example .env
	docker compose build
	docker compose up -d
	@echo "Starting... follow progress with: make logs"

up:
	docker compose up -d

down:
	docker compose down

logs:
	docker compose logs -f app

shell:
	docker compose exec app bash

cmd: ## Run an app command, e.g. make cmd c="route:list"
	docker compose exec app cargo run --quiet -- $(c)

test:
	docker compose exec app cargo test

lint:
	docker compose exec app sh -c "cargo fmt --check && cargo clippy --all-targets -- -D warnings && npm run check"

fresh: ## Drop and re-run all migrations
	docker compose exec app cargo run --quiet -- migrate:fresh --force --no-interaction
