use lib/log.nu

const SECRET_PATTERN = '(_SECRET|_PASSWORD|_TOKEN|_KEY|_EMAIL)$'

export def mask-secrets []: string -> table<key: string, value: string> {
    ($in
        | lines
        | parse --regex '^(?<key>[^=#]+)=(?<value>.*)$'
        | update value {|entry|
            if $entry.key =~ $SECRET_PATTERN { '***' } else { $entry.value }
        })
}

# Show this worktree's .env with secret values masked.
def main []: nothing -> nothing {
    let entries = (open --raw .env | mask-secrets)
    if ($entries | is-empty) {
        log warning 'No entries found in .env'
        return
    }
    let width = ($entries | get key | str length | math max)
    for entry in $entries {
        log info $"  ($entry.key | fill --width $width)  ($entry.value)"
    }
}
