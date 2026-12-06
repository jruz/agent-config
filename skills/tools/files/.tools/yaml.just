set working-directory := '..'

check:
    fd \
        --extension yaml \
        --extension yml \
        --hidden \
        --exec-batch yamllint \
        --strict \
        --config-file .yamllint.yaml
