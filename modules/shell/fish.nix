{ user }:
{ ... }:

{
  programs.fish.enable = true;

  home-manager.users.${user}.programs.fish = {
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
