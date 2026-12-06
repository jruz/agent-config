set working-directory := '..'

check:
    #!/usr/bin/env nu
    (^fd --hidden
        --extension nix
        --exec-batch nixfmt
        --check)
    ^statix check .
    ^deadnix --fail .

fix:
    #!/usr/bin/env nu
    (^fd --hidden
        --extension nix
        --exec-batch nixfmt)
    ^statix fix .
    ^deadnix --edit .
