{ lib, ... }:

{
  # Niri 的 NixOS 模块提供默认门户后端。
  programs.niri.enable = lib.mkDefault true;

  services.displayManager.dux-greeter = {
    enable = lib.mkDefault true;
    compositor.name = lib.mkDefault "niri";
  };
}
