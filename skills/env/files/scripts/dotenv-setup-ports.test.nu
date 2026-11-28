use std/assert
use dotenv-setup-ports.nu

def test-assigns-worktree-port []: nothing -> nothing {
    let projects = (mktemp --directory)
    let local = ($projects | path join 'stuff' 'main' '.env')
    mkdir ($projects | path join 'stuff' 'main')
    mkdir ($projects | path join 'stuff' 'feat')
    mkdir ($projects | path join 'weather')
    "APP_PORT=60000\n" | save $local
    "APP_PORT=60005\nSESSION_SECRET=x\n" | save ($projects | path join 'stuff' 'feat' '.env')
    "APP_PORT=60010\nPOSTGRES_PORT=60011\n" | save ($projects | path join 'weather' '.env')

    assert equal (dotenv-setup-ports reserved-ports $projects $local | sort) [60005 60010 60011]
    rm --recursive $projects

    let reserved = [60005 60010 60011 65535]
    let assigned = (dotenv-setup-ports assign-port $reserved)
    assert ($assigned > 0 and $assigned <= 65535 and $assigned not-in $reserved)

    assert equal ("SESSION_SECRET=x\nAPP_PORT=60000\n" | dotenv-setup-ports with-port 60005) "SESSION_SECRET=x\nAPP_PORT=60005\n"
}
