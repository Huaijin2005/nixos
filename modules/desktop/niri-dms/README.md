# 在 NixOS 上启用 Niri 和 DMS

## 1. 在主机上启用桌面

在主机的 NixOS 模块中导入 [default.nix](default.nix)。例如，从 `hosts/nixos-vm/default.nix` 导入时使用下面的相对路径。

```nix
{
  imports = [
    ../../modules/desktop/niri-dms
  ];
}
```

这个入口启用 Niri 和 Dux Greeter。Niri 的上游 NixOS 模块提供会话和桌面门户。如果另一台主机也需要 PipeWire，可以一并导入 `../../modules/desktop`。已经配置其他图形登录管理器的主机应选定一个登录管理器，也可以设置 `services.displayManager.dux-greeter.enable = false;` 来保留原来的入口，并在登录时选择 Niri。

### 为什么主机要启用 Niri

本仓库让 Dux Greeter 使用 Niri 渲染登录界面。它在用户登录前运行，因此会从 NixOS 配置读取 Niri 的软件包，并检查系统级的 `programs.niri.enable`。NixOS 的 Niri 模块还会把登录后的 Niri 会话登记到 `services.displayManager.sessionPackages`，让登录器能列出该会话。每位用户仍可自行选择是否启用 DMS，以及如何管理自己的 `config.kdl`。[Dux Greeter 的 NixOS 文档](https://duxlabs.dev/docs/dms-greeter/nixos) · [NixOS 的 Niri 模块](https://github.com/NixOS/nixpkgs/blob/c555305170f8bdcc9d420912c04cdf3d6d61d08c/nixos/modules/programs/wayland/niri.nix)

如果只想为自己试用 Niri，并从 TTY 手动运行 `niri-session`，可以使用用户级方案。上游 Home Manager 的 `wayland.windowManager.niri.enable` 可以安装 Niri、部署用户级 systemd 单元，并管理门户和 `config.kdl`。使用前请确认所锁定的 Home Manager 版本提供该选项。这种方案仅提供用户会话，其中的安装和配置不会满足当前 Dux Greeter 对主机级 Niri 的依赖。需要从图形登录界面选择 Niri 的用户，可以继续使用本节的主机入口。[Home Manager 的 Niri 模块](https://raw.githubusercontent.com/nix-community/home-manager/master/modules/services/window-managers/niri.nix) · [Niri 官方启动说明](https://github.com/niri-wm/niri/blob/main/docs/wiki/Getting-Started.md)

## 2. 为用户启用 DMS

给该用户的 Home Manager 配置导入 [home.nix](home.nix)。下面以 `alice` 为例，展示在 `hosts/nixos-vm/default.nix` 中新增用户和配置的方式。已有账号只需添加或更新对应的 `home-manager.users` 条目。若用户已有独立配置文件，把 `imports` 中的 DMS 入口加到个人文件即可，具体相对路径按文件所在位置调整。

```nix
{ pkgs, ... }:

{
  users.users.alice.isNormalUser = true;

  home-manager.users.alice = {
    imports = [ ../../modules/desktop/niri-dms/home.nix ];

    home.stateVersion = "26.05";
    home.packages = with pkgs; [
      alacritty
      fuzzel
    ];
  };
}
```

仓库的 [flake.nix](../../../flake.nix) 已经把 `inputs` 通过 `home-manager.extraSpecialArgs` 传给用户模块。若把模块用于另一份 Flake，需要接入 Home Manager、声明 `dms` 输入，并向用户模块传入包含 `dms` 的 `inputs`。`home.stateVersion` 示例沿用本仓库的兼容基线，已有用户应保留原来的值。

示例安装 Alacritty 和 Fuzzel，以便 Niri 的内置快捷键 `Mod+T` 和 `Mod+D` 可直接使用。DMS 也提供自己的应用启动器。日历和 VPN 的可选依赖默认关闭，需要时可以在个人配置中启用对应的 `programs.dank-material-shell` 选项。

## 3. 应用配置并首次登录

从仓库根目录应用配置，将 `nixos-vm` 替换为实际的 Flake 主机输出名。

```sh
sudo nixos-rebuild switch --flake '.#nixos-vm'
```

如果刚创建了账号且尚未配置登录密码，由管理员运行 `sudo passwd alice` 设置密码。在登录界面以该用户选择 Niri 会话。

- Niri 在用户和系统配置均缺失时，将内置默认配置写到 `~/.config/niri/config.kdl`。[Niri 配置说明](https://github.com/niri-wm/niri/blob/main/docs/wiki/Integrating-niri.md)
- Home Manager 提供 `dms.service`。Niri 启动图形会话后，`graphical-session.target` 拉起 DMS。DMS 使用内置默认设置，有需要时显示首次运行引导，用户保存设置后会写入 `~/.config/dms/settings.json`。
- DMS 的 Niri 快捷键和其他 compositor 片段属于额外集成。想部署一套起始配置，可以在 Niri 会话里以普通用户运行 `dms setup`，按提示选择要部署的内容。它会修改用户配置文件，已有配置时先备份。当前模块已经负责自启动，保留这一个启动入口即可。[DMS 安装与初始配置](https://danklinux.com/docs/)

登录后可在该用户的终端中检查会话和服务状态。

```sh
systemctl --user is-active niri.service graphical-session.target dms.service
journalctl --user -b -u dms.service --no-pager -n 50
```

如果 Niri 已启动而 DMS 面板没有显示，先检查该用户是否导入了 `home.nix`，再看上述日志。若快捷键没有打开终端或启动器，检查当前 `config.kdl` 所调用的命令是否已安装。

## 可选：接入自己的 dotfiles

用户可以先用默认桌面，之后再将自己的配置放入 dotfiles。链接应写在个人 Home Manager 配置里。[huaijin 的链接模块](../../../home/huaijin/modules/dotfiles.nix) 是本仓库的现成示例。

下面的例子假设 `~/dotfiles` 中有 `niri/config.kdl` 和 `dms/`。保留前面启用 DMS 的 `home.nix` 导入。

```nix
{ config, ... }:

let
  link = relativePath:
    config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/dotfiles/${relativePath}";
in
{
  xdg.configFile."niri".source = link "niri";
  xdg.configFile."dms".source = link "dms";

  # 插件设置文件由个人 dotfiles 提供。
  programs.dank-material-shell.managePluginSettings = false;
}
```

- 将已经生成的配置复制或迁入 dotfiles 前，确认其中的 `include`、主题路径和启动命令适用于这台机器。整目录链接会让应用的配置写入落到 dotfiles 源目录。
- 如果只想接管部分文件，可以链接单个文件，例如 `xdg.configFile."niri/config.kdl"` 或 `xdg.configFile."dms/settings.json"`。为同一个目标保留一个写入者。采用自有的 `plugin_settings.json` 时，保留示例中的 `managePluginSettings = false;`。
- 如果已有自己的门户规则，可以额外链接到 `~/.config/xdg-desktop-portal/niri-portals.conf`。只复用 Niri 和 DMS 配置的用户可以沿用系统门户设置。
- 在第一次启用链接前检查源文件是否存在，并备份现有目标中的个人改动。若迁入的 dotfiles 已经含有 DMS 自启动配置，先选定一个启动入口，再应用配置。
