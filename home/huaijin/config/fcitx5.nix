{ ... }:

{
  # ============================================================
  # Fcitx5 + Rime 输入法配置 (home/huaijin/config/fcitx5.nix)
  # ============================================================
  # 系统级配置（fcitx5-rime、rime-ice 等包安装）在
  # modules/input/fcitx5-rime.nix 中，由主机按需导入。
  #
  # 用户级配置由 dotfiles 提供，链接清单见：
  #   home/huaijin/modules/dotfiles.nix
  #
  # 包括：
  #   - ~/.local/share/fcitx5/rime/*.custom.yaml
  #   - ~/.local/share/fcitx5/themes/catppuccin-mocha-blue
  # DMS 专用主题由 modules/desktop/niri-dms/dotfiles.nix 链接。
  # ============================================================
}
