# TypeScript Setup

Follow the [template skill](../template/SKILL.md) to create projects and sync files from [template-ts](https://github.com/jruz/template-ts).

For Next.js projects, follow the [Next.js setup](../nextjs/SETUP.md).

## Package Manager

- Use `sandbox pnpm` for dependencies, tooling, and running apps.
- Use `sandbox bun` only for scripts and script tests.
- Add libraries with `sandbox pnpm add --save-exact`.
- Declare every imported package explicitly.
- Pin versions in `engines`, never `packageManager`.
- When pnpm reports ignored builds, add each package to `allowBuilds` in `pnpm-workspace.yaml` as `false`.
- Use `true` only if the package fails without its build step.
