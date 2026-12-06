set working-directory := '..'

check:
    #!/usr/bin/env nu
    (^fd --hidden
        --extension toml
        --exec-batch taplo format --check)
    (^fd --hidden
        --extension toml
        --exec-batch taplo lint)

fix:
    fd \
        --hidden \
        --extension toml \
        --exec-batch taplo format
