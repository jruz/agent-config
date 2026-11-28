---
name: env
description: Manage secrets with sops and age encryption. Use when working with env vars and secrets.
---

# Sops + Age Secrets Management

Encrypt secrets in YAML files using sops with age encryption. Secrets are stored encrypted in `.env.{ENV}.yaml` and decrypted to `.env` for local use.

## File Layout

| File              | Purpose                                        | Git tracked |
| ----------------- | ---------------------------------------------- | ----------- |
| `.sops.yaml`      | sops config (encryption rules, age public key) | yes         |
| `.env.{ENV}.yaml` | encrypted secrets per environment              | yes         |
| `.env`            | decrypted dotenv (generated)                   | no          |

## Setup

THE project SHALL add `age`, `nushell` and `sops` to its host dev shell. The masked prompt runs Gum through Nix.

Run env recipes on the host. They need access to the age key, nearby worktrees or host processes.

THE project SHALL have a `.sops.yaml` at the project root using the template in [files/.sops.yaml](files/.sops.yaml).

THE `.gitignore` SHALL include `.env` and SHALL NOT include `.env.{ENV}.yaml`.

THE age private key already exists at `~/.config/sops/age/keys.txt` (sops default). NEVER generate a new key.

THE public key SHALL be extracted with `age-keygen -y ~/.config/sops/age/keys.txt` when creating a new `.sops.yaml`.

## .sops.yaml

THE project SHALL have a `.sops.yaml` at the project root using the template in [files/.sops.yaml](files/.sops.yaml).

THE `encrypted_regex` SHALL match key suffixes that contain sensitive values.

THE `encrypted_regex` SHALL default to `(_KEY|_SECRET|_TOKEN|_EMAIL|_PASSWORD)$`.

WHERE additional suffixes are needed THE developer SHALL extend the regex.

## Just Recipes

Copy [.just/dotenv.just](files/.just/dotenv.just) and [.just/sops.just](files/.just/sops.just) into the project. Merge [files/justfile](files/justfile) into the root `justfile`.

## Scripts

THE project SHALL copy scripts from [files/scripts/](files/scripts/).

Keep worktrees under a shared projects directory. Port setup scans nearby `.env` files for reserved `*_PORT` values and assigns an OS-selected port to `APP_PORT`. Port cleanup stops TCP listeners on `APP_PORT`.

Set up the [Nushell skill’s test runner](../nushell/SETUP.md) to discover the bundled `.test.nu` files. With the [Tools skill](../tools/SKILL.md), run them using `just tools::test`.

## Workflow

1. `just sops::set-value dev KEY VALUE` sets an individual key.
2. `just sops::set-prompt dev KEY` prompts for a sensitive value with masked typing.
3. `just dotenv::setup` decrypts the development env file and assigns a worktree port.
4. `just dotenv::show` displays the SOPS-generated `.env` with secret values masked.
5. `just sops::run-test 'command'` runs a command with the test environment.
6. `just sops::sync-check` verifies that all environment files have matching keys.
7. `just sops::rename-key OLD_KEY NEW_KEY` renames a key across all environment files.

## Passwords

THE project SHALL generate passwords with `just sops::generate-passphrase ENV KEY`.

EACH environment SHALL have a unique password per service.

## Key Rules

- NEVER read `.env`, `.env.*`, or `~/.config/sops/age/keys.txt`
- NEVER commit `.env` — only `.env.{ENV}.yaml` (encrypted) is tracked
- NEVER log or print secret values
- NEVER modify `encrypted_regex` in `.sops.yaml` or inside `.env.{ENV}.yaml` files — only the user changes encryption patterns
- NEVER modify `SECRET_PATTERN` in `scripts/dotenv-show.nu` — only the user changes masking patterns
- `just check` SHOULD call `just sops::sync-check`.
- `just setup` SHOULD call `just dotenv::setup`.
