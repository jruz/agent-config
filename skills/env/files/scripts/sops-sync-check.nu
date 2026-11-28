use lib/log.nu

export def env-keys [file: path]: nothing -> list<string> {
    open $file | columns | where $it != 'sops'
}

export def missing-keys [files: list<path>]: nothing -> table<key: string, missing_from: list<path>> {
    let env_files = ($files | each {|file| {file: $file, keys: (env-keys $file)} })
    ($env_files
        | get keys
        | flatten
        | uniq
        | sort
        | each {|key|
            {key: $key, missing_from: ($env_files | where $key not-in $it.keys | get file)}
        }
        | where ($it.missing_from | is-not-empty))
}

# Check that every SOPS env file defines the same keys.
def main []: nothing -> nothing {
    let files = (glob '.env.*.yaml' | sort)
    if ($files | length) < 2 {
        log error 'Expected at least two .env.*.yaml files'
        exit 1
    }
    let missing = (missing-keys $files)
    if ($missing | is-empty) {
        log ok 'All env files have the same keys'
        return
    }
    for entry in $missing {
        let names = ($entry.missing_from | path basename | str join ', ')
        log error $"($entry.key) missing from: ($names)"
    }
    exit 1
}
