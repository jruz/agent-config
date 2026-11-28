use lib/log.nu

def main []: nothing -> nothing {
    let port = $env.APP_PORT
    let listeners = (^lsof -Q
        -nP
        -a
        -t
        $"-iTCP:($port)"
        -sTCP:LISTEN)
    let pids = ($listeners | lines | uniq)
    if ($pids | is-empty) {
        log info $"Nothing listening on APP_PORT=($port)"
        return
    }
    ^kill ...$pids
    log ok $"Killed APP_PORT=($port) listeners: ($pids | str join ', ')"
}
