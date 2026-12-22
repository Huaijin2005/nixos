# NixOS 迁移进度文档

## 概述

从 CachyOS dotfiles 迁移到 NixOS，基于现有 `home/huaijin` 和 `host/nixos-vm` 配置进行模块化扩展。

- **目标环境**：QEMU/KVM 虚拟机
- **桌面环境**：niri + DMS (Dank Material Shell)
- **初始迁移日期**：2026-07-07
- **分层管理迁移实施**：2026-11-14

## 最新架构：分层管理（2026-11-14 实施）

### 原则

> **Nix 管环境，dotfiles 管内容，Home Manager 管链接。**

- dotfiles 保持普通文件，不转写成 Nix attrset；
- 通过 `mkOutOfStoreSymlink` 创建可变链接，修改 dotfiles 后无需 rebuild；
- 简单、稳定的配置继续由 Home Manager 生成；
- 一个目标路径只能有一个管理者，禁止 HM 与 dotfiles 争抢同一路径。

### 所有权

| 类别 | 归属 | 方式 |
|------|------|------|
| 软件包、systemd 服务、fonts 包、sops、系统配置 | NixOS / HM | 声明式 |
| nvim、niri、DMS、kitty、ghostty、wezterm | dotfiles | 整目录可变链接 |
| yazi、lazygit、fastfetch、starship | dotfiles | 整目录可变链接 |
| Zsh（默认登录 Shell，`.zshrc`、`.zimrc`、`.zsh/*.zsh`） | dotfiles | 按文件可变链接 |
| tmux（`~/.tmux.conf`） | dotfiles | 单文件可变链接 |
| Fish（备用） | Home Manager | 生成最小交互配置 |
| GTK settings、fontconfig | Home Manager | 继续生成 |
| GTK 主题资产、`.themes` | dotfiles | 可变链接 |
| fcitx5 rime 自定义文件、主题 | dotfiles | 具体文件/目录链接 |
| agent（`.agents`、`.omp`、`.pi`） | dotfiles | 整目录可变链接 |
| scripts、autostart、Pictures | 未链接 | 保持现状 |

### 核心文件

- `home/huaijin/modules/dotfiles.nix` 管理个人可变链接，包括 Niri、DMS、门户路由和输入法主题，并在用户激活前检查 dotfiles 目录。
- `modules/desktop/niri-dms/` 提供 Niri/DMS 的主机模块和 DMS 安装与用户服务模块。
- `home/huaijin/modules/terminal.nix`：只安装 kitty/ghostty/wezterm；配置由 dotfiles 提供。
- [Shell 模块](modules/shell/default.nix) 统一配置登录 Shell、备用 Fish 和两者共用的工具。详见[启用 Shell 模块](#启用-shell-模块)。
- `home/huaijin/modules/tools.nix`：安装文件管理、开发和截图等工具。
- `modules/editors/neovim.nix` 提供 Neovim 软件包。LazyVim 配置由用户自己的 dotfiles 提供。
- `home/huaijin/config/gtk.nix`：GTK 设置/fontconfig 继续由 HM 生成；主题资产链接在 `dotfiles.nix`。
- `home/huaijin/modules/fonts.nix` 安装用户的 Nerd Fonts 和 CJK 字体，并设置 fontconfig 回退顺序。
- `modules/editors/` 共享的 Home Manager 编辑器模块，由每台机器上的各个用户按需导入。

### 按用户启用编辑器

各主机的用户可以在自己的 Home Manager 配置中导入 `modules/editors`。例如，`home/huaijin/default.nix` 使用以下配置，其他位置按文件所在目录调整相对路径。

```nix
{
  imports = [
    ../../modules/editors
    ../../modules/editors/neovim.nix
  ];

  programs.vscode.profiles.default.userSettings = {
    "editor.fontSize" = 15;
    "nix.serverSettings".nixd.diagnostic.suppress = [ "sema-extra-with" ];
  };
}
```

- 导入 `modules/editors` 会安装 VS Code FHS、`nixd` 和 `nixfmt`，并生成 VS Code 的 Nix IDE 设置。Nix IDE 扩展可由用户自行从 Marketplace 安装。
- 按需单独导入 `modules/editors/neovim.nix` 安装 Neovim，各用户可以提供自己的配置。
- 仅安装 VS Code 时导入 `modules/editors/vscode.nix`。远程机器仅需要 Nix 语言服务器和格式化器时，可以导入 `modules/editors/nixd.nix`。
- 用户可以在 `programs.vscode.profiles.default.userSettings` 中追加设置或覆盖模块默认值。项目专用的 NixOS 或 Home Manager 选项表达式可以写入项目的 `.vscode/settings.json`。

### 按主机和用户启用 Niri 与 DMS

| 导入路径 | 作用 |
| --- | --- |
| `modules/desktop/niri-dms/` | 在 NixOS 主机启用 Niri、Dux Greeter（原 DMS Greeter）和 Niri 的桌面门户。 |
| `modules/desktop/niri-dms/home.nix` | 在 Home Manager 用户配置中安装 DMS，并启用 systemd 用户服务。该入口通过 `inputs.dms` 导入上游模块。仓库的 Flake 已通过 `home-manager.extraSpecialArgs` 传入 `inputs`。 |

`nixos-vm` 已导入主机入口，`huaijin` 已导入用户入口。其他主机或用户可以各自选择是否导入。Niri 和图形登录由主机选择，DMS 面板和个人配置由各用户选择。桌面基础服务和输入法由下面的独立主机模块提供。

DMS 的应用设置、剪贴板设置、插件配置和主题来自 dotfiles，Niri 的 DMS 配置片段也由同一份 dotfiles 提供。Home Manager 负责安装，并默认省略日历和 VPN 的可选依赖。动态主题和音频可视化沿用上游 Home Manager 模块的依赖默认值。在 dotfiles 提供启动入口前，NixOS 继续通过 Home Manager 的 systemd 用户服务启动 DMS。

`huaijin` 的个人模块链接其 dotfiles 中的 `xdg-desktop-portal/niri-portals.conf`，并保留 `~/.config/DankMaterialShell` 兼容路径。门户软件包由 Niri 的 NixOS 模块提供。

模块的开关使用可覆盖的默认值。比如用户可以启用日历集成，或者只导入 `home.nix` 并用 Home Manager 的 DMS 选项管理自己的设置。

```nix
{
  imports = [ ../../modules/desktop/niri-dms/home.nix ];
  programs.dank-material-shell.enableCalendarEvents = true;
}
```

### 按主机启用基础模块

`hosts/nixos-vm/default.nix` 已导入以下模块。其他主机可以按需选用，并用自己的 NixOS 设置覆盖模块默认值。

| 导入路径 | 作用 |
| --- | --- |
| `modules/input/fcitx5-rime.nix` | 默认启用 Fcitx5、Wayland 前端、Rime 和雾凇拼音。Home Manager 链接自定义文件和主题，用户词库保留在本机。 |
| `modules/desktop/` | 提供 PipeWire 及 ALSA、PulseAudio、JACK 兼容层。 |
| `modules/compatible/nix-ld.nix` | 为需要运行预编译 Linux 程序的主机启用 `nix-ld`。 |
| `modules/sops.nix` | 生成供 Nix 使用的 GitHub 认证文件及供 Zsh 使用的 `private-zsh` 模板。 |

### 系统版本与垃圾回收

[通用模块](modules/default.nix) 默认启用每周一次的 `nix-gc.timer`。关机期间错过的任务会在定时器重新启动后补跑。首次清理前请确认无需保留更早的回滚点。

1. `nix-gc.service` 先对 `/nix/var/nix/profiles/system` 执行 `nix-env --delete-generations +5`，保留当前系统 profile 指向的版本和之前最多 4 个版本。若 profile 已回滚，比当前版本更新的代也会保留。两次清理之间可以累积超过 5 代。
2. `nix-collect-garbage` 回收没有 GC 根引用的 Store 对象。此策略不删除个人 profile 的历史版本。

[VM 主机配置](hosts/nixos-vm/configuration.nix) 设置 `boot.loader.systemd-boot.configurationLimit = 5;`。每次更新引导菜单时，systemd-boot 最多列出最近 5 代 NixOS。两次 GC 之间，`nixos-rebuild list-generations` 仍可能列出更多版本。应用配置后用 `sudo bootctl list` 检查 NixOS 引导项，固件等其他条目不计入此上限。

主机可用 `nix.gc.dates = "daily";` 改为每天执行，或用 `nix.gc.automatic = false;` 关闭定时任务和上述版本清理步骤。启用时手动启动 `nix-gc.service` 也会删除旧系统版本。以下命令只查看状态。

```sh
nixos-rebuild list-generations
systemctl list-timers --all nix-gc.timer
journalctl -u nix-gc.service -n 30
```

### 启用 Shell 模块

在已启用 Home Manager 的 NixOS 主机上，从[主机入口](hosts/nixos-vm/default.nix)导入一次，传入已有用户名。

```nix
imports = [
  (import ../../modules/shell { user = "huaijin"; })
];
```

| 文件 | 职责 |
| --- | --- |
| [default.nix](modules/shell/default.nix) | 导入两种 Shell，为指定用户安装 tmux、Starship、zoxide、eza、trash-cli，并设置 `STARSHIP_CONFIG`。 |
| [zsh.nix](modules/shell/zsh.nix) | 启用 Zsh，设为指定用户的登录 Shell，提供 fnm 和 mise。 |
| [fish.nix](modules/shell/fish.nix) | 启用备用 Fish，通过 Home Manager 为指定用户初始化 Starship。运行 `fish` 进入，用 `exit` 返回。 |

Zsh 的 `enableGlobalCompInit = false` 对整台主机生效。系统仍提供补全路径，Zim 的 `completion` 模块负责调用 `compinit`。未使用 Zim 的用户需要自行初始化补全。

个人链接由 [home/huaijin/modules/dotfiles.nix](home/huaijin/modules/dotfiles.nix) 维护，包括 Zsh、Zim、Starship、tmux 和可选的 SOPS 模板链接。新用户自行选择链接，默认 Starship 路径为 `$XDG_CONFIG_HOME/starship/starship.toml`。

应用后重新登录，用 `getent passwd huaijin | cut -d: -f7` 确认路径以 `/bin/zsh` 结尾。Zim 启用扩展通配符时，命令中的 Flake 引用需加引号，例如 `nixos-rebuild build --flake '.#nixos-vm'`。

### 启用 Fcitx5 和雾凇拼音

[VM 入口](hosts/nixos-vm/default.nix) 已导入 [输入法模块](modules/input/fcitx5-rime.nix)。模块设置 `i18n.inputMethod.enable = lib.mkDefault true;`，其他主机导入同一模块即可启用，显式设为 `false` 可关闭。在仓库根目录应用配置后，注销并重新登录 Niri。

```sh
sudo nixos-rebuild switch --flake '.#nixos-vm'
```

Niri 会话通过 XDG 自动启动 Fcitx5，无需额外添加启动命令。新用户默认组包含美式键盘和 Rime。按 `Ctrl+Space` 切换输入法，在 GTK 应用和 VS Code 中试打中文。如果已有 `~/.config/fcitx5/profile`，它会优先于系统默认组。可运行 `fcitx5-configtool` 确认组内有 Rime。若应用仍处于英文模式，检查 Rime 的 ASCII 模式，当前 Dotfiles 为 Kitty 和 Code 设置了初始英文模式。

雾凇数据通过 `fcitx5-rime.override` 的 `rimeDataPkgs` 提供。个人 [Dotfiles 链接](home/huaijin/modules/dotfiles.nix) 中的 `default.custom.yaml` 使用 `__include: rime_ice_suggestion:/` 选择雾凇预设。其他用户复用模块时也需要该配置才能使用相同的默认方案。

### 在 NixOS 和其他发行版共用 Zsh 配置

共用的 `~/dotfiles/shell/.zshrc` 在 `~/.zsh/private.zsh` 存在时加载它。各系统共用入口，密钥的存放方式可以不同。

- **NixOS** 通过 `sops secrets/secrets.yaml` 编辑加密数据。[SOPS 模块](modules/sops.nix) 将 `deepseek_api_key` 渲染为 `DEEPSEEK_API_KEY`。应用系统配置后，Home Manager 使用模板的 `path` 链接到运行时文件，当前为 `/run/secrets/rendered/private-zsh`。不要直接修改生成文件。新机器需先将对应的解密身份加入 SOPS 接收者并更新加密文件。
- **CachyOS 等未使用该模板的系统** 继续手动维护 `~/.zsh/private.zsh`，沿用 `export 变量名=值` 的写法。保持文件权限为 `0600`，将明文放在 Git 工作区之外。独立 Home Manager 没有 `osConfig` 时也不会声明这个链接。该方式不会自动向其他系统分发密钥。
- **首次迁移** 先备份已有私有文件，核对所需变量再切换。当前模板只导出 DeepSeek 密钥。新增变量需在加密文件、`sops.secrets` 和模板中同步声明。当前模板权限为 `root:wheel 0640`，同组用户也可读取。

激活后用以下命令检查链接和新 Zsh 会话，成功时退出码为 0。默认登录 Shell 为 Zsh。Fish 不会主动加载 Zsh 文件，但从 Zsh 启动时会继承已导出的环境变量。

```sh
test -r ~/.zsh/private.zsh
env -u DEEPSEEK_API_KEY zsh -ic '[[ -n "$DEEPSEEK_API_KEY" ]]'
```

### 链接形式

```
~/.config/nvim
  -> /nix/store/...-home-manager-files/.config/nvim
  -> /nix/store/...-hm_nvim
  -> /home/huaijin/dotfiles/tools/.config/nvim
```

这些普通配置链接的最终目标是 `~/dotfiles` 工作区，因此修改 dotfiles 后只需重载对应应用，无需 `nixos-rebuild`。

### 验证

以下是 2026-11-14 的分层管理迁移记录。

- `nixos-rebuild build --flake '.#nixos-vm'`：通过。
- 构建时新增 16 个 derivations，包含 `home-manager-files`、字体、fnm/mise、DMS/niri 链接等。
- 实际激活命令：`sudo nixos-rebuild switch --flake '.#nixos-vm'`。

### 已知限制

1. **fish 未迁移**：fish 继续由 HM 生成；dotfiles 中的 fish 配置仅在非 NixOS 发行版使用。
2. **运行时写回**：DMS 的 `~/.config/dms`、niri 的 `dms/*.kdl`、nvim 的 `lazy-lock.json` 会写回 dotfiles，这是可变链接的预期行为。
3. **fnm 打包修复**：当前 nixpkgs 的 `fnm 1.39.0` 缺少 `pkg-config`/`zstd` 构建依赖，`modules/shell/zsh.nix` 中通过 `overrideAttrs` 补齐。
4. **conda 路径**：dotfiles 的 `setup.zsh` 仍检查 `~/miniconda3`；NixOS 未安装 conda，fallback 不会中断 shell。
5. **private-zsh** 由 [SOPS 与 Home Manager 协作管理](#在-nixos-和其他发行版共用-zsh-配置)。
6. **scripts/autostart/Pictures**：本次未链接，保持在 dotfiles 中不生效。

> 说明：以下 Phase 1-5 表格是 2026-07-07 的初始迁移记录；2026-11-14 的分层管理已替代其中的配置生成方式。

## 目录结构变化

```
修改前：
home/huaijin/
└── default.nix              (21 行)

修改后：
home/huaijin/
├── default.nix              (重写，约 80 行)
├── config/
│   ├── niri.nix             (新增，约 230 行)
│   ├── neovim.nix           (新增，约 20 行)
│   ├── fcitx5.nix           (新增，约 45 行)
│   └── gtk.nix              (新增，约 70 行)
└── modules/
    ├── dms.nix              (新增，约 160 行)
    ├── terminal.nix         (新增，约 140 行)
    ├── fonts.nix            (新增，约 55 行)
    └── tools.nix            (新增，约 60 行)
```

## 完成状态

### ✅ Phase 1: 系统级配置 (已完成)

| 文件 | 状态 | 说明 |
|------|------|------|
| `flake.nix` | ✅ | 添加 DMS input (`github:AvengeMedia/DankMaterialShell/stable`) |
| `modules/default.nix` | ✅ | 共享 Flakes、非自由软件许可和每周 GC 策略 |
| `modules/sops.nix` | ✅ | 管理 github_token、deepseek_api_key 与对应模板 |
| `hosts/nixos-vm/configuration.nix` | ✅ | 新增 niri/pipewire/fcitx5/fonts/xdg-portal 等系统级配置 |

### ✅ Phase 2: Home Manager 子模块 (已完成)

| 文件 | 状态 | 说明 |
|------|------|------|
| `modules/desktop/niri-dms/home.nix` | ✅ | DMS 安装和 systemd 用户服务，现由用户按需导入 |
| `modules/shell/` | ✅ | 主机导入并指定用户，个人链接仍由 home 管理 |
| `home/huaijin/modules/terminal.nix` | ✅ | 只安装 kitty/ghostty/wezterm；配置由 dotfiles 提供（2026-11-14） |
| `home/huaijin/modules/fonts.nix` | ✅ | 字体包 + fontconfig；新增 CodeNewRoman/FiraMono（2026-11-14） |
| `home/huaijin/modules/tools.nix` | ✅ | 只安装工具；配置由 dotfiles 提供（2026-11-14） |

### ✅ Phase 3: 复杂配置链接 (已完成)

| 文件 | 状态 | 说明 |
|------|------|------|
| `home/huaijin/config/niri.nix` | ✅ 已删除 | niri 配置完全由 dotfiles 接管（2026-11-14） |
| `modules/editors/neovim.nix` | ✅ | 只安装 Neovim，LazyVim 配置由个人 dotfiles 提供 |
| Fcitx5 / Rime | ✅ | 主机模块安装输入法，用户模块链接自定义文件和主题 |
| `home/huaijin/config/gtk.nix` | ✅ | GTK 设置/光标由 HM；主题资产由 dotfiles 提供 |

### ✅ Phase 4: 入口文件更新 (已完成)

| 文件 | 状态 | 说明 |
|------|------|------|
| `home/huaijin/default.nix` | ✅ | 导入 `modules/dotfiles.nix`；移除 `config/niri.nix` import（2026-11-14） |

### ✅ Phase 5: 验证 (已完成)

| 任务 | 状态 | 说明 |
|------|------|------|
| 更新 `flake.lock` | ✅ | 已执行 `nix flake lock --update-input dms` |
| `nixos-rebuild build`（2026-11-14） | ✅ | 分层管理改造后构建通过 |
| 构建包数量 | — | 本次新增 16 个 derivations |
| 实际激活 | ⏳ | 需要执行 `sudo nixos-rebuild switch --flake '.#nixos-vm'` |

---

## 注意事项 / 待办项

### 🔴 部署前必做

1. **DMS 首次启动**：首次登录后运行 `dms setup` 来生成/更新 `dms/*.kdl` 文件
2. 新主机部署前确认 SOPS 能解密当前密钥，参见[跨发行版 Zsh 配置](#在-nixos-和其他发行版共用-zsh-配置)。

### 🟡 已知问题

1. **DMS niri 模块未使用**：`inputs.dms.homeModules.niri` 依赖 `niri-flake` 的 `config.lib.niri.actions`，我们使用 nixpkgs 的 `programs.niri`；niri 配置现在完全由 dotfiles 提供。
2. **conda/fnm**：`fnm` 已通过 `overrideAttrs` 修复并安装；conda 仍按 dotfiles 的 `~/miniconda3` 路径检查，缺失时 fallback 不会中断 shell。
3. **fish 未迁移**：fish 继续由 HM 生成，dotfiles 的 fish 配置仅在非 NixOS 发行版使用。

### 🟢 已知限制

1. **VM 中 blur 不可用**：niri 的 blur 需要 GPU 加速，VM 中可设 `WLR_RENDERER=pixman` 使用软件渲染
2. **Tela-circle-Dark 图标**：nixpkgs 中无此图标主题，GTK 设置中指向了它但实际使用系统默认图标
3. **终端字体**：已安装 `nerd-fonts.code-new-roman` 和 `nerd-fonts.fira-mono`，与 dotfiles 终端配置一致。
4. **lxgw-wenkai-mono**：nixpkgs 中无此包，使用 lxgw-wenkai-screen 替代。

---

## 文件清单（代码行数）

| 文件 | 行数 | 类型 |
|------|------|------|
| `flake.nix` | ~62 | 修改 |
| `modules/default.nix` | ~35 | 修改 |
| `modules/sops.nix` | ~97 | 修改 |
| `modules/editors/` | 5 个模块 | 共享的 VS Code、Nix 开发工具和可选的 Neovim |
| `modules/desktop/niri-dms/` | 2 个模块 | Niri/DMS 主机入口和 DMS 用户入口 |
| `hosts/nixos-vm/configuration.nix` | ~226 | 修改 |
| `home/huaijin/default.nix` | ~80 | 修改 |
| `home/huaijin/modules/dotfiles.nix` | ~117 | 新增（2026-11-14） |
| `modules/shell/` | 3 个文件 | 公共入口、Zsh 和 Fish |
| `home/huaijin/modules/terminal.nix` | ~20 | 修改（2026-11-14） |
| `home/huaijin/modules/fonts.nix` | ~60 | 修改（2026-11-14） |
| `home/huaijin/modules/tools.nix` | ~50 | 修改（2026-11-14） |
| `home/huaijin/config/niri.nix` | — | 已删除（2026-11-14） |
| `home/huaijin/config/gtk.nix` | ~62 | 修改（2026-11-14） |
