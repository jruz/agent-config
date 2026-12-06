set working-directory := '..'

check:
    markdownlint-cli2 '**/*.md'

fix:
    markdownlint-cli2 --fix '**/*.md'
