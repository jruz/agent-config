# Woodpecker Setup

Copy [files/.woodpecker/](files/.woodpecker/) into the repository root.

For deployment pipelines, follow [Nomad setup](../nomad/SETUP.md). For Rust CLI releases, sync from [template-rs](https://github.com/jruz/template-rs) using the [template skill](../template/SKILL.md).

## Repo Settings

| Project type | Settings file                                                                  | Secret         |
| ------------ | ------------------------------------------------------------------------------ | -------------- |
| JavaScript   | [files/woodpecker-settings.js.yaml](files/woodpecker-settings.js.yaml)         | None           |
| Rust CLI     | [files/woodpecker-settings.rust.yaml](files/woodpecker-settings.rust.yaml)     | `GITHUB_TOKEN` |
| Next.js      | [files/woodpecker-settings.nextjs.yaml](files/woodpecker-settings.nextjs.yaml) | `SOPS_AGE_KEY` |

1. Copy the settings file for the project type to `woodpecker-settings.yaml` and replace `REPO_NAME`.
2. `woodpecker-settings plan`
3. `woodpecker-settings apply`

## Required Checks

Require the relevant `ci/woodpecker/pr/*` checks through the [github skill](../github/SKILL.md).

## Linting

- `just tools::check` validates workflows using the [tools](../tools/SKILL.md) skill.
- Keep `woodpecker-cli` in the shared `.tools` shell, not in the root flake.
