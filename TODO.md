# nixos-vm 待办清单

基于 2026-12-21 对 [nixos-vm](hosts/nixos-vm/default.nix) 的审查。P0 配置已修复并构建，桌面验收单独跟踪。P2、P3 按需选做。

## P0 · 输入法与 Zsh 密钥

- [x] **启用 Fcitx5 和 Rime。** [输入法模块](modules/input/fcitx5-rime.nix) 默认启用 Wayland 前端并提供美式键盘和 Rime 默认组。已用个人配置在临时目录部署雾凇词典，并在独立 D-Bus 会话确认默认组和 Rime 插件加载。
- [x] **修复 SOPS 链接并兼容手动配置。** [Home Manager](home/huaijin/modules/dotfiles.nix) 按模板实际路径生成链接。已验证构建产物指向运行时文件，Zsh 可读取非空密钥。无 `osConfig` 或无模板时不声明该文件。
- [x] **激活后验收。** 按 [README](README.md#启用-fcitx5-和雾凇拼音) 应用配置并重新登录 Niri。确认自动启动、GTK 和 VS Code 中文输入，并按 [Zsh 检查步骤](README.md#在-nixos-和其他发行版共用-zsh-配置) 验证新会话。

## P1 · 访问控制与日常维护

- [ ] **明确 SSH 仅允许公钥登录。** [主机配置](hosts/nixos-vm/configuration.nix) 已关闭密码认证，但键盘交互认证仍开启。审查时 PAM 认证链包含 `pam_deny`，未发现可直接通过 PAM 密码登录的证据。
  - 先确认已有公钥可登录并保留 VM 控制台。若要重装后自动恢复访问，将核对过的客户端公钥加入 `users.users.huaijin.openssh.authorizedKeys.keys`，私钥留在客户端。
  - 在 `services.openssh.settings` 加入 `KbdInteractiveAuthentication = false;` 和 `PubkeyAuthentication = true;`，保留 `PasswordAuthentication = false;` 与 `PermitRootLogin = "no";`。
  - 验收时保留原会话，用 `sudo sshd -T` 核对上述四项，再从宿主机新开一个公钥会话。
- [x] **设置旧系统版本的保留策略。** [通用配置](modules/default.nix) 默认每周清理系统 profile，保留当前和此前最多 4 代。回滚后额外保留更新的版本。已构建并核对定时器及服务脚本，详见[系统版本与垃圾回收](README.md#系统版本与垃圾回收)。
- [x] **首次定时清理后验收。** 激活后检查 `systemctl list-timers --all nix-gc.timer`。首次执行后用 `journalctl -u nix-gc.service -n 30` 和 `nixos-rebuild list-generations` 核对结果。
- [x] **控制引导菜单长度。** [VM 主机配置](hosts/nixos-vm/configuration.nix) 将 systemd-boot 的 NixOS 引导版本上限设为 5 代，旧系统版本由 GC 单独清理。
- [x] **激活后核对引导菜单。** 用 `sudo bootctl list` 确认 NixOS 引导版本不超过 5 代，并在有历史版本时检查旧版本条目。
- [ ] **移除弃用的 PipeWire JACK 选项。** 删除 [桌面模块](modules/desktop/default.nix) 中的 `jack.enable = lib.mkDefault true;`，避免全局修改 `LD_LIBRARY_PATH`。需要 JACK 时按应用使用 `pw-jack`。确认求值警告消失，并测试播放、录音和常用音频软件。

## P2 · 根据 VM 和个人工作流决定

- [ ] **评估 ZRAM。** 审查时 VM 有约 11 GiB 内存，无 Swap。若并行编译时内存吃紧，可在 [主机配置](hosts/nixos-vm/configuration.nix) 试用 `zramSwap = { enable = true; memoryPercent = 50; };`。用 `swapon --show` 检查设备，并比较同一构建任务的内存压力和耗时。
- [ ] **按宿主机能力启用虚拟机集成。** [硬件配置](hosts/nixos-vm/hardware-configuration.nix) 已导入 QEMU guest profile。若使用 libvirt，先检查宿主机是否提供 guest agent 通道，再在主机配置中启用 `services.qemuGuest.enable = true;`。从宿主机验证能否查询 Guest IP。使用 SPICE 时可另测 `services.spice-vdagentd.enable = true;`，在 Niri 中实际验证双向剪贴板。
- [ ] **决定 Fish 是否需要 API Key。** 默认登录 Shell 已配置为 [Zsh](modules/shell/zsh.nix)。仅在独立启动 Fish 也需要密钥时，优先让相关工具直接读取授权的运行时密钥文件，或单独生成 Fish 模板。用新会话验证工具可用，避免把密钥明文写进 Nix Store。
- [ ] **补齐全新机器的部署步骤。** [激活检查](home/huaijin/modules/dotfiles.nix) 只验证 `~/dotfiles` 目录存在。为必要的 Niri、DMS 等链接目标增加检查，缺失时报告具体路径。可选项允许缺失。
  - 在 README 记录两个仓库验证过的提交、准备 Dotfiles、注册新机器的 SOPS 解密身份、生成硬件配置和首次激活的顺序。用一台空白 VM 演练，确认桌面、SSH 和密钥加载均正常。系统回滚不会恢复外部 Dotfiles 内容。
- [ ] **决定是否统一主机名。** [Flake 输出](flake.nix) 为 `nixos-vm`，系统主机名为 `nixos`。保留现状时继续显式使用 `.#nixos-vm`。若希望自动选择输出，先核对 SSH 和局域网主机名依赖，再将 `networking.hostName` 改为 `"nixos-vm"`，验证 `nixos-rebuild build --flake .`。

## P3 · 清理与未来扩展

- [ ] **精简区域设置。** [主机配置](hosts/nixos-vm/configuration.nix) 中各项 `LC_*` 与默认的 `en_US.UTF-8` 相同。删除重复项后重新登录，用 `locale` 确认日期、数字和语言符合预期。
- [ ] **逐项核对设备权限。** 先确认哪些程序需要直接访问输入设备，再逐个测试移除 `input`、`audio`、`video` 附加组。重新登录后验证快捷键、音频和显示设备。保留有明确用途的权限。
- [ ] **复查 fnm 构建补丁。** [zsh.nix](modules/shell/zsh.nix) 为 fnm 1.39.0 补了 pkg-config 和 zstd。先用锁定的 nixpkgs 测试原版 `pkgs.fnm`，构建和 Zsh 初始化均通过后再移除覆盖。检查 fnm、mise 和项目开发环境对 Node.js 版本的选择是否一致。
- [ ] **添加第二台主机时再拆共享模块。** 区分 NixOS 与 Home Manager 入口，按实际复用需求抽出语言、SSH 等配置，复用 [Shell 入口](modules/shell/default.nix)。保留各主机的硬件、引导和 `system.stateVersion`，按主机分配 SOPS 解密权限。分别构建各主机，确认服务器未引入桌面依赖。
- [ ] **新装实体机时再评估存储方案。** 当前 Btrfs 已拆分 `/home` 和 `/nix`。如需自动分区或重启后清空根目录，分别在可丢弃的 VM 中试验 Disko、Impermanence，验证持久化目录、密钥和备份恢复。现有 VM 无需为此重分区。

## 验证流程

在仓库根目录执行以下命令。第一步只做求值，第二步构建系统，两步均不会切换运行中的系统。

```sh
nix eval --raw '.#nixosConfigurations.nixos-vm.config.system.build.toplevel.drvPath'
nixos-rebuild build --flake '.#nixos-vm'
```

准备应用变更时再执行 `sudo nixos-rebuild switch --flake '.#nixos-vm'`，随后按各项验收。P0 已通过完整系统构建。JACK 和 SSH 的建议仍未应用。
