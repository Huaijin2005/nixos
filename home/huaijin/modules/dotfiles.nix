{ config, lib, ... }:

let
  dotfiles = "${config.home.homeDirectory}/dotfiles";
  link = subpath:
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${subpath}";
in
{
  # ============================================================
  # dotfiles 链接清单 (home/huaijin/modules/dotfiles.nix)
  # ============================================================
  # 本模块管理通用 dotfiles 链接，桌面专用链接在 modules/desktop/niri-dms。
  #
  # 原则：
  #   1. dotfiles 中的文件保持普通文件，不做 Nix 化改写；
  #   2. 只通过 mkOutOfStoreSymlink 创建可变链接，改 dotfiles 立即生效；
  #   3. 一个目标路径只能由一个模块管理，禁止和 HM 的 programs.* 生成同名文件；
  #   4. 简单、稳定的配置继续由 Home Manager 生成（GTK、fontconfig、fish）。
  #
  # 链接形式：
  #   ~/.config/foo -> /nix/store/...-hm_foo -> ~/dotfiles/.../foo
  # 最终写入会落到 dotfiles 工作区，版本管理由 dotfiles 的 git 负责。
  # ============================================================

  home.activation.checkDotfiles =
    lib.hm.dag.entryBefore [ "writeBoundary" ] ''
      if [ ! -d "${dotfiles}" ]; then
        echo "dotfiles directory not found: ${dotfiles}" >&2
        echo "请先克隆 dotfiles 到该路径，或修改 modules/dotfiles.nix。" >&2
        exit 1
      fi
    '';

  # ============================================================
  # ~/.config 下的目录
  # ============================================================
  xdg.configFile = {
    # 编辑器
    "nvim".source = link "tools/.config/nvim";

    # 终端
    "kitty".source = link "terminal/.config/kitty";
    "ghostty".source = link "terminal/.config/ghostty";
    "wezterm".source = link "terminal/.config/wezterm";

    # 命令行工具
    "yazi".source = link "tools/.config/yazi";
    "lazygit".source = link "tools/.config/lazygit";
    "fastfetch".source = link "shell/.config/fastfetch";
    "starship".source = link "shell/.config/starship";

    # GTK4 主题文件（GTK 的 settings.ini 仍由 HM 生成）
    "gtk-4.0/gtk.css".source = link "ricing/.config/gtk-4.0/gtk.css";
    "gtk-4.0/gtk-dark.css".source = link "ricing/.config/gtk-4.0/gtk-dark.css";
    "gtk-4.0/assets".source = link "ricing/.config/gtk-4.0/assets";
  };

  # ============================================================
  # ~/.local/share 下的数据文件
  # ============================================================
  xdg.dataFile = {
    # 主机的 modules/input/fcitx5-rime.nix 安装输入法。
    # DMS 专用主题由 modules/desktop/niri-dms/dotfiles.nix 链接。
    # Fcitx5 / Rime：只链接自定义文件，不链接整个 rime 目录，
    # 避免 Rime 运行时生成的 build/userdb 文件写进 dotfiles。
    "fcitx5/rime/default.custom.yaml".source =
      link "tools/.local/share/fcitx5/rime/default.custom.yaml";
    "fcitx5/rime/fcitx5.custom.yaml".source =
      link "tools/.local/share/fcitx5/rime/fcitx5.custom.yaml";
    "fcitx5/rime/rime_ice.custom.yaml".source =
      link "tools/.local/share/fcitx5/rime/rime_ice.custom.yaml";

    "fcitx5/themes/catppuccin-mocha-blue".source =
      link "tools/.local/share/fcitx5/themes/catppuccin-mocha-blue";
  };

  # ============================================================
  # $HOME 下的点文件/目录
  # ============================================================
  home.file = {
    # 让 fish 等所有 shell 都能找到 starship 配置。
    # 仍保留 ~/.config/starship 目录链接，兼容原来的路径。
    ".config/starship.toml".source = link "shell/.config/starship/starship.toml";

    # zsh：按文件链接而不是整目录，因为需要在 ~/.zsh 里额外放 private.zsh。
    ".zshrc".source = link "shell/.zshrc";
    ".zimrc".source = link "shell/.zimrc";
    ".zsh/alias.zsh".source = link "shell/.zsh/alias.zsh";
    ".zsh/function.zsh".source = link "shell/.zsh/function.zsh";
    ".zsh/setup.zsh".source = link "shell/.zsh/setup.zsh";
    ".zsh/private_env_list".source = link "shell/.zsh/private_env_list";

    # dotfiles 的 .zshrc 会 source ~/.zsh/private.zsh（存在时）。
    # 在 NixOS 上把该路径指向 sops-nix 生成的密钥文件。
    ".zsh/private.zsh".source =
      config.lib.file.mkOutOfStoreSymlink "/run/secrets/private-zsh";

    # tmux
    ".tmux.conf".source = link "shell/.tmux.conf";

    # AI agent 配置
    ".agents".source = link "agent/.agents";
    ".omp".source = link "agent/.omp";
    ".pi".source = link "agent/.pi";

    # GTK 主题目录
    ".themes/Tokyonight-BL-LB-Dark-Storm".source =
      link "ricing/.themes/Tokyonight-BL-LB-Dark-Storm";
  };
}
