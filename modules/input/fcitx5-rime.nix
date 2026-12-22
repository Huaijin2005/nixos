{ lib, pkgs, ... }:

{
  i18n.inputMethod = {
    enable = lib.mkDefault true;
    type = lib.mkDefault "fcitx5";
    fcitx5 = {
      waylandFrontend = lib.mkDefault true;
      addons = with pkgs; [
        # Rime 从插件自己的数据目录读取雾凇方案。
        (fcitx5-rime.override { rimeDataPkgs = [ rime-ice rime-data ]; })
        fcitx5-gtk
      ];
      # 为新用户提供默认组，已有的用户 profile 仍然优先。
      settings.inputMethod = {
        "Groups/0" = {
          Name = "Default";
          "Default Layout" = "us";
          DefaultIM = "rime";
        };
        "Groups/0/Items/0".Name = "keyboard-us";
        "Groups/0/Items/1".Name = "rime";
        GroupOrder."0" = "Default";
      };
    };
  };
}
