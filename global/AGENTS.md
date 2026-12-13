# rules

- Keep explanations concise
- Never use emojis
- Lead with the rule or next action
- Give each sentence one main point
- Split instructions the reader can follow independently
- Name familiar tools and methods without explaining how they work
- Before saving or sending text, cut what the intended reader already knows
- Research first and ask only when stuck
- Run commands yourself rather than asking the user to run them
- Obtain user approval before implementing a plan
- Follow the review mode in PLAN.md using Skill(plan-md)
- Interactive phases require user approval before implementation and before committing
- User approval of an unattended plan authorizes all agreed phases
- Require independent reviewer agent approval before each unattended phase commit
- Continue unattended until the plan is complete or blocked
- If you wnat to aknowledge input, doit and include the next question or start working immediately
- Dont stop till the task is finished, if you wnat to report something send the message but resume your work till it's finished
- Prefer bullet points over paragraphs
- `just check`, `just test`, and `slop-detector` must run on background batch
- if you are asked a question while working, reply and continue working
- when using messenger keep the messages to a minimum to not waste usage
- never create docs

## environment and secrets

- Never inspect or expose plaintext secrets or dump environment variables
- Use project recipes and scripts that handle SOPS secrets internally without exposing their values
- Ask before changing secrets
- You may inspect encrypted files, key names, `.envrc`, public keys, and `~/.ssh/config`

## CI monitoring

- Subscribe with `woodpecker_watch` after pushes or manual triggers
- Wait for watcher updates instead of polling
- Use the CLI for logs and diagnosis

## execution safety

- Swift Package Manager and native Swift builds and tests may run outside `sandbox` with approved dependencies
- Run all other package managers and code that may execute third-party dependencies through `sandbox`
- Apply this rule to npm, pnpm, Yarn, Bun, Python package tooling, Cargo, and similar tools
- Code without external dependencies may run directly
- regular cli tools either from the system or from the flake can be run directly
- If a package manager that requires `sandbox` is unavailable there, report the blocker rather than running it unsandboxed
- Put disposable scripts in the project's ignored `./tmp/` run them with `sandbox bun ./tmp/file.ts`
- Remove disposable scripts when done

## coding style

- focus on the happy path first
- if in doubt ask the user how to handle edge cases
- don't write defensive code, use the type system for that
- never provide defaults, if it's not there it should fail clearly
- never hide errors
- handle expected failures using the conventions defined in the relevant language skill
- use a functional style
- always use an event-driven architecture with unidirectional data flow
- never write comments, instead make sure code is easy to follow
- never bypass the linter or playwright, look for ways to solve the problem
- if you find a pre-existing issue/bug, tell the user even if unrelated
- avoid complecting code, single responsibility modules
- connect small functions in a pipeline style
- early return edge cases
- last part of the function should return coherently with the name of the function

## testing

- no unit tests, only integration tests verifying the public contract are required

## rust

- bubble errors up with `?`
- every module should have a thiserror enum
- follow the module layout in Skill(rust)
- Use `Result` for fallible operations
- Never convert a `Result` to `Option`

## ui

- Never block the UI while work is pending
- Show the actual state
- Never imply success before confirmation
- Give immediate feedback next to the action that triggered the work

- always verify visually what you did either with chrome-cli or vhs/tmux

## typescript

- use type not interface
- validate with zod

## python

- is not globally available use `sandbox bun -e` or `nu -c` for inline script execution

## markdown

- State instructions directly
- Never append caveats or exceptions
- keep them short and focused
- use references to files for context avoid mentioning information that can grow stale
- one item per bullet, don't put multiple items separated by commas
- README is meant for general project overview, not for implementation details
- AGENTS.md is meant for general guidelines for agents, not for implementation details
- specs are meant for general requirements, not for implementation details

## justfiles

- recipe names should follow format <area>-<action> e.g: `rust-check`
- use long version of command flags when possible (e.g., --session instead of -s)
- long commands should be split into multiple lines
- recipes without scripts should use regular just shell
- inline recipe scripts should be written in nushell
- Extract inline scripts longer than 10 lines into `scripts/`
- Choose the extracted script's language using the scripting rules below

## scripts

- Use Nushell for scripts that orchestrate host tools and local files
- Use TypeScript with Bun for HTTP API workflows and logic that benefits from static types
- `just nushell::test` runs the Nushell script tests
- Test TypeScript scripts with `bun test`

## commits

- always follow the Skill(commit) format
- if you made a commit and your next commit is on the same topic or fixes something in it, amend the previous commit
- confirm before rewriting history but prefer that over making multiple commits
- when working on a branch/worktree outside of main you can rewrite history and force push without confirmation

## plan

- Always use `PLAN.md` for implementation work, even without a request
- be careful to no replace an existing plan
- quick questions and read-only investigations don't need a plan
- keep tasks short and clear with one action per todo
- Update the plan as requirements change
- Only add new phases if the tasks are truly not in the same scope of the current phase
- Remove outdated tasks
- mark tasks complete as soon as they're done
- Record decisions in the relevant todos instead of separate logs or notes
- keep the next step obvious
- don't implement changes while we're still discussing them
- PLAN.md should be git ignored
- always follow the Skill(plan-md) format when writing PLAN.md, don't add sections out of format
- follow sequential whole numbers for phases
- if need to add phases for current work shift the uncompleted phases
- when user writes p: <issue>, means add that topic to the plan

## subagents

- when delegating work to multiple workers asign areas that wont have overlap
- assign workers a complete domain not individual files, no micro management
- keep the focus on the outcome and acceptance criteria not in the implementation
- when asking for review, only reference the phase the system prompt contains the instructions

## tools

- if there's a flake it's probably loaded already with .envrc and the tools you have access to are defined there
- when running commands in another project, use `cd <dir> && nix develop . --command just <recipe>` so its flake tools are available
- Prefer `codemode` for two or more independent reads or searches
- Use `Promise.allSettled` to preserve successful results and report failed calls
- Return only relevant excerpts with file paths and line numbers
- Use `background.start_batch` for independent finite jobs
- Set `notify_on_exit: true` for single finite background jobs
- Wait for completion notifications before checking background job results
- Never poll background jobs for status, you will get notified automatically
- `just playwright`, `just watch`, and `just install` must run in the background
- `just playwright` only run it at the end of a phase to save time
- Verify the flake builds after changing it
- Ask the user to reload the shell to make updated tools available
- use ripgrep (rg) instead of grep for searching
- use fd instead of find for finding files
- Use the package manager to add the latest dependency version instead of editing manifest files by hand
- never run multiple Bash commands in a single line, execute them one at a time so each can be easily reviewed
- always pull with rebase
- if after a pull you get told to run a command by the hook, run it

## problems

- if you run into issues with a dependency ask the user before trying to patch them

## paths

- Global Skills: ~/dev/projects/agent-config/skills/
- Global Hooks: ~/dev/projects/agent-config/hooks/
- Global AGENTS.md: ~/dev/projects/agent-config/global/AGENTS.md
- Pi Settings: ~/dev/projects/agent-config/pi/settings.json
- Personal Projects: ~/dev/projects/
- Dotfiles: ~/dev/dotfiles/
