mod ts '.just/ts.just'
mod bun '.just/bun.just'
mod markdown '.just/markdown.just'
mod nix '.just/nix.just'
mod nushell '.just/nushell.just'

mod tools '.just/tools.just'

import '.just/parallel.just'

root := justfile_directory()

setup:
    direnv allow
    just git-hooks
    just ts::install

fix:
    just parallel \
        nix::fix \
        nushell::fix \
        ts::fix \
        markdown::fix

check:
    just parallel \
        ci-check \
        nix::check \
        nushell::check \
        ts::check \
        markdown::check

test:
    just parallel \
        ts::test \
        bun::test \
        nushell::test

ci-check:
    woodpecker-cli lint .woodpecker/

link:
    just link-agy
    just link-codex
    just link-claude
    just link-pi

link-agy:
    mkdir --parents ~/.gemini/config ~/.gemini/antigravity-cli
    ln -sfnT {{ root }}/hooks ~/.gemini/config/hooks
    ln -sfnT {{ root }}/agy/config.json ~/.gemini/config/config.json
    ln -sfnT {{ root }}/agy/hooks.json ~/.gemini/config/hooks.json
    ln -sfnT {{ root }}/agy/mcp_config.json ~/.gemini/config/mcp_config.json
    ln -sfnT {{ root }}/agy/settings.json ~/.gemini/antigravity-cli/settings.json
    ln -sfnT {{ root }}/skills ~/.gemini/config/skills
    ln -sfnT {{ root }}/global/AGENTS.md ~/.gemini/config/AGENTS.md

link-pi:
    stow --target ~/.pi/agent pi

link-codex:
    mkdir --parents ~/.codex ~/.agents
    rm --force ~/.codex/hooks
    ln -sfnT {{ root }}/hooks ~/.codex/hooks
    ln -sfnT {{ root }}/codex/hooks.json ~/.codex/hooks.json
    ln -sfnT {{ root }}/skills ~/.codex/skills
    ln -sfnT {{ root }}/skills ~/.agents/skills
    ln -sfnT {{ root }}/global/AGENTS.md ~/.codex/AGENTS.md

link-claude:
    ln -sfnT {{ root }}/agents ~/.claude/agents
    ln -sfnT {{ root }}/commands ~/.claude/commands
    ln -sfnT {{ root }}/hooks ~/.claude/hooks
    ln -sfnT {{ root }}/skills ~/.claude/skills
    ln -sfnT {{ root }}/claude/settings.json ~/.claude/settings.json
    ln -sfnT {{ root }}/global/CLAUDE.md ~/.claude/CLAUDE.md
    ln -sfnT {{ root }}/output-styles ~/.claude/output-styles
    ln -sfnT {{ root }}/keybindings.json ~/.claude/keybindings.json

claude-migrate OLD_PATH NEW_PATH:
    bun scripts/migrate-project.ts {{ OLD_PATH }} {{ NEW_PATH }}

codex-config-sync:
    bun scripts/codex-config-sync.ts

git-hooks:
    git config --local core.hooksPath .githooks
