{ lib, pkgs, ... }:

{
  programs.niri.enable = lib.mkDefault true;

  services.displayManager.dux-greeter = {
    enable = lib.mkDefault true;
    compositor.name = lib.mkDefault "niri";
  };

  xdg.portal = {
    enable = lib.mkDefault true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config.niri = {
      "org.freedesktop.impl.portal.ScreenCast" = lib.mkDefault "gnome";
      "org.freedesktop.impl.portal.Screenshot" = lib.mkDefault "gnome";
    };
  };
}
