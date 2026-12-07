{ pkgs, ... }:

{
  # ============================================================
  # 终端软件包 (home/huaijin/modules/terminal.nix)
  # ============================================================
  # kitty / ghostty / wezterm 的配置全部由 dotfiles 提供，
  # 链接清单见 home/huaijin/modules/dotfiles.nix。
  #
  # 这里只负责安装软件包，不再生成 kitty/ghostty 配置，
  # 避免 home-manager 与 dotfiles 争夺同一个路径。
  # ============================================================

  home.packages = with pkgs; [
    kitty    # Kitty 终端模拟器
    ghostty  # Ghostty 终端模拟器
    wezterm  # WezTerm 终端模拟器
  ];
}
