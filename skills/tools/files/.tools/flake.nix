{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-unstable,
      flake-utils,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };
        unstable = import nixpkgs-unstable { inherit system; };
      in
      {
        devShells.default = pkgs.mkShell {
          packages =
            (with pkgs; [
              deadnix
              fd
              just
              markdownlint-cli2
              nixfmt
              nu-lint
              nushell
              oxfmt
              statix
              taplo
              unstable.woodpecker-cli
              yamllint
            ])
            ++
              map
                (
                  name:
                  pkgs.writeShellApplication {
                    inherit name;
                    runtimeInputs = [ pkgs.just ];
                    text = ''
                      exec just --justfile .tools/justfile ${name} "$@"
                    '';
                  }
                )
                [
                  "check"
                  "fix"
                ];
        };
      }
    );
}
