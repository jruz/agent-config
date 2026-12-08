---
name: jujutsu
description: Use Jujutsu (jj) to inspect, split, review, and manage changes and bookmarks.
---

# Jujutsu

- Inspect work with `jj status` and `jj log`.
- Review a change with `jj show <change>`.
- Prefer change IDs over commit IDs when referring to changes.
- Split changes by file with `jj split <paths> -m "<description>"`.
- Use `jj split --interactive` to select parts of files.
- Switch to a change with `jj edit <change>` before running checks.
- Run the project checks and Playwright where required.
- Describe a finished change with `jj describe -m "<description>"`.
- Start a new working change with `jj new`.
- Check bookmark positions and remote changes before pushing.
- Git hooks do not run for `jj` commands.
- Use `jj help <command>` for command details.

## Amend an earlier change

To review a fix separately before folding it into an earlier change:

1. Make the fix in a new change.
2. Review it with `jj diff`.
3. Run `jj squash --into <change>`.
4. Check the amended change and its descendants.

To edit the earlier change directly:

1. Run `jj edit <change>`.
2. Edit the files and run the required checks.
3. Run `jj describe -m "<description>"` if the description needs updating.
4. Return to the later change with `jj edit <change>`.

Jujutsu snapshots the edits into the selected change and rebases its descendants.
Confirm before rewriting published history according to the commit guidelines.
