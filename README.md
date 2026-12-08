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
| zsh（`.zshrc`、`.zimrc`、`.zsh/*.zsh`） | dotfiles | 按文件可变链接 |
| tmux（`~/.tmux.conf`） | dotfiles | 单文件可变链接 |
| fish | Home Manager | 继续生成最小配置 |
| GTK settings、fontconfig | Home Manager | 继续生成 |
| GTK 主题资产、`.themes` | dotfiles | 可变链接 |
| fcitx5 rime 自定义文件、主题 | dotfiles | 具体文件/目录链接 |
| agent（`.agents`、`.omp`、`.pi`） | dotfiles | 整目录可变链接 |
| scripts、autostart、Pictures | 未链接 | 保持现状 |

### 核心文件

- `home/huaijin/modules/dotfiles.nix` 管理通用可变链接，并在用户激活前检查 dotfiles 目录。
- `modules/desktop/niri-dms/` 集中管理 Niri、DMS 系统与用户模块，以及桌面专用 dotfiles 链接。
- `home/huaijin/modules/terminal.nix`：只安装 kitty/ghostty/wezterm；配置由 dotfiles 提供。
- `home/huaijin/modules/shell.nix`：fish 继续由 HM 生成；zsh/tmux 只安装软件包，配置由 dotfiles 提供。
- `home/huaijin/modules/tools.nix`：只安装工具；配置由 dotfiles 提供。
- `home/huaijin/config/neovim.nix`：只安装 neovim；LazyVim 配置由 dotfiles 提供。
- `home/huaijin/modules/dotfiles.nix` 链接通用 Rime 自定义文件和输入法主题。DMS 主题链接由桌面模块管理。
- `home/huaijin/config/gtk.nix`：GTK 设置/fontconfig 继续由 HM 生成；主题资产链接在 `dotfiles.nix`。
- `home/huaijin/modules/fonts.nix` 安装用户的 Nerd Fonts 和 CJK 字体，并设置 fontconfig 回退顺序。
- `modules/editors/` 共享的 Home Manager 编辑器模块，由每台机器上的各个用户按需导入。

### 按用户启用编辑器

各主机的用户可以在自己的 Home Manager 配置中导入 `modules/editors`。例如，`home/huaijin/default.nix` 使用以下配置，其他位置按文件所在目录调整相对路径。

```nix
{
  imports = [ ../../modules/editors ];

  programs.vscode.profiles.default.userSettings = {
    "editor.fontSize" = 15;
    "nix.serverSettings".nixd.diagnostic.suppress = [ "sema-extra-with" ];
  };
}
```

- 导入整个目录会安装 VS Code FHS、`nixd` 和 `nixfmt`，并生成 VS Code 的 Nix IDE 设置。Nix IDE 扩展可由用户自行从 Marketplace 安装。
- 仅安装 VS Code 时导入 `modules/editors/vscode.nix`。远程机器仅需要 Nix 语言服务器和格式化器时，可以导入 `modules/editors/nixd.nix`。
- 用户可以在 `programs.vscode.profiles.default.userSettings` 中追加设置或覆盖模块默认值。项目专用的 NixOS 或 Home Manager 选项表达式可以写入项目的 `.vscode/settings.json`。

### 按主机和用户启用 Niri 与 DMS

| 导入路径 | 作用 |
| --- | --- |
| `modules/desktop/niri-dms/` | 在 NixOS 主机启用 Niri、Dux Greeter（原 DMS Greeter）和 Niri 的桌面门户。 |
| `modules/desktop/niri-dms/home.nix` | 在 Home Manager 用户配置中安装 DMS，并启用 systemd 用户服务。该入口通过 `inputs.dms` 导入上游模块。仓库的 Flake 已通过 `home-manager.extraSpecialArgs` 传入 `inputs`。 |
| `modules/desktop/niri-dms/dotfiles.nix` | 可选地从用户的 `~/dotfiles` 链接 Niri、门户路由、DMS 和 Fcitx5 的 DMS 主题，包含旧的 `~/.config/DankMaterialShell` 兼容路径。选择此入口时需准备对应源文件。 |

`nixos-vm` 已导入主机入口，`huaijin` 已导入两个用户入口。其他主机或用户按需添加对应的 `imports`。Niri 和图形登录由主机选择，DMS 面板和链接由各用户选择。桌面基础服务和输入法由下面的独立主机模块提供。

DMS 的应用设置、剪贴板设置、插件配置和主题来自 dotfiles，Niri 的 DMS 配置片段也由同一份 dotfiles 提供。Home Manager 负责安装，并默认省略日历和 VPN 的可选依赖。动态主题和音频可视化沿用上游 Home Manager 模块的依赖默认值。在 dotfiles 提供启动入口前，NixOS 继续通过 Home Manager 的 systemd 用户服务启动 DMS。

选择 dotfiles 入口的用户使用其中的 `xdg-desktop-portal/niri-portals.conf`。门户软件包仍由 Niri 的 NixOS 模块提供。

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
| `modules/input/fcitx5-rime.nix` | 配置 Fcitx5 Wayland 前端、Rime、雾凇拼音及相关插件。用户词库和主题仍由 Home Manager 链接。 |
| `modules/desktop/` | 提供 PipeWire 及 ALSA、PulseAudio、JACK 兼容层。 |
| `modules/compatible/nix-ld.nix` | 为需要运行预编译 Linux 程序的主机启用 `nix-ld`。 |
| `modules/sops.nix` | 管理本仓库的加密设置，生成 GitHub 认证模板，并通过 `nix.settings.netrc-file` 将模板路径提供给 Nix。 |

### 链接形式

```
~/.config/nvim
  -> /nix/store/...-home-manager-files/.config/nvim
  -> /nix/store/...-hm_nvim
  -> /home/huaijin/dotfiles/tools/.config/nvim
```

最终目标始终是 `~/dotfiles` 工作区，因此修改 dotfiles 后只需重载对应应用，无需 `nixos-rebuild`。

### 验证

以下是 2026-11-14 的分层管理迁移记录。

- `nixos-rebuild build --flake .#nixos-vm`：通过。
- 构建时新增 16 个 derivations，包含 `home-manager-files`、字体、fnm/mise、DMS/niri 链接等。
- 实际激活命令：`sudo nixos-rebuild switch --flake .#nixos-vm`。

### 已知限制

1. **fish 未迁移**：fish 继续由 HM 生成；dotfiles 中的 fish 配置仅在非 NixOS 发行版使用。
2. **运行时写回**：DMS 的 `~/.config/dms`、niri 的 `dms/*.kdl`、nvim 的 `lazy-lock.json` 会写回 dotfiles，这是可变链接的预期行为。
3. **fnm 打包修复**：当前 nixpkgs 的 `fnm 1.39.0` 缺少 `pkg-config`/`zstd` 构建依赖，`shell.nix` 中通过 `overrideAttrs` 补齐。
4. **conda 路径**：dotfiles 的 `setup.zsh` 仍检查 `~/miniconda3`；NixOS 未安装 conda，fallback 不会中断 shell。
5. **private-zsh**：`~/.zsh/private.zsh` 指向 sops 生成的 `/run/secrets/private-zsh`；文件不存在时 dotfiles 的 `.zshrc` 会自动跳过。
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
    ├── shell.nix            (新增，约 180 行)
    ├── terminal.nix         (新增，约 140 行)
    ├── fonts.nix            (新增，约 55 行)
    └── tools.nix            (新增，约 60 行)
```

## 完成状态

### ✅ Phase 1: 系统级配置 (已完成)

| 文件 | 状态 | 说明 |
|------|------|------|
| `flake.nix` | ✅ | 添加 DMS input (`github:AvengeMedia/DankMaterialShell/stable`) |
| `modules/default.nix` | ✅ | 提取共享 NixOS 配置 (nix flakes + allowUnfree) |
| `modules/sops.nix` | ✅ | 新增 deepseek_api_key, hf_token, mineru_api_key + private-zsh 模板 |
| `hosts/nixos-vm/configuration.nix` | ✅ | 新增 niri/pipewire/fcitx5/fonts/xdg-portal 等系统级配置 |

### ✅ Phase 2: Home Manager 子模块 (已完成)

| 文件 | 状态 | 说明 |
|------|------|------|
| `modules/desktop/niri-dms/home.nix` | ✅ | DMS 安装和 systemd 用户服务，现由用户按需导入 |
| `home/huaijin/modules/shell.nix` | ✅ | Fish 由 HM 生成；zsh/tmux 配置由 dotfiles 提供（2026-11-14） |
| `home/huaijin/modules/terminal.nix` | ✅ | 只安装 kitty/ghostty/wezterm；配置由 dotfiles 提供（2026-11-14） |
| `home/huaijin/modules/fonts.nix` | ✅ | 字体包 + fontconfig；新增 CodeNewRoman/FiraMono（2026-11-14） |
| `home/huaijin/modules/tools.nix` | ✅ | 只安装工具；配置由 dotfiles 提供（2026-11-14） |

### ✅ Phase 3: 复杂配置链接 (已完成)

| 文件 | 状态 | 说明 |
|------|------|------|
| `home/huaijin/config/niri.nix` | ✅ 已删除 | niri 配置完全由 dotfiles 接管（2026-11-14） |
| `home/huaijin/config/neovim.nix` | ✅ | 只安装 neovim；LazyVim 配置由 dotfiles 提供 |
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
| 实际激活 | ⏳ | 需要执行 `sudo nixos-rebuild switch --flake .#nixos-vm` |

---

## 注意事项 / 待办项

### 🔴 部署前必做

1. **DMS 首次启动**：首次登录后运行 `dms setup` 来生成/更新 `dms/*.kdl` 文件
2. **SOPS 密钥更新**：`secrets/secrets.yaml` 需要重新加密，添加 deepseek_api_key/hf_token/mineru_api_key
3. **private-zsh 模板**：SOPS 模板输出到 `/run/secrets/private-zsh`，由 shell.nix 自动 source；需要将 .sops.yaml 中的对应 age 密钥配置好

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
| `modules/editors/` | 4 个模块 | 共享的 VS Code 和 Nix 开发工具 |
| `modules/desktop/niri-dms/` | 3 个模块 | Niri/DMS 主机入口、用户入口和可选链接 |
| `hosts/nixos-vm/configuration.nix` | ~226 | 修改 |
| `home/huaijin/default.nix` | ~80 | 修改 |
| `home/huaijin/modules/dotfiles.nix` | ~117 | 新增（2026-11-14） |
| `home/huaijin/modules/shell.nix` | ~60 | 修改（2026-11-14） |
| `home/huaijin/modules/terminal.nix` | ~20 | 修改（2026-11-14） |
| `home/huaijin/modules/fonts.nix` | ~60 | 修改（2026-11-14） |
| `home/huaijin/modules/tools.nix` | ~50 | 修改（2026-11-14） |
| `home/huaijin/config/niri.nix` | — | 已删除（2026-11-14） |
| `home/huaijin/config/neovim.nix` | ~13 | 修改（2026-11-14） |
| `home/huaijin/config/gtk.nix` | ~62 | 修改（2026-11-14） |
