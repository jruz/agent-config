---
name: tools
description: Install shared configuration validators in a separate Nix shell. Use when adding .tools, just tools::check, tools::test or tools::fix, or local configuration linting outside CI.
---

# Tools

Each tool has its own module in [files/.tools/](files/.tools/), wired up by [files/.tools/justfile](files/.tools/justfile).
Packages live in [files/.tools/flake.nix](files/.tools/flake.nix).

## Install

- Review the project's development shell and checks.
- Propose which tools should stay in the main shell and which should go in `.tools/`.
- Ask the user to confirm the split before adding or moving tools.
- Copy `files/.tools/` into the project root with `cp --recursive --dereference`.
- Copy [files/.just/tools.just](files/.just/tools.just) into `.just/tools.just`.
- Add `mod tools '.just/tools.just'` to the root justfile.
- Copy [the shared Nushell test runner](../nushell/files/scripts/nushell-test.nu) to `scripts/nushell-test.nu`.
- Delete modules for validators you do not want in `.tools`.
- Keep the Oxfmt module in `.tools/` only for Rust projects.
- Remove migrated validators from the main shell and its check and fix recipes.
- Delete each deleted module's `mod` line, `check` and `fix` calls, and flake packages.
- Delete `fix` from `.tools/justfile`, `.tools/flake.nix` and `.just/tools.just` when no module has a `fix`.
- Delete `nu-lint.toml` when the `nushell` module is deleted.
- Preserve existing project-specific Nushell rules when merging `nu-lint.toml`.
- Keep `tools::check`, `tools::test` and `tools::fix` out of aggregate recipes and CI.
- Keep packages for `.tools`-only validators out of the main development shell.
- Keep `VERSION` in `.tools/renovate.just` equal to the Renovate runner image pin.

## Markdown

- Copy the [default config](files/.markdownlint-cli2.jsonc) to the project root for new setups.
- Preserve the project's existing Markdown lint rules.
- Add `markdownlint-cli2` to the main development shell to run Markdown in CI.
- Copy the [shared module](files/.just/markdown.just) to `.just/markdown.just` for the main shell.
- Add `mod markdown '.just/markdown.just'` to the root `justfile` for the main shell.
- `just markdown::check` belongs in the aggregate `check` recipe for the main shell.
- `just markdown::fix` belongs in the aggregate `fix` recipe for the main shell.

## TOML

- Use the [Taplo module](files/.tools/toml.just) to lint and format TOML files.
- Preserve the project's existing Taplo config.
- Remove the TOML module from `.tools` for projects that do not need TOML checks.

## YAML

- Copy the [default config](files/.yamllint.yaml) to the project root for new setups.
- Preserve the project's existing YAML lint rules.
- Remove the YAML module from `.tools` for projects that do not need YAML linting.

## Verify

- `just tools::fix` applies fixes.
- Inspect the diff.
- `just tools::check` validates the configuration.
- `just tools::test` discovers named Nushell tests in `*.test.nu` files.
- `just tools::renovate-dry-run` previews lookups in `tmp/renovate-dry-run.log`.
- Inspect the dry-run log.
- Validators report missing required configuration rather than hiding errors.
- Confirm the main `check` recipe does not invoke this module.
