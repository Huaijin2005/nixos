{ lib, ... }:

{
  # Keep project-specific NixOS and Home Manager option expressions in workspace settings.
  programs.vscode.profiles.default.userSettings = {
    "nix.enableLanguageServer" = lib.mkDefault true;
    "nix.serverPath" = lib.mkDefault "nixd";
    "nix.serverSettings".nixd = {
      formatting.command = lib.mkDefault [ "nixfmt" "--strict" ];
      nixpkgs.expr = lib.mkDefault "import <nixpkgs> { }";
      diagnostic.suppress = lib.mkDefault [ ];
    };
  };
}
