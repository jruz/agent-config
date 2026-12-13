# Add Playwright

Start in a Git project with an application Dockerfile. Use Podman with the [Compose CLI](../compose/SKILL.md), Nushell and just.

1. Copy the contents of [files/](files/) into the project root including hidden files without overwriting existing files.
2. Keep exact versions in [package.json](files/package.json) for the [container build](files/scripts/container-versions.nu).
3. Run `sandbox pnpm install --lockfile-only`.
4. Match the web health check and test port in [compose.playwright.yaml](files/compose.playwright.yaml) to the application's wget endpoint.
5. Adapt the [server](files/playwright/server/index.spec.ts) and [client](files/playwright/client/index.spec.ts) assertions to the landing page.
6. `just playwright::update-snapshots` creates the first baselines.
7. Review and track `playwright/screenshots/`.
8. `just playwright::run` verifies the setup.
