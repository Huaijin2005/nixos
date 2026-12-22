{ pkgs, ... }:

{
  # 用户可以通过个人配置提供 ~/.config/nvim。
  home.packages = [ pkgs.neovim ];
}
