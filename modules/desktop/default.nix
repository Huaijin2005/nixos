{ lib, pkgs, ... }:

{
  services.pipewire = {
    enable = lib.mkDefault true;
    alsa.enable = lib.mkDefault true;
    pulse.enable = lib.mkDefault true;
    jack.enable = lib.mkDefault true;
  };

  services.dbus.packages = [ pkgs.gnome-keyring ];
}
