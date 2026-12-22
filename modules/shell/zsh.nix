{ user }:
{ pkgs, ... }:

{
  programs.zsh = {
    enable = true;
    # 保留系统补全路径，由 Zim 在加载用户补全定义后调用 compinit。
    enableGlobalCompInit = false;
  };

  users.users.${user}.shell = pkgs.zsh;

  # setup.zsh 使用这两个版本管理器。用户自行提供 Zsh 启动文件。
  home-manager.users.${user}.home.packages = with pkgs; [
    # fnm 1.39.0 的 zstd-sys 构建需要 pkg-config 和 zstd。
    (fnm.overrideAttrs (old: {
      nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkg-config ];
      buildInputs = (old.buildInputs or [ ]) ++ [ zstd ];
    }))
    mise
  ];
}
