set working-directory := '..'

init ENV:
    #!/usr/bin/env nu
    let file = {{ quote('.env.' + ENV + '.yaml') }}
    if ($file | path exists) {
        error make { msg: $"($file) already exists" }
    }
    ('{}'
        | ^sops encrypt
            --filename-override $file
            --input-type yaml
            --output-type yaml
            /dev/stdin
        | save $file)

edit ENV:
    sops .env.{{ ENV }}.yaml

decrypt-dev:
    sops \
      --decrypt \
      --output-type dotenv \
      --output .env \
      .env.dev.yaml

fix ENV:
    sops \
      --ignore-mac \
      --rotate \
      --in-place \
      .env.{{ ENV }}.yaml

keys ENV:
    #!/usr/bin/env nu
    (open --raw {{ quote('.env.' + ENV + '.yaml') }}
        | from yaml
        | columns
        | where $it != "sops"
        | to text)

unset ENV KEY:
    sops unset .env.{{ ENV }}.yaml '["{{ KEY }}"]'

unset-all KEY:
    #!/usr/bin/env nu
    for file in (glob .env.*.yaml) {
        ^sops unset $file '["{{ KEY }}"]'
    }

set-value ENV KEY VALUE:
    sops set .env.{{ ENV }}.yaml '["{{ KEY }}"]' '"{{ VALUE }}"'

set-all KEY VALUE:
    #!/usr/bin/env nu
    for file in (glob .env.*.yaml) {
        ^sops set $file '["{{ KEY }}"]' '"{{ VALUE }}"'
    }

copy FROM_ENV TO_ENV KEY:
    #!/usr/bin/env nu
    let from = {{ quote('.env.' + FROM_ENV + '.yaml') }}
    let to = {{ quote('.env.' + TO_ENV + '.yaml') }}
    (^sops decrypt --extract '["{{ KEY }}"]' $from
        | to json
        | ^sops set --value-stdin $to '["{{ KEY }}"]')

rename-key OLD_KEY NEW_KEY:
    nu scripts/sops-rename-key.nu {{ quote(OLD_KEY) }} {{ quote(NEW_KEY) }}

set-prompt ENV KEY:
    #!/usr/bin/env nu
    let selector = ([{{ quote(KEY) }}] | to json --raw)
    let value = (
      ^nix run nixpkgs#gum
        -- input
        --password
        --char-limit 0
        --prompt 'Secret: '
    )
    ($value | str trim | to json --raw | ^sops set --value-stdin
        {{ quote('.env.' + ENV + '.yaml') }} $selector)

generate-passphrase ENV KEY:
    #!/usr/bin/env nu
    let pass = (
      nix run nixpkgs#xkcdpass
        -- --delimiter=-
        --numwords 4
    )
    ^just --quiet sops::set-value {{ ENV }} {{ KEY }} $pass

generate-hex ENV KEY:
    #!/usr/bin/env nu
    let hex = (random binary 32 | encode hex --lower)
    ^just --quiet sops::set-value {{ ENV }} {{ KEY }} $hex

run-dev CMD:
    sops exec-env .env.dev.yaml '{{ CMD }}'

run-test CMD:
    sops exec-env .env.test.yaml '{{ CMD }}'

sync-check:
    nu scripts/sops-sync-check.nu
