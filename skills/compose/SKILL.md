---
name: compose
description: Orchestrate dev processes with compose. Use when adding dev workflows, health checks, Playwright workflows, or per-worktree LAN HTTPS through Minisforum Traefik.
---

# Compose

Process orchestrator for dev and CI workflows. Runs local processes or docker containers with health checks and dependency ordering.

## Installation

See [files/flake.nix](files/flake.nix) for a nix flake example.

## Commands

- `compose version` — show version and build metadata
- `compose ls --runtime <docker|podman>` — list labeled runs without loading a config.
- `compose ls` uses Docker by default.
- `compose cleanup <run> [--runtime docker|podman] [--dry-run]` — remove a labeled run without loading a config.
- `compose up --config <file>` — start all processes, stop when any exits
- `compose run --config <file>` — stop when the final service exits
- Keep the final `run` service as `type: service` or omit its type.
- `compose run --config <file> --env-file <file>` — same but load env vars from file

## Runs

- `compose ls` lists runs and config paths without needing a config.
- Confirm the run has stopped before cleanup.
- Lock status is local.

## Cleanup

```sh
compose ls
compose cleanup <run> --dry-run
compose cleanup <run>
```

- Copy the full `run:` value from `compose ls` as `<run>`.
- Cleanup force-removes the run's labeled containers and networks without needing a config.
- Images, volumes, and unlabeled resources are preserved.
- Both commands default to Docker.
- Use `--runtime podman` for Podman.

## Config Files

The YAML files are the source of truth for workflows. Copy and adapt the file that matches the project. Projects should name the selected Playwright workflow `compose.playwright.yaml`:

- [`compose.dev.yaml`](files/compose.dev.yaml): local development processes

- [`compose.db.yaml`](files/compose.db.yaml): one-off database tasks

- [`compose.test.yaml`](files/compose.test.yaml): Rust tests with a database

- [`compose.playwright.rust.yaml`](files/compose.playwright.rust.yaml): Rust Playwright tests with database reset and seed steps
- [`compose.playwright.next.yaml`](files/compose.playwright.next.yaml): Next.js or frontend Playwright tests
- [`Dockerfile.playwright.next`](files/Dockerfile.playwright.next): Playwright test container

Copy the matching Compose file as `compose.playwright.yaml`. Copy the Dockerfile as `Dockerfile.playwright`.

Projects using the Playwright container SHALL pin `@playwright/test` to the Playwright version in the image tag, not the Nix version.

## Minisforum LAN debugging

- Assign a unique `APP_PORT` to each worktree using the [env skill](../env/SKILL.md).
- Use `<app>.dev.mini` for the main checkout and `<worktree>-<app>.dev.mini` for other worktrees.
- Keep one DNS label before `.dev.mini` so the wildcard certificate covers it.
- Publish only the frontend port as `127.0.0.1:${APP_PORT}:${APP_PORT}`.
- Keep backend services on the Compose network.
- `just watch` writes a checkout-specific route under `/run/traefik-dev` before starting Compose.
- Match the checkout hostname on Traefik's TLS `web` entry point.
- Forward to `http://127.0.0.1:$APP_PORT` using checkout-specific router and service names.
- Set the app's browser origin to `https://<hostname>`.
- Configure the dev server to accept that hostname.
- Overwrite the route on startup instead of relying on a shutdown hook.
- Expect Traefik to return `502` while the backend is offline.

`/run` clears on reboot. For LAN debugging, open the HTTPS URL from a device using Minisforum DNS and the trusted `.mini` CA. Verify HMR through that URL.

## Playwright Hostnames

THE HTTP service for Chromium tests SHALL NOT use `app` as its hostname.

Chromium reads `app` as the HSTS-preloaded `.app` name. It changes `http://app` to `https://app`.

The Playwright error is `page.goto: net::ERR_SSL_PROTOCOL_ERROR`. A trace shows a `307 Internal Redirect` with `Non-Authoritative-Reason: HSTS`.

THE HTTP service SHOULD use a name such as `web`.

## Config Fields

### runtime

Optional top-level field. Sets the container runtime binary.

```yaml
runtime: podman
```

Values: `docker` (default), `podman`.

### type

- Default (`service`): long-running process, stays alive
- `type: oneshot`: runs once then exits

### command

Use a list to pass arguments directly on host and container services. Compose interpolates each item without splitting it.

Host strings require Bash on `PATH` and run with `bash -c`. Container strings split on whitespace.

```yaml
seed:
  docker:
    image: app
  command: ["sh", "-c", "./tasks admin-user && ./tasks seed"]
```

Use `"...${VAR}"` as a whole list item to spread a JSON array of strings into separate arguments. This Compose extension works for host and container commands without a shell. For example, `[pnpm, exec, playwright, test, "...${PLAYWRIGHT_ARGS}"]` accepts `'["--grep", "can save"]'` or `'[]'`.

## Docker Processes

Use `build.context` and `build.dockerfile` for project images. Use `image` with a pinned tag for upstream dependencies:

```yaml
app:
  docker:
    build:
      context: .
      dockerfile: Dockerfile.server
```

THE docker processes MAY reference another process's image by name:

```yaml
seed:
  docker:
    image: app
```

THE docker processes MAY mount volumes:

```yaml
playwright:
  docker:
    build:
      context: .
      dockerfile: Dockerfile.playwright
    run:
      volume:
        - "./test-results:/app/test-results"
```

## Container Init

Set `docker.run.init: true` for file watchers or other processes that need signal forwarding and child reaping:

```yaml
app:
  docker:
    build:
      context: .
      dockerfile: Dockerfile.server
    run:
      init: true
```

Passes `--init=true` to Docker or Podman.

## Build Args

THE docker processes MAY specify `docker.build.args` as a map of Docker build arguments:

```yaml
app:
  docker:
    build:
      context: .
      args:
        NODE_VERSION: "${NODE_VERSION}"
        ENV: "development"
```

Declare each build argument explicitly. Omit `docker.build.args` or use `args: {}` to pass none.

Use a map to interpolate Compose values or a list of `KEY=value` entries and bare names. The build CLI reads bare names from its launching environment.

## CLI Flags

Use `docker.run` for extra Docker or Podman run flags. Use long flag names without `--`. `docker.build.dockerfile` selects the file passed to `--file`.

- Scalars become `--flag=value`.
- Lists repeat the flag.
- `docker.build.args` uses `--build-arg`.
- Maps for `args` and `label` produce `--flag=KEY=value`.
- Use `docker.stop_timeout_secs` for Compose shutdown timing.
- See `compose --help` for orchestration settings.

## Variable Interpolation

Use top-level `env_file` for shared defaults. When launching from Bash, CLI `--env-file` also accepts process substitution (`<(...)`).

Use top-level `sops_file` for shared encrypted runtime values. Use service `sops_file` to scope encrypted values to one service. Compose runs `sops` from `PATH` and decrypts in memory.

Runtime precedence, highest first: service `environment` > service `sops_file` > service `env_file` > CLI `--env-file` > top-level `sops_file` > top-level `env_file` > launching environment.

Build settings and `docker.image` interpolation skip both `sops_file` layers. Undefined variables stay literal.

THE string values SHALL use `${VAR}` syntax (not `$VAR`) for compose-level interpolation.

Interpolation applies to `command` strings and list items, health commands, `environment` values, `docker.image`, `docker.build.context`, `docker.build.dockerfile`, build and run flag values, and `healthcheck.test` arguments.

```yaml
services:
  api:
    docker:
      build:
        context: .
      run:
        publish:
          - "${API_PORT}:${API_PORT}"
    environment:
      API_PORT: "8000"
    command: "uvicorn app:app --port ${API_PORT}"
    healthcheck:
      test: ["curl", "--fail", "http://localhost:${API_PORT}/health"]
      interval_secs: 2
      timeout_secs: 15
```

## Health Checks

Name the shell explicitly when the probe needs shell syntax:

```yaml
healthcheck:
  test: [sh, -c, "pg_isready --username=${POSTGRES_USER}"]
  interval_secs: 2
  timeout_secs: 30
```

Use a plain argument list to run without a shell:

```yaml
healthcheck:
  test: ["curl", "--fail", "http://localhost:${APP_PORT}/health"]
  interval_secs: 1
  timeout_secs: 30
```

## Justfile Recipes

Use the [justfile](files/justfile) to wrap the workflows. Pass Playwright arguments as a JSON array: `just playwright '["--grep", "can save"]'`.
