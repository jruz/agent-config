use lib/log.nu

export def reserved-ports [projects: path, local: path]: nothing -> list<int> {
    (glob ($projects | path join '{*,*/*}/.env')
        | where $it != $local
        | each {|file| open --raw $file | lines | parse --regex '^\w+_PORT=(?<port>\d+)$' }
        | flatten
        | get port
        | into int)
}

export def assign-port [reserved: list<int>]: nothing -> int {
    mut candidate = (port)
    while $candidate in $reserved {
        $candidate = (port)
    }
    $candidate
}

export def with-port [port: int]: string -> string {
    ($in
        | lines
        | where not ($it | str starts-with 'APP_PORT=')
        | append $"APP_PORT=($port)"
        | to text)
}

# Assign this worktree an APP_PORT in .env that no other project worktree uses.
def main []: nothing -> nothing {
    let local = (pwd | path join '.env')
    let dotenv = (open --raw $local)
    let reserved = (reserved-ports (pwd | path dirname --num-levels 2) $local)
    let port = (assign-port $reserved)
    $dotenv | with-port $port | save --force $local
    log info $"APP_PORT=($port)"
}
