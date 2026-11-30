---
name: nextjs
description: Build and configure Next.js applications. Use when creating Next.js apps, editing next.config.ts, configuring App Router or API proxies, setting up development hosts, or debugging HMR failures and repeated page reloads.
---

# Next.js

## Authority

This skill and its supporting files represent the validated Next.js configuration and are the source of truth when comparing a project against this profile. Supporting files own configuration details; this document owns integration and workflow.

- Use this profile rather than the generic TypeScript tooling profile.
- Follow the [TypeScript coding rules](../typescript/SKILL.md).
- Identify project deviations explicitly without treating them as part of this profile.
- Obtain user confirmation before introducing or retaining a project deviation.
- Keep confirmed deviations scoped to the project unless the user approves changing the shared profile.

For project setup follow [SETUP.md](SETUP.md).

## Dependency changes

- Maintain this profile independently from the generic TypeScript profile.
- Keep `next` and `@next/eslint-plugin-next` on the same exact version.
- Keep `oxlint` and `@oxlint/plugins` on the same exact version.
- Keep TypeScript within `oxlint-tsgolint`'s supported range.
- Check all bundled plugins' peer ranges, not only the framework package's peers.
- Build the sandbox image from `Dockerfile.node` using the `engines` pins.
- Match `@playwright/test` to the Playwright image version.
- Do not override peers, patch dependencies, or disable framework rules to force an upgrade.
- Inspect outdated dependencies before upgrades and follow the supporting installation policies.
- Run checks, tests, a production build, and browser verification after upgrades.

## Development and deployment integration

Use [next.config.ts](files/next.config.ts) and the [justfile](files/justfile) as the baseline; confirm project-specific changes before applying them.

- For `*.dev.mini` LAN access, follow the [Compose skill's Minisforum setup](../compose/SKILL.md#minisforum-lan-debugging).
- Add other trusted development browser hostnames only when required.
- Use hostnames without schemes or ports for allowed development origins.
- Do not use a global wildcard or disable origin checks.
- Restart the development server after configuration changes.
- Do not treat development-origin configuration as production CORS or authorization.
- Keep backend URLs server-side when proxying API requests.
- Configure backend write-origin validation separately using the browser's full origin.
- Select deployment output mode according to the deployment target.

Origin approval and server binding are separate requirements. Rejected HMR handshakes can cause repeated reloads even when page requests return HTTP 200.

## Verification

- Run application checks and Playwright after changes.
- Open the app using its actual development hostname, not only localhost.
- Confirm the HMR WebSocket connects successfully.
- Confirm API requests reach the backend.
- Check that navigation stays stable without repeated reloads.
- Check the browser console for blocked-origin messages.
- Verify HMR on the development server rather than relying on production-only tests.
- Use browser accessibility testing alongside static lint checks.

Reference: [Next.js allowedDevOrigins](https://nextjs.org/docs/app/api-reference/config/next-config-js/allowedDevOrigins).
