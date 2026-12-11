# Laravel Rust Boilerplate

Laravel for Rust + Inertia + Vue 3 + TypeScript + Tailwind, with PostgreSQL, Redis and Mailpit, all running in Docker.

## Requirements

- Docker with Docker Compose v2
- `make` (optional, shortcuts for the commands below)

You do **not** need Rust, Node or PostgreSQL installed locally.

## Getting started

```shell
git clone https://github.com/ankur-vaishvi/laravel-rust-boilerplate.git
cd laravel-rust-boilerplate
make setup        # copies .env, builds the image, starts all containers
make logs         # first start compiles the Rust app; wait for the server to be listening
```

On first start the `app` container installs npm packages, generates `APP_KEY`, and runs migrations automatically.

| Service              | URL                                            |
| -------------------- | ---------------------------------------------- |
| App                  | http://localhost:8000                          |
| Vite (HMR)           | http://localhost:5173                          |
| Mailpit inbox        | http://localhost:8025                          |
| PostgreSQL           | `localhost:5432` (user `postgres`, password `password`, db `laravel`) |
| Redis                | internal only (`redis:6379`)                   |

If a port is already taken on your machine, change `APP_PORT`, `VITE_PORT`, `FORWARD_DB_PORT` or `FORWARD_MAILPIT_DASHBOARD_PORT` in `.env` and run `make up`.

## Everyday commands

| Command                       | What it does                                  |
| ----------------------------- | --------------------------------------------- |
| `make up` / `make down`       | Start / stop the containers                   |
| `make logs`                   | Follow the server, queue and Vite output      |
| `make shell`                  | Open a shell in the app container             |
| `make cmd c="route:list"`     | Run an app command (`migrate`, `list`, ...)   |
| `make fresh`                  | Drop all tables and re-run migrations         |
| `make test`                   | Run the Rust test suite                       |
| `make lint`                   | `cargo fmt`, `clippy` and frontend checks     |

Without `make`, use `docker compose up -d`, `docker compose exec app cargo run -- route:list`, and so on.

Code changes in `src/` rebuild and restart the server automatically; changes in `resources/` hot-reload through Vite.

## Mail

In Docker, `MAIL_MAILER=mailpit` sends every email to Mailpit (see `src/mail.rs`). Open http://localhost:8025 to read them.

## API testing with Bruno

The `bruno/` folder is a [Bruno](https://www.usebruno.com) collection. In Bruno choose **Open Collection**, pick the `bruno/` folder and select the **Local** environment. Add a `.bru` file per endpoint as you build the API.

From the command line: `npx @usebruno/cli run bruno --env Local`.

## Production image

```shell
docker build -t laravel-rust-boilerplate .
docker run --rm --env-file .env.production laravel-rust-boilerplate ./server migrate --force
docker run -p 8000:8000 --env-file .env.production laravel-rust-boilerplate
```

The default build target compiles a release binary and ships it in a slim Debian image with the built assets.

## Docs

- Laravel for Rust: https://laravel.com/rust/docs
- Inertia (Vue): https://inertiajs.com/docs/v3
