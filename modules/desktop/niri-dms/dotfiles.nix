{ config, lib, ... }:

let
  dotfiles = "${config.home.homeDirectory}/dotfiles";
  link = subpath: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${subpath}";
  dmsConfig = link "niri-dms/.config/DankMaterialShell";
in
{
  xdg.configFile = {
    "niri".source = lib.mkDefault (link "niri-dms/.config/niri");
    "dms".source = lib.mkDefault dmsConfig;
    # Preserve the legacy path referenced by existing custom themes.
    "DankMaterialShell".source = lib.mkDefault dmsConfig;
  };

  xdg.dataFile."fcitx5/themes/dms".source =
    lib.mkDefault (link "tools/.local/share/fcitx5/themes/dms");
}
