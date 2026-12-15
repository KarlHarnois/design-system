{
  description = "Keyboard first design system: DTCG tokens, vim keymap, and builds for web and the Linux desktop";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    knave = {
      url = "github:knave-lang/knave/v0.15.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      knave,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forEachSystem = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forEachSystem (pkgs: {
        default = pkgs.callPackage ./nix/package.nix {
          knave = knave.packages.${pkgs.stdenv.hostPlatform.system}.default;
        };
        web-fonts = pkgs.callPackage ./nix/web-fonts.nix { };
      });

      checks = forEachSystem (pkgs: {
        tests = self.packages.${pkgs.stdenv.hostPlatform.system}.default.tests;
        generated = pkgs.callPackage ./nix/generated-check.nix {
          generated = self.lib.generated;
          designSystem = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
        };
      });

      devShells = forEachSystem (pkgs: {
        default = pkgs.mkShell {
          packages = [
            pkgs.nodejs_24
            pkgs.pnpm_12
            knave.packages.${pkgs.stdenv.hostPlatform.system}.default
            pkgs.cargo
          ];
          DESIGN_SYSTEM_WEB_FONTS = self.packages.${pkgs.stdenv.hostPlatform.system}.web-fonts;
        };
      });

      lib.generated = ./generated;

      homeManagerModules.default = import ./nix/hm-module.nix self;

      formatter = forEachSystem (pkgs: pkgs.nixfmt);
    };
}
