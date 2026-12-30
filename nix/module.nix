# The same module for NixOS and Home Manager; they only differ in where packages go.
packagesPath:
{ config, lib, pkgs, ... }:

let
  cfg = config.programs.the-desolate-hope;
in
{
  options.programs.the-desolate-hope = {
    enable = lib.mkEnableOption "The Desolate Hope (2012), with Wine. The game itself is added afterwards, with `the-desolate-hope install`";

    gameFolder = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "$HOME/Games/TheDesolateHope";
      description = "The folder the game and your progress are kept in. null means ~/.local/share/the-desolate-hope.";
    };

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../package.nix { inherit (cfg) gameFolder; };
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { inherit (config.programs.the-desolate-hope) gameFolder; }";
      description = "The package with the launcher, the app menu entry and the icon.";
    };
  };

  config = lib.mkIf cfg.enable (lib.setAttrByPath packagesPath [ cfg.package ]);
}
