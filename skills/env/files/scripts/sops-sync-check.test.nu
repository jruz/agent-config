use std/assert
use sops-sync-check.nu

def test-reports-missing-keys []: nothing -> nothing {
    let dir = (mktemp --directory)
    let dev = ($dir | path join '.env.dev.yaml')
    let prod = ($dir | path join '.env.prod.yaml')
    let test = ($dir | path join '.env.test.yaml')
    {APP_PORT: 1, SESSION_SECRET: x, sops: {}} | to yaml | save $dev
    {APP_PORT: 1, SESSION_SECRET: x, sops: {}} | to yaml | save $prod
    {APP_PORT: 1, CALDAV_URL: y, sops: {}} | to yaml | save $test

    assert equal (sops-sync-check missing-keys [$dev $prod]) []
    assert equal (sops-sync-check missing-keys [$dev $prod $test]) [
        {key: CALDAV_URL, missing_from: [$dev $prod]}
        {key: SESSION_SECRET, missing_from: [$test]}
    ]

    rm --recursive $dir
}
