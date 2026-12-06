set working-directory := '..'

check:
    sandbox pnpm exec stylelint 'src/**/*.css'

fix:
    sandbox pnpm exec stylelint 'src/**/*.css' --fix
