{ pkgs, ... }:

{
  # ============================================================
  # 字体配置 (home/huaijin/modules/fonts.nix)
  # ============================================================
  # 安装用户字体并配置字体回退。
  # ============================================================

  # 用户级字体包
  home.packages = with pkgs; [
    # ----------------------------------------------------------
    # Nerd Fonts：带图标的编程字体补丁
    # dotfiles 中的终端配置使用 CodeNewRoman / FiraMono，
    # 这里安装对应字体，保证链接 dotfiles 后字体正常。
    # ----------------------------------------------------------
    nerd-fonts.code-new-roman
    nerd-fonts.fira-mono
    nerd-fonts.fira-code
    # ----------------------------------------------------------
    # 中文及 CJK 字体
    # ----------------------------------------------------------
    lxgw-wenkai-screen # 屏幕优化版（含等宽变体）
    lxgw-wenkai
    lxgw-wenkai-tc
    source-han-serif
    source-han-sans
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
  ];

  # ============================================================
  # Fontconfig：字体首选顺序和回退
  # ============================================================
  # fontconfig 是 Linux 字体渲染的调度中心。
  # 当程序请求 "sans-serif" 时，fontconfig 按这里的顺序逐个尝试。
  fonts.fontconfig = {
    enable = true; # 启用用户级 fontconfig 管理

    # 默认字体族首选顺序
    # ponytail: 使用 HM 的 defaultFonts 选项而非手写 XML
    defaultFonts = {
      # 无衬线字体（UI、菜单、对话框）
      sansSerif = [
        "LXGW WenKai GB Screen" # 中文首选：含内嵌英文
        "LXGW WenKai TC" # 繁体回退
      ];

      # 衬线字体（正文、文档）
      serif = [
        "LXGW WenKai GB Screen" # 中文首选
        "LXGW WenKai TC" # 繁体回退
      ];

      # 等宽字体（终端、代码编辑器）
      monospace = [
        "FiraCode Nerd Font" # 英文等宽首选（替代 CodeNewRoman NF）
        "LXGW WenKai Mono GB Screen" # 中文等宽回退
      ];
    };
  };
}
