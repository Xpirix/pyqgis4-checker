{
  description = "PyQGIS 4 checker: find PyQt5 code that breaks on QGIS 4";

  inputs = {
    # nixpkgs is pinned centrally for every QGIS repository. Bump it there.
    nixpkgs-version = {
      url = "github:QGIS/qgis-nixpkgs-version";
      # The checker follows the latest stable QGIS, which nixpkgs-unstable carries.
      inputs.nixpkgs-26-05.follows = "";
    };

    nixpkgs.follows = "nixpkgs-version/nixpkgs-unstable";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:

    flake-parts.lib.mkFlake { inherit inputs; } {
      # QGIS keeps its Python bindings in an app bundle on darwin, which the
      # package below does not handle yet.
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      perSystem =
        { pkgs, self', ... }:

        {
          packages = {
            pyqgis4-checker = pkgs.callPackage ./nix/package.nix { };
            default = self'.packages.pyqgis4-checker;
          };

          checks.dry-run = pkgs.callPackage ./nix/check.nix {
            inherit (self'.packages) pyqgis4-checker;
          };

          devShells.default = pkgs.mkShell {
            packages = [
              self'.packages.pyqgis4-checker
              pkgs.pre-commit
            ];
          };

          formatter = pkgs.nixfmt-tree;
        };
    };
}
