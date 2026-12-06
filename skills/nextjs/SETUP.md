# Next.js Setup

Merge the [files/](files/) templates into the repository root without removing project-specific configuration. Resolve conflicts using the [authority rules](SKILL.md#authority). Drop `.template` from destination filenames; the suffix keeps template imports out of the agent-config repository's own tooling.

| File                                                         | Purpose                               |
| ------------------------------------------------------------ | ------------------------------------- |
| [package.json](files/package.json)                           | Dependencies and runtime requirements |
| [pnpm-workspace.yaml](files/pnpm-workspace.yaml)             | Package installation policies         |
| [tsconfig.json](files/tsconfig.json)                         | TypeScript configuration              |
| [.oxlintrc.json](files/.oxlintrc.json)                       | Lint configuration                    |
| [.oxlint/](files/.oxlint/)                                   | Local lint rules and tests            |
| [.oxfmtrc.json](files/.oxfmtrc.json)                         | Formatting                            |
| [knip.json](files/knip.json)                                 | Unused-code analysis                  |
| [vitest.config.ts.template](files/vitest.config.ts.template) | Test configuration                    |
| [next.config.ts](files/next.config.ts)                       | Framework configuration               |
| [justfile](files/justfile)                                   | Root recipes                          |
| [.just/](files/.just/)                                       | TypeScript, Bun, and Next.js recipes  |
| [.githooks/pre-push](files/.githooks/pre-push)               | Push validation                       |
| [flake.nix](files/flake.nix)                                 | Development environment               |
| [.envrc](files/.envrc)                                       | Environment loading                   |
| [.gitignore](files/.gitignore)                               | Git exclusions                        |
| [Dockerfile.node](files/Dockerfile.node)                     | Sandbox runtime image                 |
| [scripts/sandbox.nu](files/scripts/sandbox.nu)               | Sandbox wrapper                       |
| [scripts/lib/](files/scripts/lib/)                           | Script logging and output             |

- Copy supporting files with their directory structure intact, including hidden files.
- Follow the [TypeScript package manager rules](../typescript/SETUP.md#package-manager).
- `just setup` enables the hook and installs dependencies.
- Configure the browser-test recipe using the [Playwright skill](../playwright/SKILL.md) before pushing.
- Use this profile's test package pin.
- Match package engine requirements to the sandbox runtime versions.
- After changing the project flake or `.envrc`, wait for confirmation that the shell was reloaded.
- Require `sandbox pnpm peers check` to pass after installing.
- Adapt Knip entries to the project's scripts and browser tests.
- Remove unmatched Knip patterns.
- Use CSS modules for presentation.
- Use native element attributes for dynamic values.
- Run validation recipes in CI, including browser tests and linting, alongside Next.js builds.

## Stylelint

For projects that lint CSS with Stylelint:

- `sandbox pnpm add --save-dev --save-exact stylelint stylelint-config-standard` installs the linter and its base config.
- Copy the [Stylelint config](files/.stylelintrc.json) to `.stylelintrc.json`.
- Copy the [CSS module](files/.just/css.just) to `.just/css.just`.
- Add `mod css '.just/css.just'` to the root `justfile`.
- `just css::check` belongs in the aggregate `check` recipe.
- `just css::fix` belongs in the aggregate `fix` recipe.

## Dependency Automation

Follow the [Renovate skill](../renovate/SKILL.md) and copy [nextjs.renovate.json](../renovate/files/nextjs.renovate.json) to the project root as `renovate.json`. Keep the compatibility checks in [SKILL.md](SKILL.md#dependency-changes) as merge gates.
