{ user }:
{ ... }:

{
  imports = [
    (import ./zsh.nix { inherit user; })
    (import ./fish.nix { inherit user; })
  ];

  home-manager.users.${user} =
    { config, pkgs, ... }:
    {
      home.packages = with pkgs; [
        tmux
        starship
        zoxide
        eza
        trash-cli
      ];

      home.sessionVariables.STARSHIP_CONFIG = "${config.xdg.configHome}/starship/starship.toml";
    };
}
