# AGENTS.md

本仓库的协作约定，AI 代理与人类贡献者共同遵守。

## 项目速览

- **network-assistant**（应用名「网工助手」）：面向网络工程师的 Flutter 工具集，含 23 个网络工具 + 一台表达式计算器，支持 Web / Windows / Android / iOS。
- **离线优先**：19 个工具纯本地计算；IP 归属地、DNS 查询、WHOIS、网络诊断要联网（`needsNetwork: true`，
  卡片带 ☁ 标记），且只在非 Web 平台出现。
- 工具清单（`lib/ui/tools/tool_catalog.dart` 的 `kTools`，顺序即展示顺序）：
  子网计算器、子网划分、VLSM 规划、子网速查表、掩码互转、网段重叠检测、DHCP 地址池、
  IPv6 子网工具、IP 属性判断、IP 排序去重、IP 协议号、路由汇总、路由优先级、
  VLAN 地址规划、VLAN ID 校验、MAC 地址转换、带宽换算、带宽时延。
- **工具范围**：只做网络工程相关的计算；健康、理财、社保等无关工具不要加进来。
- 应用图标来源是根目录的 `logo.jpg`（Web / Windows / Android 共用），由 `just icons` 整张等比缩放生成。
- 网络计算全部写在 `lib/core/`（纯 Dart，不依赖 Flutter，可单独单测）：`ipv4.dart`、`ipv6.dart`；
  表达式解析与求值在 `lib/core/math_engine.dart`。
- 联网能力在 `lib/services/`：`net_client*.dart`（HTTP GET，非 Web 用 `dart:io`，Web 抛
  `unsupported`）、`net_probe*.dart`（TCP 探测，仅非 Web）、`net_types.dart`（`NetReply` / `NetError`）、
  `json_util.dart`。工具页用 `NetToolStateMixin` + `ToolActionButton` + `NeedNetworkBadge`。
- 系统托盘只在 Windows 桌面版有：原生实现在 `windows/runner/tray_icon.cpp`（托盘图标 + 右键菜单），
  `flutter_window.cpp` 负责拦 `WM_CLOSE` 收进托盘、并通过 `network_assistant/tray` 通道收发
  （menu 文案、开关状态、退出）；Dart 侧是 `lib/services/tray_service*.dart`（Web 空实现），
  设置在 `SettingsController.closeToTray`。改 runner 的 C++ 源码注意 UTF-8 编码（`/utf-8` 编译项已加）。
- 一个工具一个目录 `lib/ui/tools/<tool>/`：`defined.dart`、`<tool>_lang.dart`、`<tool>_strings.dart`、
  `<tool>_page.dart`，计算与数据放在同目录的 `<tool>.dart`。
- 多语言：`lib/l10n/`（`AppLanguage`、应用级文案 `AppStrings`、全局入口 `t`），工具语言包在
  `lib/ui/tools/<tool>/<tool>_lang.dart`，工具页内文案在 `<tool>_strings.dart`。
- 配色：`lib/theme/app_theme.dart` 的 `AppPalette`（深色 / 浅色），全局取色入口 `AppColors`；
  设置页 `lib/ui/settings_page.dart`，状态 `lib/state/settings_controller.dart`，
  本地存储 `lib/services/settings_store*.dart`。
- 已知环境：Windows + Git Bash，`flutter` / `dart` 在 `D:\flutter\bin`；`just` 在
  `/d/env/bin/just-1.58.0-x86_64-pc-windows-msvc/just`。Windows 原生 shell 里 justfile 经
  `cmd.exe` 调用 `flutter.bat` / `dart.bat`。

## 项目管理：一律用 justfile

**构建、测试、格式化、图标、截图、预览都走 `just` 配方**，不要临时敲长命令（也不要另写脚本绕过它）。
新增常规操作时先加配方，再在 README / 本文件里登记。

| 命令 | 作用 |
| --- | --- |
| `just` | 列出全部命令 |
| `just check` | 格式检查 + `flutter analyze` + 全部测试 + 辅助脚本自检（**提交前必跑**） |
| `just test` / `just analyze` / `just fmt` | 单项 |
| `just test-tools` / `just test-core` / `just test-widget` | 分组的测试 |
| `just run` / `just web` / `just windows` / `just android` | 本地调试 |
| `just build-web` / `just build-apk` / `just build-windows` | 构建（Web 默认自包含字体与 CanvasKit） |
| `just icons` / `just icons-check` | 由 `logo.jpg` 重新生成 / 校验各平台图标 |
| `just shots` / `just shots-check` | 重新生成 / 校验 `docs/screenshots/*.png`（需 Chrome） |
| `just preview` / `just site` | 本地预览构建产物 / 官网 |

## 提交与推送（硬性要求）

**每次开发任务完成（功能、修复、重构、文档）后，必须立即 commit 并 push 到远程，不要留下未提交的工作区。**

流程：

1. 跑 `just check`，确保格式化、静态分析、测试全部通过；改过图标 / 截图时再跑 `just icons-check` / `just shots-check`。
2. `git add -A`。`build/`、`.dart_tool/`、`web/fonts/` 等产物已被 `.gitignore` 排除，不要提交。
3. 写提交信息（中文，一行摘要 + 可选正文，说明动机与影响），例如：

   ```text
   新增网段重叠检测工具

   - 并查集按冲突连通块分组，给出重叠关系与可复制报告
   - 补齐简中 / 繁中 / 英文文案与单元测试
   ```

4. `git push origin main`；分支尚未跟踪时用 `git push -u origin main`。
5. 推送失败（网络、凭证）时保留本地提交并明确告知用户；**禁止** `git push --force` 到 `main`。

## 代码约定

- 界面文案、注释、提交信息一律用中文；变量与 API 用英文。
- 严格通过 `dart format`（80 列）与 `analysis_options.yaml` 的 lint，不要用 `// ignore:` 绕过。
- 地址用无符号 32 位 `int` 表示，前缀 0 ~ 32（IPv4）/ 0 ~ 128（IPv6）；不要引入新依赖。
- 改计算逻辑就在 `test/ip_test.dart` / `test/tools_test.dart` 补单测；改交互就在 `test/smoke_test.dart` 兜住。
- 新增工具步骤：
  1. 建目录 `lib/ui/tools/<tool>/`，先写计算与数据文件（纯 Dart，可单测）；
  2. 写 `<tool>_lang.dart`（五种语言的名称 + 卖点）与 `<tool>_strings.dart`（简中 / 繁中 / 英文三份，键必须一致，`test/tools_test.dart` 会校验）；
  3. 写 `<tool>_page.dart`，只拼装共享组件：`ToolPage` / `ToolTabbedPage`、`ToolSection`、
     `ToolResultList` + `ToolValue`、`ToolTextField` / `ToolTextArea`、`ToolHint`、`ToolSelect`；
  4. 写 `defined.dart` 暴露 `ToolInfo`，在 `tool_catalog.dart` 的 `kTools` 追加一行；
  5. 带 tab 的工具在 `tool_tabs.dart` 的 `kToolTabCounts` / `kToolTabs` 各加一行，tab 数用页面里的常量；
  6. 更新 README 的工具表与 `docs/index.html` 的卡片；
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
- **官网**：`docs/index.html` 是纯静态页，截图在 `docs/screenshots/`，由 `just shots` 从
  `build/web` 用无头 Chrome 生成；改了工具卡片或界面文案后一并更新。
