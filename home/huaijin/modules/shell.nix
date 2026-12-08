{ pkgs, ... }:

{
  # ============================================================
  # Shell 配置 (home/huaijin/modules/shell.nix)
  # ============================================================
  # 分层策略：
  #   - zsh：启动文件（.zshrc/.zimrc/.zsh/*.zsh）由 dotfiles 管理；
  #   - fish：继续由 Home Manager 生成最小配置（默认登录 shell）；
  #   - tmux：~/.tmux.conf 由 dotfiles 管理。
  #
  # 具体的 dotfiles 链接见 home/huaijin/modules/dotfiles.nix。
  # ============================================================

  # NixOS 的 programs.zsh.enable 安装 Zsh，Zsh 和 tmux 的配置由 dotfiles 提供。
  # fnm、mise 是 dotfiles 的 zsh setup.zsh 会调用的工具。
  home.packages = with pkgs; [
    tmux
    # fnm 1.39.0 在当前 nixpkgs 里缺少 zstd-sys 需要的 pkg-config，
    # 这里补上构建依赖，避免 setup.zsh 调用 fnm 时报 command not found。
    (fnm.overrideAttrs (old: {
      nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkg-config ];
      buildInputs = (old.buildInputs or [ ]) ++ [ zstd ];
    }))
    mise
  ];

  # ============================================================
  # Fish Shell 配置（默认登录 shell）
  # ============================================================
  # NixOS 管理登录 Shell，Home Manager 生成 Fish 交互配置。
  # dotfiles 中的 Fish 配置供其他发行版使用。Starship 读取 ~/.config/starship.toml，
  # 该文件由 modules/dotfiles.nix 链接。
  programs.fish = {
    enable = true;

    interactiveShellInit = ''
      # ============================================================
      # starship 终端提示符
      # ============================================================
      starship init fish | source

      # ============================================================
      # 代理函数（注释形式保留，如需使用取消注释）
      # 在需要时终端执行 proxy_on 开启代理
      # ============================================================
      # function proxy_on
      #     set -gx http_proxy http://127.0.0.1:7897
      #     set -gx https_proxy http://127.0.0.1:7897
      #     set -gx all_proxy http://127.0.0.1:7897
      # end
      #
      # function proxy_off
      #     set -e http_proxy
      #     set -e https_proxy
      #     set -e all_proxy
      # end
    '';
  };
}
