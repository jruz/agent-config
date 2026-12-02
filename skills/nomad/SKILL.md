---
name: nomad
description: Deploy web apps to Nomad from Woodpecker CI. Use when adding Dockerfiles, Nomad jobs, PR preview deployments, production deploys, or querying Nomad workload logs.
---

# Nomad

Deploy web projects as Nomad jobs built and submitted by Woodpecker.

For project setup follow [SETUP.md](SETUP.md).

## Templates

| File                                                                   | Purpose                                                                                 |
| ---------------------------------------------------------------------- | --------------------------------------------------------------------------------------- |
| [files/.woodpecker/check.yml](files/.woodpecker/check.yml)             | Run checks and unit tests on main pushes, manual runs, and PRs                          |
| [files/.woodpecker/playwright.yml](files/.woodpecker/playwright.yml)   | Run E2E tests on main pushes, manual runs, and PRs                                      |
| [files/.woodpecker/build-main.yml](files/.woodpecker/build-main.yml)   | Build production images with Podman                                                     |
| [files/.woodpecker/build-pr.yml](files/.woodpecker/build-pr.yml)       | Build PR images with Podman                                                             |
| [files/.woodpecker/deploy-main.yml](files/.woodpecker/deploy-main.yml) | Push images and deploy production after checks, Playwright, and build                   |
| [files/.woodpecker/deploy-pr.yml](files/.woodpecker/deploy-pr.yml)     | Push the commit image and deploy an isolated PR job after checks, Playwright, and build |
| [files/.woodpecker/cleanup-pr.yml](files/.woodpecker/cleanup-pr.yml)   | Purge the PR job on close without build dependencies                                    |
| [files/nomad-main.hcl](files/nomad-main.hcl)                           | Production job with Traefik routing and an HTTP health check                            |
| [files/nomad-pr.hcl](files/nomad-pr.hcl)                               | Isolated preview job without production storage                                         |
| [files/Dockerfile.rust](files/Dockerfile.rust)                         | Multi-stage: nix build + debian-slim runtime for Rust web apps                          |
| [files/Dockerfile.gleam](files/Dockerfile.gleam)                       | Multi-stage: nix build + erlang-alpine runtime for Gleam apps                           |
| [files/Dockerfile.static](files/Dockerfile.static)                     | Multi-stage: nix build + static-web-server for static sites                             |

## Deployment

- Use `registry.jruz.io/jruz/<repository>` for images.
- Deploy immutable commit-SHA tags.
- Keep `main` as an additional production image tag.
- Match the workflow structure in `~/dev/projects/tools/.woodpecker/` and `~/dev/projects/jruz.io/.woodpecker/`.
- Use the preview templates to skip Renovate preview builds and deploys.
- Keep PR checks and Playwright enabled.
- Filter on `CI_COMMIT_SOURCE_BRANCH`, not the author or target branch.
- Keep PR cleanup separate so closing a PR does not depend on successful checks or builds.
- Set unique PR job IDs and names through the Nomad JSON output before submitting the job.
- Keep persistent production volumes out of PR jobs.
- Add application-specific seeding only when needed.

## Configuration

- Deploy production with `.env.prod.yaml` and PRs with `.env.dev.yaml`, decrypted with the `SOPS_AGE_KEY` repo secret and passed as a Nomad `-var-file`.
- Keep `-hcl2-strict=false` so env file keys the job does not declare, such as `APP_PORT`, are ignored instead of rejected.
- Declare a `variable` and add an `env` entry in the Nomad job for each env file key the container needs.
- Pass the 7-character commit as `-var="REVISION=..."` after `-var-file` so it overrides the env file and reaches the container as `REVISION`.
- Serve `GET /revision` for the Nomad health check.
- Read `REVISION` at request time and return it as plain text.

## Server Logs (Grafana/Loki)

- Use the project's log-query recipes for Nomad workloads.
- Inspect the actual Loki labels before constructing a selector.
- Require an explicit result limit.
- Require an explicit lookback window.
- See `~/dev/projects/weather/scripts/logs-query.ts` for a query implementation.
- See `~/dev/projects/weather/justfile` for log recipes.
