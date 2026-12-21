{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    flake-utils.url = "github:numtide/flake-utils";
    composeSrc.url = "github:jruz/compose/v0.6.0";
  };

  outputs =
    {
      nixpkgs,
      flake-utils,
      composeSrc,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        compose = composeSrc.packages.${system}.default;
      in
      {
        devShells.default = pkgs.mkShell {
          packages = [
            compose
          ];

          shellHook = ''
            echo ""
            echo "  Development Shell"
            echo "  ─────────────────"
            echo "  nixpkgs      ${pkgs.lib.trivial.release}"
            echo "  compose      ${compose.version}"
            echo ""
          '';
        };
      }
    );
}
