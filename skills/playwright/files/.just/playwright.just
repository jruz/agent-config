set working-directory := '..'

[positional-arguments]
run *ARGS:
    #!/usr/bin/env nu
    use {{ quote(justfile_directory() / 'scripts/container-versions.nu') }}
    def --wrapped main [...args: string]: nothing -> nothing {
        mkdir test-results playwright/screenshots
        load-env (container-versions)
        $env.REVISION = (^git rev-parse HEAD | str trim)
        $env.PLAYWRIGHT_ARGS = ($args | to json --raw)
        ^compose run --config compose.playwright.yaml
    }

update-snapshots:
    just playwright::run --update-snapshots
