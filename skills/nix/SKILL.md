---
name: nix
description: Lint and format Nix files. Use when adding nix linting or working with nix flakes.
---

# Nix

Lint and format Nix files with statix, deadnix, and nixfmt.

## Setup

- Add the lint packages shown in [flake.nix](flake.nix) to the development shell.
- Add `nushell` to the development shell.
- Copy the [shared module](files/.just/nix.just) to `.just/nix.just`.
- Add `mod nix '.just/nix.just'` to the root `justfile`.
- `just nix::check` belongs in the aggregate `check` recipe.
- `just nix::fix` belongs in the aggregate `fix` recipe.
