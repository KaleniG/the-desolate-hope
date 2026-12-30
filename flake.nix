{
  description = "The Desolate Hope (2012), on today's Linux";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAll (pkgs: rec {
        the-desolate-hope = pkgs.callPackage ./package.nix { };
        default = the-desolate-hope;
      });

      overlays.default = final: _prev: {
        the-desolate-hope = final.callPackage ./package.nix { };
      };

      # programs.the-desolate-hope.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks = forAll (pkgs: {
        build = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./the-desolate-hope} ${./make-zip}
          touch $out
        '';
      });
    };
}
