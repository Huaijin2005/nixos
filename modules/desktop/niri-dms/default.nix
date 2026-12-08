{ lib, ... }:

{
  # Niri 的 NixOS 模块提供门户后端，用户可从 dotfiles 选用路由规则。
  programs.niri.enable = lib.mkDefault true;

  services.displayManager.dux-greeter = {
    enable = lib.mkDefault true;
    compositor.name = lib.mkDefault "niri";
  };
}
