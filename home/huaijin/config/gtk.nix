{ pkgs, ... }:

{
  # ============================================================
  # GTK 主题 + 光标 + 设置 (home/huaijin/config/gtk.nix)
  # ============================================================
  # 统一视觉风格：Tokyonight Dark Storm GTK 主题 + Catppuccin Mocha 光标
  #
  # 分层：
  #   - GTK settings.ini、fontconfig：继续由 Home Manager 生成；
  #   - 主题目录、GTK4 CSS/assets：由 dotfiles 提供，
  #     链接清单见 home/huaijin/modules/dotfiles.nix。
  # ============================================================

  # Catppuccin 光标主题（nixpkgs 中有包）
  home.packages = with pkgs; [
    catppuccin-cursors # Catppuccin Mocha Dark 光标主题
  ];

  # ============================================================
  # GTK 全局设置
  # ============================================================
  gtk = {
    enable = true;

    # 主题名（需与 ~/.themes 中的目录名一致）
    theme = {
      name = "Tokyonight-BL-LB-Dark-Storm";
      # GTK 主题由 dotfiles 链接到 ~/.themes
      package = null; # 不使用 nixpkgs 中的包
    };

    # 光标主题
    cursorTheme = {
      name = "catppuccin-mocha-dark-cursors";
      size = 24;
    };

    # 图标主题
    iconTheme = {
      name = "Tela-circle-Dark"; # Tokyonight 主题配套图标
      # Tela-circle-Dark 图标不在 nixpkgs 中，
      # 暂时使用系统默认图标。不影响核心功能。
      package = null;
    };

    # 字体
    font = {
      name = "LXGW WenKai GB Screen";
      size = 11;
    };

    # GTK3 额外设置
    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = 1; # 优先使用深色主题
      gtk-im-module = "fcitx"; # 输入法模块
    };

    # GTK4 额外设置
    gtk4.extraConfig = {
      gtk-im-module = "fcitx"; # 输入法模块
    };
  };
}
