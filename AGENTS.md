# AGENTS.md

本仓库的协作约定，AI 代理与人类贡献者共同遵守。

## 项目速览

- **network-assistant**（应用名「网工助手」）：面向网络工程师的 Flutter 工具集，含 34 部网络命令速查手册（4589 条命令）+ 74 个网络与运维工具，发布 Windows / Linux / macOS / iOS / Android 五平台。
- **离线优先**：70 个工具纯本地计算；IP 归属地、DNS 查询、WHOIS、网络诊断要联网（`needsNetwork: true`，
  卡片带 ☁ 标记）。
- 工具清单（`lib/ui/tools/tool_catalog.dart` 的 `kTools`，顺序即展示顺序）：
  子网计算器、子网划分、VLSM 规划、子网速查表、掩码互转、网段重叠检测、DHCP 地址池、
  IPv6 子网工具、IP 属性判断、IP 排序去重、IP 协议号、路由汇总、路由优先级、
  VLAN 地址规划、VLAN ID 校验、MAC 地址转换、MAC 地址厂商、带宽换算、带宽时延、DNS 服务器速查、
  IP 归属地、DNS 查询、WHOIS 查询、网络诊断、
  掩码二进制可视化、掩码数轴可视化、子网比特可视化、通配符掩码计算器、
  CIDR 地址空间可视化、路由路径绘图器、VLAN 隔离可视化、端口速率双工看板、
  AS 号校验、ACL 规则助手、DNS 记录校验器、IPAM 地址规划器、MTU 分片可视化、报文头部可视化、
  Chmod 权限、Umask 与文件权限计算器、磁盘水位预估、Fstab 生成与校验、Sysctl 参数生成器、
  Systemd Unit 生成器、路由配置生成、dmesg 关键字过滤、LVM 规划计算器、NVR 存储计算器、
  文件系统配额估算、RAID 容量计算器、lsblk 解析器、sshd_config 生成器、nginx 配置生成器、
  htpasswd 生成、tc 流量控制规则、iptables 规则、SSH 密钥生成器、
  备份窗口与 RPO/RTO 计算器、磁盘 IOPS / RAID 性能估算器、日志容量与保留估算器、K8s 节点与 Pod 资源规划计算器、
  fail2ban 配置生成器、防火墙规则生成器、sudoers 配置生成器、
  Prometheus 存储容量估算器、服务器并发与带宽估算器、ss / netstat 输出解析、端口规划表生成、
  Swap / ulimit 规划器、Docker daemon.json 生成器、auditd 审计规则生成器、TLS 安全配置生成器、
  Netplan 静态 IP 配置生成、网卡 Bond / Bridge / VLAN 配置生成。
- **工具范围**：只做网络工程相关的计算；健康、理财、社保等无关工具不要加进来。
- 应用图标来源是根目录的 `logo.jpg`（五平台共用，Windows 另出浅 / 深色托盘图标），由 `just icons` 整张等比缩放生成；iOS / macOS 用不透明 RGB 方形满幅图，Windows / Linux / Android / iOS / macOS 均由脚本一并写出。
- 网络计算全部写在 `lib/core/`（纯 Dart，不依赖 Flutter，可单独单测）：`ipv4.dart`、`ipv6.dart`、
  `number_format.dart`、`template.dart`（`fill` 占位符）。
- **命令速查**：数据源是 `assets/db/commands.json`（`tool/export_commands.py` 从速查库筛选导出，34 部 / 7 分类 / 4589 条），
  模型在 `lib/models/command_models.dart`，加载与检索在 `lib/services/command_store.dart`，页面在 `lib/ui/commands/`
  （`commands_tab` / `commands_page` / `cheatsheet_page` / `command_actions` / `command_icon`），文案在
  `lib/l10n/command_strings.dart`。导航栏第一个 tab 即「命令」，内嵌 `Navigator` 打开详情页。
- 联网能力在 `lib/services/`：`net_client.dart` / `net_probe.dart`（纯 `dart:io`）、`net_types.dart`
  （`NetReply` / `NetError`）、`json_util.dart`。工具页用 `NetToolStateMixin` + `ToolActionButton` + `NeedNetworkBadge`。
- 系统托盘只在 Windows 桌面版有：原生实现在 `windows/runner/tray_icon.cpp`（托盘图标 + 自绘右键菜单；
  图标与菜单背景 / 文字随浅色 / 深色展示模式切换，图标资源为 `tray_icon_light.ico` / `tray_icon_dark.ico`，
  菜单项图标运行时按当前配色现画），
  `flutter_window.cpp` 负责拦 `WM_CLOSE` 收进托盘、并通过 `network_assistant/tray` 通道收发
  （menu 文案、语言 / 展示模式切换、退出，关闭到托盘状态由设置同步）；Dart 侧是 `lib/services/tray_service_io.dart`（非 Windows 为无操作实现），
  设置在 `SettingsController.closeToTray`。改 runner 的 C++ 源码注意 UTF-8 编码（`/utf-8` 编译项已加）。
- 一个工具一个目录 `lib/ui/tools/<tool>/`：`defined.dart`、`<tool>_lang.dart`、`<tool>_strings.dart`、
  `<tool>_page.dart`，计算与数据放在同目录的 `<tool>.dart`。
- 多语言：`lib/l10n/`（`AppLanguage`、应用级文案 `AppStrings`、全局入口 `t`），工具语言包在
  `lib/ui/tools/<tool>/<tool>_lang.dart`，工具页内文案在 `<tool>_strings.dart`。
- 配色：`lib/theme/app_theme.dart` 的 `AppPalette`（深色 / 浅色），全局取色入口 `AppColors`；
  设置页 `lib/ui/settings_page.dart`，状态 `lib/state/settings_controller.dart`，
  本地存储 `lib/services/settings_store_io.dart`。
- 已知环境：Windows + Git Bash，`flutter` / `dart` 在 `D:\flutter\bin`；`just` 在
  `/d/env/bin/just-1.58.0-x86_64-pc-windows-msvc/just`；Android SDK 在 `D:\env\Android\Sdk`，
  `adbkey` 与 AVD 在 `D:\env\.android`（`tool/android-env.sh` 从注册表、环境变量与 PATH 统一探测，
  不写死盘符路径，补齐 `ANDROID_HOME` / `ANDROID_USER_HOME` / `ANDROID_AVD_HOME`）。Windows 原生 shell 里 justfile 经
  `cmd.exe` 调用 `flutter.bat` / `dart.bat`。

## 项目管理：一律用 justfile

**构建、测试、格式化、图标、截图、预览都走 `just` 配方**，不要临时敲长命令（也不要另写脚本绕过它）。
新增常规操作时先加配方，再在 README / 本文件里登记。

| 命令 | 作用 |
| --- | --- |
| `just` | 列出全部命令 |
| `just check` | 格式检查 + `flutter analyze` + 全部测试 + 辅助脚本自检（**提交前必跑**） |
| `just test` / `just analyze` / `just fmt` | 单项 |
| `just test-commands` / `just test-tools` / `just test-core` / `just test-widget` | 分组的测试 |
| `just dev` / `just run` / `just windows` / `just linux` / `just macos` / `just ios` / `just android` | 本地调试（`dev` 按系统自动选 Windows / macOS） |
| `just build-windows` / `just build-linux` / `just build-macos` / `just build-ios` / `just build-apk` | 五平台构建 |
| `just icons` / `just icons-check` | 由 `logo.jpg` 重新生成 / 校验五平台图标 |
| `just site` | 本地预览官网（docs/index.html） |

## 提交与推送（硬性要求）

**每次开发任务完成（功能、修复、重构、文档）后，必须立即 commit 并 push 到远程，不要留下未提交的工作区。**

流程：

1. 跑 `just check`，确保格式化、静态分析、测试全部通过；改过图标时再跑 `just icons-check`。
2. `git add -A`。`build/`、`.dart_tool/` 等产物已被 `.gitignore` 排除，不要提交。
3. 写提交信息（中文，一行摘要 + 可选正文，说明动机与影响），例如：

   ```text
   新增网段重叠检测工具

   - 并查集按冲突连通块分组，给出重叠关系与可复制报告
   - 补齐简中 / 繁中 / 英文文案与单元测试
   ```

4. `git push origin main`；分支尚未跟踪时用 `git push -u origin main`。
5. 推送失败（网络、凭证）时保留本地提交并明确告知用户；**禁止** `git push --force` 到 `main`。

## 版本发布（修改版本号时）

修改版本号（`pubspec.yaml` 的 `version`，并同步设置页 `kAppVersion`、Windows `Runner.rc` / 窗口标题、Linux 窗口标题等；改完跑 `just check`）时，必须同时完成 GitHub Release 发布，不能只改版本号：

1. **汇总本版本 Release 说明**：把这次版本开发的全部内容整理成中文 Release 内容，按「新增 / 改进 / 修复 / 数据更新」分点列出（突出新增工具、命令手册与重要修复），写成临时文件或变量，不要提交进仓库。
2. **提交并推送版本改动**后，打 tag 并推送，触发 `.github/workflows/release.yml` 构建五平台：
   ```bash
   git tag v1.3.0
   git push origin v1.3.0
   ```
   tag 格式为 `v<主>.<次>.<修订>`，必须与 `pubspec.yaml` 的版本号一致。
3. **写入 GitHub Release 内容**：在五平台构建完成前（避免 release job 先用自动生成的说明创建）用汇总好的说明创建 Release；若已存在则更新说明：
   ```bash
   gh release create v1.3.0 --title "Release v1.3.0" \
     --notes-file <说明文件> --verify-tag \
     || gh release edit v1.3.0 --title "Release v1.3.0" --notes-file <说明文件>
   ```
   已有 Release 时 workflow 只上传产物、不覆盖说明。
4. **确认五平台产物**：用 `gh run list --workflow=release.yml` / `gh run watch <run-id>` 等到 Action 完成，再用 `gh release view v1.3.0` 确认已上传：
   - `network-assistant-v1.3.0-windows-x64.zip`
   - `network-assistant-v1.3.0-linux-x64.tar.gz`
   - `network-assistant-v1.3.0-macos.zip`
   - `network-assistant-v1.3.0-ios-unsigned.zip`（未签名 iOS 包）
   - `network-assistant-v1.3.0-android.apk`
5. 发布失败时保留 tag 与 Release 说明并明确告知用户失败阶段；**禁止**删除 tag 或 `git push --force`。

## 代码约定

- 界面文案、注释、提交信息一律用中文；变量与 API 用英文。
- 严格通过 `dart format`（80 列）与 `analysis_options.yaml` 的 lint，不要用 `// ignore:` 绕过。
- 地址用无符号 32 位 `int` 表示，前缀 0 ~ 32（IPv4）/ 0 ~ 128（IPv6）；不要引入新依赖。
- 改计算逻辑就在 `test/ip_test.dart` / `test/tools_test.dart` 补单测；改命令数据 / 命令页就在 `test/commands_test.dart` 补测；改交互就在 `test/smoke_test.dart` 兜住。
- 新增工具步骤：
  1. 建目录 `lib/ui/tools/<tool>/`，先写计算与数据文件（纯 Dart，可单测）；
  2. 写 `<tool>_lang.dart`（五种语言的名称 + 卖点）与 `<tool>_strings.dart`（简中 / 繁中 / 英文三份，键必须一致，`test/tools_test.dart` 会校验）；
  3. 写 `<tool>_page.dart`，只拼装共享组件：`ToolPage` / `ToolTabbedPage`、`ToolSection`、
     `ToolResultList` + `ToolValue`、`ToolTextField` / `ToolTextArea`、`ToolHint`、`ToolSelect`；
  4. 写 `defined.dart` 暴露 `ToolInfo`（含 `category: ToolCategory.<分类>`），在 `tool_catalog.dart` 的 `kTools` 追加一行；
  5. 带 tab 的工具在 `tool_tabs.dart` 的 `kToolTabCounts` / `kToolTabs` 各加一行，tab 数用页面里的常量；
  6. 更新 README（五语言，默认英文）的工具表、`docs/index.html` 的卡片与 `docs/assets/i18n.js` 的译文；
  7. `just check` → 提交 → 推送。
- **工具页的 State 一律 `with AppAppearanceAware`**：工具页活在内嵌 `Navigator` 的路由里，
  切主题 / 语言时 `ListenableBuilder` 拿到的还是同一个页面实例，不加 mixin 不会重建，
  文案会停在旧语言。
- **工具页记住上次输入**：页面开头建 `ToolDraft('<工具 id>')`，输入框用
  `_draft.controller('字段', 默认值)`，选项改动调 `_draft.set` / `_draft.setEnum`；初值用
  `_draft.text / integer / enumOf` 读。空串与 null 语义不同：空串是「用户清空了」，要存下来。
  带 tab 的工具记得把 tab 存进草稿（键 `tab`）并在 `TabController` 监听里写回。
- **工具页文案走 `ToolStrings`**：`Map<AppLanguage, Map<String, String>>` + `toolStr` / `toolStrF`，
  取不到当前语言回落简体，再取不到显示键名。跨工具共用标签（复制 / 掩码 / 网络地址…）用 `kToolCommon`，
  不要在多个工具里重复翻译。带参数的话术写成 `{0}` 模板用 `toolStrF` 填充，不要拼句子。
- **结果复制**：行级复制用 `ToolResultList(copyMessage: ...)`，整块导出用 `copyToolText(context, text, msg)`。
- **平台命名**：`network_assistant` / `Network Assistant` / `网工助手`；Android 包名
  `com.freewu.network_assistant`，Windows `BINARY_NAME network_assistant`，仓库地址
  `https://github.com/freewu/network-assistant`（设置页 `kRepositoryUrl`）。
- **命令数据更新**：`python tool/export_commands.py [源 commands.db] [输出路径]`（源默认参考项目
  `../develop-assistant/assets/db/commands.db`），只筛选网络相关手册与分组；脚本不参与 `just check`。
- **MAC 厂商数据更新**：`python tool/export_oui.py` 从 `https://standards-oui.ieee.org/` 下载
  MA-L / MA-M / MA-S / IAB 四份 CSV，合并压缩写入 `assets/db/ieee_oui.tsv.gz`（工具页打开时懒加载）；
  脚本不参与 `just check`。
- **官网**：`docs/index.html` 是纯静态页，样式在 `docs/assets/site.css`，交互在 `docs/assets/site.js`，
  译文在 `docs/assets/i18n.js`（键为简体中文原文，语言代码 `zh-Hans` / `zh-Hant` / `en` / `ja` / `es`；
  `site.js` 按选择器采集文本与属性后回填，切语言同步 `<html lang>` 与 `data-site-lang` 并持久化到
  `localStorage.site-lang`）。主题由 `<html data-theme>` 驱动，`site.js` 负责手动切换并持久化到
  `site-theme`，同时把 `<picture><source media>` 改写为 `all` / `not all` 以让截图跟随主题；
  页面截图只使用 `docs/shots/` 下的 390×844 移动端图，每张图都有同名 `-light.png` 浅色版。
  首页 hero 手机预览宽 49% / `max-width: 273px`，底部「命令 / 工具 / 设置」三个菜单带可点击热点切换对应截图；
  窄于 960px 时隐藏顶部导航（避免长语言文案溢出）。Web 平台已移除；改了界面文案、工具卡片或截图后
  一并更新 `docs/index.html`、`docs/assets/i18n.js` 与五种语言的 README。
- **README**：默认 `README.md` 为英文，另有 `README.zh-Hans.md` / `README.zh-Hant.md` / `README.ja.md` /
  `README.es.md`，顶部语言栏互链；截图统一用 `docs/shots/` 的 390×844 移动端图并以 `<picture>` 配浅色版；
  工具名称、卖点与分类名与应用内五语言保持一致；版本下载链接随后续版本更新。
