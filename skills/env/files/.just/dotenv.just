set working-directory := '..'

setup:
    just sops::decrypt-dev
    just dotenv::setup-ports
    just dotenv::show

kill-ports:
    nu scripts/dotenv-kill-ports.nu

setup-ports:
    nu scripts/dotenv-setup-ports.nu

show:
    nu scripts/dotenv-show.nu
