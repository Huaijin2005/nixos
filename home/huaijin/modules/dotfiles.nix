{ config, lib, ... }@args:

let
  dotfiles = "${config.home.homeDirectory}/dotfiles";
  link = subpath:
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${subpath}";
  # 与 HM 生成文件共用目录时，只链接指定条目。
  linkEntries = sourceRoot: entries:
    lib.genAttrs entries (name: { source = link "${sourceRoot}/${name}"; });
  dmsConfig = link "niri-dms/.config/DankMaterialShell";
  privateZsh = args.osConfig.sops.templates."private-zsh".path or null;
in
{
  # ============================================================
  # dotfiles 链接清单 (home/huaijin/modules/dotfiles.nix)
  # ============================================================
  # 本模块管理 huaijin 的个人 dotfiles 链接。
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

  # DMS 的 plugin_settings.json 由下面链接的配置目录提供。
  programs.dank-material-shell.managePluginSettings = lib.mkDefault false;

  # ============================================================
  # ~/.config 下的目录
  # ============================================================
  xdg.configFile = {
    # 编辑器
    "nvim".source = link "tools/.config/nvim";

    # Niri、门户路由和 DMS 用户配置。
    "niri".source = lib.mkDefault (link "niri-dms/.config/niri");
    "xdg-desktop-portal".source =
      lib.mkDefault (link "niri-dms/.config/xdg-desktop-portal");
    "dms".source = lib.mkDefault dmsConfig;
    # 自定义主题仍引用旧的 DankMaterialShell 路径。
    "DankMaterialShell".source = lib.mkDefault dmsConfig;

    # 终端
    "kitty".source = link "terminal/.config/kitty";
    "ghostty".source = link "terminal/.config/ghostty";
    "wezterm".source = link "terminal/.config/wezterm";

    # 命令行工具
    "yazi".source = link "tools/.config/yazi";
    "lazygit".source = link "tools/.config/lazygit";
    "fastfetch".source = link "shell/.config/fastfetch";
    "starship".source = link "shell/.config/starship";

    # Fcitx5 使用个人快捷键和仅含 Rime 的输入法组。自动启动由 NixOS 提供。
    "fcitx5".source = link "tools/.config/fcitx5";
  } // linkEntries "ricing/.config" [
    # settings.ini 由 Home Manager 生成。
    "gtk-4.0/gtk.css"
    "gtk-4.0/gtk-dark.css"
    "gtk-4.0/assets"
  ];

  # Rime 的 build 和用户词库会写回工作区，由 rime/.gitignore 排除。
  xdg.dataFile."fcitx5".source = link "tools/.local/share/fcitx5";

  home.file = {
    ".zshrc".source = link "shell/.zshrc";
    ".zimrc".source = link "shell/.zimrc";

    # 独立使用 Home Manager 或未配置模板时，保留手动维护的文件。
    ".zsh/private.zsh" = lib.mkIf (privateZsh != null) {
      source = config.lib.file.mkOutOfStoreSymlink privateZsh;
    };

    # tmux
    ".tmux.conf".source = link "shell/.tmux.conf";

    # AI agent 配置
    ".agents".source = link "agent/.agents";
    ".omp".source = link "agent/.omp";
    ".pi".source = link "agent/.pi";

    # GTK 主题目录
    ".themes".source = link "ricing/.themes";
  } // linkEntries "shell" [
    # 保留独立的 private.zsh，避免将密钥文件写进 dotfiles。
    ".zsh/alias.zsh"
    ".zsh/function.zsh"
    ".zsh/setup.zsh"
    ".zsh/private_env_list"
  ];
}
