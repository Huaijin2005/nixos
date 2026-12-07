{ lib, pkgs, ... }:

{
  i18n.inputMethod = {
    type = lib.mkDefault "fcitx5";
    fcitx5 = {
      waylandFrontend = lib.mkDefault true;
      addons = with pkgs; [
        fcitx5-rime
        rime-ice
        fcitx5-gtk
        librime-lua
      ];
    };
  };
}
