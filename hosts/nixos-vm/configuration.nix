{ pkgs, ... }:

{
  # ============================================================
  # 虚拟机主机配置 (hosts/nixos-vm/configuration.nix)
  # ============================================================
  # 此文件定义 nixos-vm 这台机器的特定配置。
  # 通用配置（如 nix 设置、自由软件许可）已移至 modules/default.nix。

  imports = [
    # 硬件配置：由 nixos-generate-config 自动生成
    # 包含磁盘分区、文件系统、内核模块等
    ./hardware-configuration.nix
  ];

  # ============================================================
  # 引导加载器
  # ============================================================
  # systemd-boot：UEFI 系统的轻量引导管理器
  boot.loader.systemd-boot.enable = true;
  # 允许从操作系统修改 EFI 启动项（安装/更新引导管理器时使用）
  boot.loader.efi.canTouchEfiVariables = true;

  # ============================================================
  # 网络配置
  # ============================================================
  networking.hostName = "nixos"; # 主机名
  networking.networkmanager.enable = true; # 使用 NetworkManager 管理网络

  # ============================================================
  # 时区与本地化
  # ============================================================
  time.timeZone = "Asia/Shanghai"; # 上海时区 (UTC+8)

  # 系统默认语言环境
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # ============================================================
  # 键盘布局
  # ============================================================
  # X11 键盘布局（对 Wayland 无效，但保留以防 XWayland 应用需要）
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # ============================================================
  # Shell 支持
  # ============================================================
  # 系统级别启用 Zsh 和 Fish（使其可用作 login shell）
  # 详细的 Zsh 配置（zim、别名、函数）在 home/huaijin/modules/shell.nix 中
  programs.zsh.enable = true;
  programs.fish.enable = true;

  # ============================================================
  # 用户配置
  # ============================================================
  users.users.huaijin = {
    isNormalUser = true;
    description = "huaijin";
    extraGroups = [
      "networkmanager" # 管理网络连接
      "wheel" # sudo 权限
      "input" # 访问输入设备（键盘/鼠标）
      "audio" # 访问音频设备
      "video" # 访问视频设备（屏幕亮度等）
    ];
    shell = pkgs.fish; # 默认 shell 使用 Fish
  };

  # ============================================================
  # 系统级软件包
  # ============================================================
  # 系统全局安装的包（所有用户共享）
  # 大部分用户软件通过 home-manager 安装在 home/huaijin/default.nix
  environment.systemPackages = with pkgs; [
    # 包里不放东西，由 home-manager 管理
  ];

  # ============================================================
  # SSH 配置
  # ============================================================
  services.openssh = {
    enable = true;
    openFirewall = true; # 开放 22 端口
    settings = {
      PasswordAuthentication = false; # 禁止密码登录（仅密钥）
      PermitRootLogin = "no"; # 禁止 root 直接登录
    };
  };

  # SSH 客户端配置：GitHub 通过 443 端口连接（绕过部分网络限制）
  programs.ssh.extraConfig = ''
    Host github.com
      Hostname ssh.github.com
      Port 443
      User git
  '';

  # ============================================================
  # 系统版本锁定
  # ============================================================
  # 不要手动修改此值！它用于确定 NixOS 的默认行为和兼容性
  # 初次安装时由 nixos-generate-config 自动生成
  system.stateVersion = "26.05";
}
