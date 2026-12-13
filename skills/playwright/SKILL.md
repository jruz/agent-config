---
name: playwright
description: Add containerized Playwright to a project, write E2E tests, debug failures, or update screenshot baselines.
---

# Playwright

Use [setup](SETUP.md) to install the [project files](files/).
Run tests through the [just module](files/.just/playwright.just).

## Write tests

| Verify                                 | Example                                              |
| -------------------------------------- | ---------------------------------------------------- |
| HTTP responses by route                | [Server test](files/playwright/server/index.spec.ts) |
| Rendered HTML and interactions by view | [Client test](files/playwright/client/index.spec.ts) |

- Import `test` from the [shared fixture](files/playwright/fixtures.ts).
- Check redirect status and location without following the redirect.
- Test keyboard navigation and user-visible errors.
- Test prerendered content with JavaScript disabled.
- Isolate mutable data per test so parallel workers cannot affect each other.
- Seed starting states through an API before each action.
- Split long workflows instead of increasing timeouts.

## Debug failures

- `just playwright::run --project mobile-small` selects one [project](files/playwright.config.ts).
- Inspect the trace and screenshots in `test-results/`.
- Keep the HTTP hostname `web` because Chromium can upgrade `http://app` to HTTPS because of HSTS.
- Stabilize dynamic content with [screenshot styles](files/playwright/screenshot.css).
- Investigate every visual difference before updating baselines.
- `just playwright::update-snapshots` refreshes baselines after intentional changes.
- Review the changed images before committing them.
