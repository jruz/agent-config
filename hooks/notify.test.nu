use std/assert
const HOOKS = path self | path dirname
const MOCK = path self | path dirname | path join notify.mock.nu
const ISOLATED = [
    HC_TERMINAL_ID
    TMUX
    TMUX_PANE
    ZELLIJ_SESSION_NAME
    ZELLIJ_PANE_ID
    HOOK_TEST_HTTP_STATUS
    HOOK_TEST_DELIVERY_EXIT
]
def fixture []: nothing -> string {
    let root = mktemp --directory
    let bin = $root | path join bin
    let cargo = $root | path join home .cargo bin
    let hooks = $root | path join hooks
    mkdir $bin $cargo $hooks ($root | path join agent-config)
    for command in [tmux ',notify'] { cp $MOCK ($bin | path join $command) }
    cp $MOCK ($cargo | path join agent-manager-hook)
    cp $MOCK ($hooks | path join notify)
    cp ($HOOKS | path join on_stop) ($HOOKS | path join tab-status.nu) $hooks
    ^chmod +x ...(glob $"($root)/{bin,hooks,home/.cargo/bin}/*")
    '' | save ($root | path join calls)
    $root
}
def environment [root: path]: record -> record {
    let overrides = $in
    {
        HOME: ($root | path join home)
        PATH: ($env.PATH | prepend ($root | path join bin))
        HOOK_TEST_CALLS: ($root | path join calls)
        HOOK_TEST_TMUX_CLIENTS: ''
    } | merge $overrides
}
def run-in [root: path, command: closure]: record -> record {
    let variables = $in
    cd ($root | path join agent-config)
    hide-env --ignore-errors ...$ISOLATED
    load-env $variables
    do $command | complete
}
def run-notify [root: path]: record -> record {
    let overrides = $in
    let hook = $HOOKS | path join notify
    $overrides | environment $root | run-in $root { ^$hook }
}
def run-on-stop [root: path]: record -> record {
    let overrides = $in
    let hook = $root | path join hooks on_stop
    $overrides | environment $root | run-in $root { ^$hook }
}
def calls [root: path]: nothing -> list<record> {
    open --raw ($root | path join calls) | lines | each { from json }
}
def test-on-stop-notifies-without-polluting-stdout []: nothing -> nothing {
    let root = fixture
    let result = {} | run-on-stop $root
    assert equal $result.exit_code 0 $result.stderr
    assert equal $result.stdout ''
    assert equal $result.stderr ''
    assert equal (calls $root | get command) [agent-manager-hook notify]
    rm --permanent --recursive $root
}
def test-notify-skips-herdr-core-before-checking-tmux []: nothing -> nothing {
    let root = fixture
    let result = {HC_TERMINAL_ID: t7, TMUX_PANE: '%4'} | run-notify $root
    assert equal $result.exit_code 0 $result.stderr
    assert equal ($result.stdout | from json) {status: skipped}
    assert equal (calls $root) []
    rm --permanent --recursive $root
}
def test-on-stop-skips-notification-in-herdr-core []: nothing -> nothing {
    for args in [
        []
        [pi]
    ] {
        let root = fixture
        let hook = $root | path join hooks on_stop
        cp ($HOOKS | path join notify) ($root | path join hooks notify)
        let result = {HC_TERMINAL_ID: t7} | environment $root | run-in $root {
            ^$hook ...$args
        }
        assert equal $result.exit_code 0 $result.stderr
        assert equal $result.stdout ''
        assert equal $result.stderr ''
        let recorded = calls $root
        assert equal ($recorded | get command) [agent-manager-hook]
        assert equal ($recorded | first | get args) [question]
        rm --permanent --recursive $root
    }
}
def test-on-stop-skips-missing-agent-manager []: nothing -> nothing {
    let root = fixture
    rm ($root | path join home .cargo bin agent-manager-hook)
    let result = {} | run-on-stop $root
    assert equal $result.exit_code 0 $result.stderr
    assert equal (calls $root | get command) [notify]
    rm --permanent --recursive $root
}
def test-on-stop-propagates-agent-manager-failures []: nothing -> nothing {
    let root = fixture
    let result = {HOOK_TEST_AGENT_MANAGER_HOOK_EXIT: '7'} | run-on-stop $root
    assert equal $result.exit_code 7
    assert equal (calls $root | get command) [agent-manager-hook]
    rm --permanent --recursive $root
}
def test-on-stop-accepts-pi-from-running-extensions []: nothing -> nothing {
    let root = fixture
    let hook = $root | path join hooks on_stop
    let result = {} | environment $root | run-in $root {
        ^$hook pi
    }
    assert equal $result.exit_code 0 $result.stderr
    assert equal $result.stdout ''
    assert equal $result.stderr ''
    assert equal (calls $root | get command) [agent-manager-hook notify]
    rm --permanent --recursive $root
}
def test-on-stop-propagates-notification-failures []: nothing -> nothing {
    let root = fixture
    let result = {HOOK_TEST_NOTIFY_EXIT: '22'} | run-on-stop $root
    assert equal $result.exit_code 22
    assert equal $result.stdout ''
    rm --permanent --recursive $root
}
def test-notify-sends-project-and-host-to-desktop []: nothing -> nothing {
    let root = fixture
    let result = {} | run-notify $root
    assert equal $result.exit_code 0 $result.stderr
    assert equal ($result.stdout | from json) {status: success}
    assert equal (calls $root) [{
        command: ',notify'
        args: [
            desktop
            --title
            agent-config
            --message
            $"@(sys host | get hostname)"
            --json-errors
        ]
    }]
    rm --permanent --recursive $root
}
def test-notify-skips-focused-agent-pane []: nothing -> nothing {
    for clients in [
        "%4 attached,focused,UTF-8\n"
        "%5 attached,focused\n%4 attached\n%4 attached,focused\n"
    ] {
        let root = fixture
        let result = {TMUX_PANE: '%4', HOOK_TEST_TMUX_CLIENTS: $clients} | run-notify $root
        assert equal $result.exit_code 0 $result.stderr
        assert equal ($result.stdout | from json) {status: skipped}
        assert equal (calls $root | get command) [tmux]
        rm --permanent --recursive $root
    }
}
def test-notify-detects-unfocused-agent-pane []: nothing -> nothing {
    for clients in [
        "%4 attached,UTF-8\n"
        "%5 attached,focused\n"
        ''
        "%40 attached,focused\n"
        "%4 attached,unfocused\n"
    ] {
        let root = fixture
        let variables = {TMUX_PANE: '%4', HOOK_TEST_TMUX_CLIENTS: $clients}
        let result = $variables | run-notify $root
        assert equal $result.exit_code 0 $result.stderr
        assert equal ($result.stdout | from json) {status: success}
        assert equal (calls $root | get command) [tmux ',notify']
        rm --permanent --recursive $root
    }
}
def test-notify-propagates-tmux-failures []: nothing -> nothing {
    let root = fixture
    let result = {TMUX_PANE: '%4', HOOK_TEST_TMUX_EXIT: '7'} | run-notify $root
    assert equal $result.exit_code 7
    assert equal (calls $root | get command) [tmux]
    rm --permanent --recursive $root
}
def test-on-stop-forwards-notification-warning-to-pi []: nothing -> nothing {
    let root = fixture
    let hook = $root | path join hooks on_stop
    let result = {HOOK_TEST_NOTIFY_WARNING: '1'} | environment $root | run-in $root {
        ^$hook pi
    }
    assert equal $result.exit_code 0 $result.stderr
    assert equal $result.stderr ''
    assert equal ($result.stdout | from json) {
        status: warning
        reason: 'ntfy rate limit reached (HTTP 429).'
        diagnostics: 'provider=ntfy http_status=429'
    }
    rm --permanent --recursive $root
}
def test-on-stop-shows-human-warning-for-other-agents []: nothing -> nothing {
    let root = fixture
    let result = {HOOK_TEST_NOTIFY_WARNING: '1'} | run-on-stop $root
    assert equal $result.exit_code 0 $result.stderr
    assert equal $result.stdout ''
    assert str contains $result.stderr 'Desktop notification couldn’t be sent.'
    assert str contains $result.stderr 'ntfy rate limit reached (HTTP 429).'
    rm --permanent --recursive $root
}
def test-notify-translates-http-failures []: nothing -> nothing {
    for status in [429 503] {
        let root = fixture
        let result = {HOOK_TEST_HTTP_STATUS: ($status | into string)} | run-notify $root
        assert equal $result.exit_code 0 $result.stderr
        assert equal $result.stderr ''
        let warning = $result.stdout | from json
        assert equal $warning.status warning
        let reason = if $status == 429 {
            'ntfy rate limit reached (HTTP 429).'
        } else {
            'ntfy rejected the notification (HTTP 503).'
        }
        assert equal $warning.reason $reason
        assert equal $warning.diagnostics $"provider=ntfy http_status=($status)"
        assert equal (calls $root | get command) [',notify']
        rm --permanent --recursive $root
    }
}
def test-notify-propagates-unexpected-cli-errors []: nothing -> nothing {
    let root = fixture
    let result = {HOOK_TEST_DELIVERY_EXIT: '7'} | run-notify $root
    assert equal $result.exit_code 7
    assert equal $result.stdout ''
    assert equal $result.stderr "synthetic notify transport error\n"
    rm --permanent --recursive $root
}
