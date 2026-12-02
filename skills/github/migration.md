# Codeberg to GitHub migration

A migration request is the approval. Do not ask questions, including confirmations required by the referenced skills, except before overwriting an existing destination, rewriting history, or when a missing value cannot be read from the repository.

Preserve application data and never print credentials, raw webhook responses, or webhook URLs: Woodpecker hook URLs can contain tokens.

## Prepare

1. Inspect `git status --short --branch`, `git remote -v`, local branches, tags, CI configuration, deployment settings, and forge-specific references.
2. Read the repository name, visibility, description, and topics from `codeberg-settings.toml`.
   - Ask only if the required information is missing.
3. Fetch the source remote.
   - Use the source default branch as the destination default.
   - Keep local-only commits, including work from open PRs, off the destination default branch.
4. Preserve uncommitted work while migrating the default branch, all tags, and open PR branches.
5. Check whether the GitHub plan supports branch protection for a private repository.
   - Report any limitation before cutover.

## Migrate

1. Rename the old remote with `git remote rename origin codeberg`.
2. Create the destination with `gh repo create jruz/REPO --private --source . --remote origin`.
   - `github-settings.json` sets the final visibility.
3. Activate the repository in Woodpecker and apply the settings file for the project type following the [Woodpecker skill](../woodpecker/SKILL.md).
4. For Rust CLI projects, sync release files from [template-rs](https://github.com/jruz/template-rs) using the [template skill](../template/SKILL.md).
5. Verify the commit list and diff before pushing the default branch, tags, and open PR branches.
   - A push may deploy to production.
6. Apply `github-settings.json` following the [GitHub skill](SKILL.md), using the values from `codeberg-settings.toml`.

## Verify

1. Verify the pipeline for the pushed commit succeeds.
   - The first push webhook to an empty repository can arrive minutes late.
   - Check `gh api repos/jruz/REPO/hooks/HOOK_ID/deliveries` before assuming CI is broken.
2. Verify production deployment and its revision match the pushed commit where applicable.
3. Open GitHub pull requests for the migrated open pull request branches.
   - Verify PR checks, preview revisions, and cleanup where applicable.
4. Confirm `github-settings plan` reports the settings are up to date.

## Clean Up

1. Run `codeberg repo edit --repo OWNER/REPO --private true` using the original Codeberg repository name.
2. Verify privacy with `codeberg repo view --repo OWNER/REPO`.
3. Run `codeberg repo edit --repo OWNER/REPO --archived true`.
4. Verify privacy and archive status with `codeberg repo view --repo OWNER/REPO`.
5. Remove the `codeberg` remote after both settings are verified.
6. Report anything not migrated or verified, including issues, releases, and other forge-only data.
