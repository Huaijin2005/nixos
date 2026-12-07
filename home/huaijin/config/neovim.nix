{ pkgs, ... }:

{
  # ============================================================
  # Neovim 软件包 (home/huaijin/config/neovim.nix)
  # ============================================================
  # LazyVim 配置仍然保留在 dotfiles 中，由
  # home/huaijin/modules/dotfiles.nix 链接到 ~/.config/nvim。
  # ============================================================

  home.packages = with pkgs; [
    neovim # Neovim 编辑器
  ];
}
