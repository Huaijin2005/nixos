{ config, pkgs, ... }:

{
  # ============================================================
  # 用户 huaijin 的 Home Manager 配置
  # (home/huaijin/default.nix)
  # ============================================================
  # 此文件定义用户 huaijin 的所有 home 级别配置。
  # 通过模块化拆分，每个子模块管理一个领域的配置：
  #   - modules/dotfiles.nix → 通用 dotfiles 可变链接
  #   - modules/desktop/niri-dms → DMS 用户服务和 Niri/DMS 配置链接
  #   - modules/shell.nix  → Fish + zsh/tmux 软件包
  #   - modules/terminal.nix → Kitty/Ghostty/WezTerm 软件包
  #   - modules/fonts.nix  → 字体包 + fontconfig
  #   - modules/tools.nix  → yazi/lazygit/fastfetch 等工具
  #   - config/neovim.nix  → neovim 软件包（配置由 dotfiles 管）
  #   - config/fcitx5.nix  → 输入法配置说明（链接由 dotfiles 管）
  #   - config/gtk.nix     → GTK 设置 + 光标（主题资产由 dotfiles 管）
  # ============================================================

  imports = [
    # 为当前用户选用 VS Code 和 Nix 开发工具
    ../../modules/editors
    ../../modules/desktop/niri-dms/home.nix
    ../../modules/desktop/niri-dms/dotfiles.nix

    # ----------------------------------------------------------
    # 新增：home 子模块
    # ----------------------------------------------------------
    ./modules/dotfiles.nix # 通用 dotfiles 链接
    ./modules/shell.nix    # Zsh + Fish + Tmux + Starship
    ./modules/terminal.nix # Kitty + Ghostty + WezTerm
    ./modules/fonts.nix    # 字体包 + fontconfig 首选顺序
    ./modules/tools.nix    # yazi + lazygit + fastfetch + eza 等

    # ----------------------------------------------------------
    # 复杂配置文件（具体链接见 modules/dotfiles.nix）
    # ----------------------------------------------------------
    ./config/neovim.nix    # Neovim 软件包
    ./config/fcitx5.nix    # Fcitx5 + Rime 输入法说明
    ./config/gtk.nix       # GTK 主题 + 光标 + 字体设置
  ];

  # ============================================================
  # 基本信息
  # ============================================================
  home.username = "huaijin";
  home.homeDirectory = "/home/huaijin";

  # ============================================================
  # 用户级软件包
  # ============================================================
  home.packages = with pkgs; [
    # ----------------------------------------------------------
    # 保留原有软件包
    # ----------------------------------------------------------
    git      # 版本控制
    opencode # AI 编程助手（OpenCode CLI）
    sops     # SOPS 加解密工具
    uv       # Python 包管理器（Rust 实现，替代 pip）

    # ----------------------------------------------------------
    # 新增软件包
    # ----------------------------------------------------------
    # 注意：以下工具也在子模块中声明，但 home.packages 会自动去重。
    # 将核心/常用包放在这里便于一览。
  ];

  # ============================================================
  # 版本锁定
  # ============================================================
  home.stateVersion = "26.05";

  # 启用 Home Manager 自动管理（由 NixOS module 触发）
  programs.home-manager.enable = true;
}
