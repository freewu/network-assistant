# network-assistant

<img src="logo.jpg" alt="应用图标" width="96" align="right" />

应用名「网工助手」，使用 Flutter 开发的一款面向网络工程师的离线工具集：子网 / 掩码 / VLAN / 路由这几块日常最常算的东西，都做成了点开就能用的小工具，
另外还保留了一台表达式计算器。支持深色 / 浅色主题与五种界面语言（简体中文、繁體中文、English、日本語、Español）。

<img src="docs/screenshots/tools.png" alt="工具页" width="880" />

| 子网计算 | 网段重叠检测 | DHCP 地址池 |
| --- | --- | --- |
| <img src="docs/screenshots/ip_calc.png" width="280" /> | <img src="docs/screenshots/cidr_overlap.png" width="280" /> | <img src="docs/screenshots/dhcp_pool.png" width="280" /> |
| **VLAN 地址规划** | **路由汇总** | **IPv6 子网工具** |
| <img src="docs/screenshots/vlan_planner.png" width="280" /> | <img src="docs/screenshots/route_sum.png" width="280" /> | <img src="docs/screenshots/ipv6_tool.png" width="280" /> |

## 功能

### 工具（23 个）

导航栏的「工具」页以应用商店的形式列出全部工具，点开即用。其中 19 个纯本地计算 / 内置表，
离线可用；**IP 归属地、DNS 查询、WHOIS 查询、网络诊断** 四个要联网（卡片上带 ☁ 标记），
且只在 Windows / Android / iOS 上出现，Web 版不展示。

| 工具 | 做什么 |
| --- | --- |
| 子网计算器 | 输入地址 + 前缀，一次给出网络地址、广播地址、掩码 / 反掩码、可用范围与主机数 |
| 子网划分 | 把一个大网段按新前缀等分成多个子网，列出每段的网络地址与可用范围 |
| VLSM 规划 | 按各行「名称 + 主机数」从大到小分配子网，尽量减少地址浪费，并标出装不下的需求 |
| 子网速查表 | 给一个地址，列出 `/0` ~ `/32` 每个前缀对应的网段、掩码、可用范围与主机数 |
| 掩码互转 | 单条与批量两种模式：前缀 / 点分掩码 / 反掩码 / CIDR 互转，批量可整列粘贴 |
| 网段重叠检测 | 批量检查一堆 CIDR 有没有互相重叠，按冲突分组，并给出重叠明细与可复制报告 |
| DHCP 地址池 | 扣掉网关与静态占用后算出可分配区间，并生成华为 VRP / 思科 IOS 的地址池配置 |
| IPv6 子网工具 | 压缩 / 展开写法互转、网段与掩码、可用范围、地址总数、接口标识与地址类型判断 |
| IP 属性判断 | 判断私网 / 公网 / 回环 / 链路本地 / 组播 / 保留等地址段，列出命中的全部属性 |
| IP 排序去重 | 粘贴一列地址（IPv4 / IPv6 / CIDR），按数值排序并去重，支持一行一个导出 |
| IP 协议号 | 常用 IANA 协议号对照表，可按数字或名称搜索（搜 `6` 先给出 TCP） |
| 路由汇总 | 多条明细路由合成最简汇总路由，标注是否精确覆盖（不多带地址） |
| 路由优先级 | 华为「优先级」与思科「管理距离 AD」对照表，按数值排序 |
| VLAN 地址规划 | 按 VLAN 数量与每 VLAN 主机数切分子网，给出网关、可用范围与 CSV 导出 |
| VLAN ID 校验 | 判断 VLAN ID 属于默认 / 普通 / 遗留 / 扩展 / 保留哪一类，能否用于业务 |
| MAC 地址转换 | 冒号 / 横线 / 连续 / Cisco 点分写法互转，另给 OUI、EUI-64 与链路本地地址 |
| 带宽换算 | 换算与传输两个 tab：bps 与 B/s 体系互换、按文件大小与链路速率算传输耗时 |
| 带宽时延 | 按带宽与 RTT 算 BDP，给出吃满带宽所需的 TCP 窗口、在途报文数与窗口缩放 |
| IP 归属地 ☁ | 查 IP 的国家、省市、经纬度、运营商与 ASN（ipwho.is），留空则查本机出口 IP |
| DNS 查询 ☁ | 经 DNS over HTTPS 查 A / AAAA / CNAME / MX / TXT / NS / SOA / SRV / CAA / PTR，可切 Google / Cloudflare |
| DNS 服务器 | 公共 DNS 与电信 / 联通 / 移动各省 DNS 地址速查（内置表，离线） |
| WHOIS 查询 ☁ | 经 RDAP 查域名 / IP 段的注册商、状态标记、域名服务器与注册 / 到期时间 |
| 网络诊断 ☁ | 三个 tab：TCP 探测（近似 ping）、端口扫描、HTTP 下载测速 |

- 每个工具都记得上次填的内容（键 `tool.<工具 id>`，值是一小段 JSON），离开页面时与停止输入 400 ms 后各写一次盘
- 有 tab 的工具可以在设置页选「默认标签页」（掩码互转、带宽换算、DHCP 地址池、网络诊断）
- 联网工具只发 HTTPS 请求（`dart:io` 的 `HttpClient`，桌面 / 移动端），Web 版不编译这些工具
- 结果行右侧自带复制按钮，批量类结果支持一次复制全部 / 复制报告
- 工具卡片右上角的图钉可以置顶，置顶数量可在设置页调整（2 ~ 5，默认 3）
- 工具页有搜索框，按名称与卖点过滤；搜不到时给空态提示与「清空搜索」
- 工具在「工具」tab 内部打开（内嵌 `Navigator`），底部导航始终保留，返回键回到应用列表

### 计算

自研词法 / 语法分析器 + 递归下降解析，支持完整运算符优先级、右结合幂运算与隐式乘法（`2π`、`3sin(x)`），
实时显示结果、历史记录可回填、支持 `ans` / `mem`，一键复制为 LaTeX，三角函数可在 DEG / RAD 之间切换。

| 类别 | 支持内容 |
| --- | --- |
| 三角 | `sin cos tan sec csc cot` 及反函数 `asin acos atan atan2` |
| 双曲 | `sinh cosh tanh asinh acosh atanh` |
| 指数对数 | `exp ln log lg log2`、任意幂 `x^y`、`√`、`cbrt`、`root(n,x)` |
| 取整 | `abs sign floor ceil round trunc frac`、`mod(a,b)` / `a % b` |
| 组合统计 | `fact`、`gamma`、`ncr`、`npr`、`gcd`、`lcm`、`min`、`max`、`avg`、`hypot` |
| 随机 | `rand()`、`randint(a,b)` |
| 高级 | 求和 `sum(expr, i, a, b)`、连乘 `prod(...)`、定积分 `integrate(f, x, a, b)`、数值求导 `diff(f, x, a)` |
| 常量 | `π e τ φ ∞` |

### 设置

- 外观：跟随系统 / 浅色 / 深色
- 语言：简体中文、繁體中文、English、日本語、Español（界面文案立即切换；各工具文案目前提供简体、繁体、英文三份，日文 / 西班牙文回落简体）
- 工具默认值：逐条设置带 tab 工具的默认标签页
- 系统托盘（仅 Windows 桌面版）：开「关闭窗口时最小化到托盘」后，点关闭按钮只是收进托盘，
  程序继续在后台跑；托盘图标单击恢复窗口、右键菜单可显示 / 隐藏、切换这个开关或退出
- 关于：版本、开源地址（一键复制）
- 设置只存在本机：Windows 在 `%APPDATA%\network-assistant\settings.json`，其他平台在 `~/.config/network-assistant/settings.json`

### Web 深链

`?page=tools` 打开工具页、`?page=settings` 打开设置页、`?page=tools&tool=cidr_overlap` 直接打开某个工具；
另支持 `?theme=light|dark` 与 `?lang=zh-Hans|zh-Hant|en|ja|es`（截图与分享用）。

工具 id：`ip_calc` `subnet_split` `vlsm` `subnet_sheet` `mask_tool` `cidr_overlap` `dhcp_pool` `ipv6_tool` `ip_check`
`ip_sort` `ip_protocol` `route_sum` `route_priority` `vlan_planner` `vlan_check` `mac_tool` `bandwidth`
`bdp` `ip_geo` `dns_lookup` `dns_servers` `whois` `net_diag`（后四个联网工具在 Web 上不可用）。

## 开发

项目用 justfile 管理，常规操作都走 `just`（在 WSL 里也会自动经 `cmd.exe` 换成 Windows 路径）：

```bash
just            # 列出全部命令
just check      # 格式检查 + 静态分析 + 全部测试（提交前必跑）
just run        # 本地运行；just web / just windows / just android 指定平台
just build-web  # 构建自包含的 Web 产物（本地 CanvasKit 与字体）
just icons      # 由 logo.jpg 重新生成 Web / Windows / Android 图标
just shots      # 重新生成 docs/ 下的截图（需 Chrome）
just site       # 本地预览官网（docs/index.html，默认 8766 端口）
```

- Flutter 3.47 / Dart 3.13
- 计算全部写在 `lib/core/`（纯 Dart，不依赖 Flutter，可单独单测）：`ipv4.dart`、`ipv6.dart`、表达式解析器等
- 每个工具一个目录，固定四件套：
  - `defined.dart`：`ToolInfo`（id、图标、颜色、页面构建器）
  - `<tool>_lang.dart`：五种语言的名称与卖点
  - `<tool>_strings.dart`：页面文案表 `ToolStrings`
  - `<tool>_page.dart`：页面，尽量只用共享组件拼装
  - 计算逻辑与数据放在同目录的 `<tool>.dart` 里，页面只负责取输入 + 拼结果
- 新增工具后在 `lib/ui/tools/tool_catalog.dart` 里登记；带 tab 的工具还要在 `lib/ui/tools/tool_tabs.dart` 里加一行

```
lib/
  core/        ipv4、ipv6、表达式解析、数字格式化
  l10n/        应用级文案（AppStrings）与语言包
  models/      置顶工具等数据模型
  services/    设置存储（io / web 两套实现）
  state/       SettingsController、外观通知
  theme/       AppColors 与主题
  ui/
    widgets/   计算器与通用组件
    tools/     工具页外壳（tool_page / tool_result_list / tool_field …）与各工具目录
docs/
  index.html          静态官网（截图在 docs/screenshots 与 docs/shots）
tool/                 图标生成、Web 字体、截图、Android 环境辅助脚本
test/
  core_test.dart     数字格式化与计算引擎
  ip_test.dart       IPv4 / IPv6 纯计算
  tools_test.dart    工具目录、文案完整性与各工具计算
  l10n_test.dart     应用级文案完整性
  latex_test.dart    表达式转 LaTeX
  smoke_test.dart    每个工具页在五种语言下都能渲染
```

协作约定（含「每次开发完成必须 commit 并 push」的硬性要求）见 [AGENTS.md](AGENTS.md)。

## 许可

见 [LICENSE](LICENSE)。
