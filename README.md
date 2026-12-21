# network-assistant

<img src="logo.jpg" alt="应用图标" width="96" align="right" />

应用名「网工助手」，使用 Flutter 开发的一款面向网络工程师的离线工具集：内置 34 部网络命令速查手册（4589 条命令），
以及子网 / 掩码 / VLAN / 路由这些日常最常算的工具，点开就能用。只发布 Windows / Linux / macOS / iOS / Android 五个平台，
支持深色 / 浅色主题与五种界面语言（简体中文、繁體中文、English、日本語、Español）。

<img src="docs/screenshots/tools.png" alt="工具页" width="880" />

| 子网计算 | 网段重叠检测 | DHCP 地址池 |
| --- | --- | --- |
| <img src="docs/screenshots/ip_calc.png" width="280" /> | <img src="docs/screenshots/cidr_overlap.png" width="280" /> | <img src="docs/screenshots/dhcp_pool.png" width="280" /> |
| **VLAN 地址规划** | **路由汇总** | **IPv6 子网工具** |
| <img src="docs/screenshots/vlan_planner.png" width="280" /> | <img src="docs/screenshots/route_sum.png" width="280" /> | <img src="docs/screenshots/ipv6_tool.png" width="280" /> |

## 功能

### 命令（离线速查）

导航栏第一个「命令」页以应用商店的形式列出全部内置速查手册：顶部分类下拉按 7 个网络领域筛选，
搜索框在全部手册的命令与说明里检索，点卡片进入详情页可按分组浏览、页内搜索并一键复制命令。

| 领域 | 内置手册 |
| --- | --- |
| 系统与 Shell | Linux 常用命令（系统 / 网络排查 / 防火墙）、Windows CMD（网络诊断）、`tc` 流量控制、Linux 性能（CPU / 内存 / 磁盘 IO / 网络排查与 perf 剖析） |
| 网络诊断与抓包 | `curl`、`nmap`、`tcpdump`、Wireshark 显示过滤器、`nc` 端口监听与转发 |
| 压测与性能 | `ab`、`wrk`、`wrk2`、`k6`、`vegeta`、`hey` |
| 容器与 Kubernetes | Docker、`K8S`（Service / Ingress 与排障）、`nerdctl`、`istioctl`、`cilium` |
| Web 服务与负载均衡 | Nginx、OpenResty、APISIX、Traefik、HAProxy、Keepalived |
| 安全与证书 | `openssl`、`certbot`、`ssh-keygen` |
| 虚拟化与带外管理 | `virsh`（KVM）、ESXi `esxcli`、XenServer `xe`、`ipmitool`、`racadm` |

- 数据在构建期导出为 `assets/db/commands.json`（`tool/export_commands.py`），运行时纯离线加载，无数据库依赖
- 共 34 部手册 / 7 个领域 / 4589 条命令；整部保留的网络手册带「常用组合」与「常见问题」
- 命令行点击或点右侧复制按钮都会复制并提示；分类下拉与搜索可叠加使用

### 工具（57 个）

导航栏的「工具」页以应用商店的形式列出全部工具，点开即用。其中 53 个纯本地计算 / 内置表，
**IP 归属地、DNS 查询、WHOIS 查询、网络诊断** 四个要联网（卡片上带 ☁ 标记）。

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
| MAC 地址厂商 | 输入 MAC 查 IEEE OUI 注册厂商、分配前缀、注册表与厂商地址（内置离线数据） |
| 带宽换算 | 换算与传输两个 tab：bps 与 B/s 体系互换、按文件大小与链路速率算传输耗时 |
| 带宽时延 | 按带宽与 RTT 算 BDP，给出吃满带宽所需的 TCP 窗口、在途报文数与窗口缩放 |
| IP 归属地 ☁ | 查 IP 的国家、省市、经纬度、运营商与 ASN（ipwho.is），留空则查本机出口 IP |
| DNS 查询 ☁ | 经 DNS over HTTPS 查 A / AAAA / CNAME / MX / TXT / NS / SOA / SRV / CAA / PTR，可切 Google / Cloudflare |
| DNS 服务器 | 公共 DNS 与电信 / 联通 / 移动各省 DNS 地址速查（内置表，离线） |
| WHOIS 查询 ☁ | 经 RDAP 查域名 / IP 段的注册商、状态标记、域名服务器与注册 / 到期时间 |
| 网络诊断 ☁ | 三个 tab：TCP 探测（近似 ping）、端口扫描、HTTP 下载测速 |
| 掩码二进制可视化 | 把 CIDR 展开成 32 位色块，点任意位改前缀 |
| 掩码数轴可视化 | 数轴上演示掩码连续 1 位如何切分子网 |
| 子网比特可视化 | 逐比特展示 IPv4/IPv6 地址，网络位分色 |
| 通配符掩码计算器 | 掩码、通配符、CIDR 互转与连续性校验 |
| CIDR 地址空间可视化 | 把网段画成色块，一眼看出重叠与浪费 |
| 路由路径绘图器 | 按路由表画出转发路径，演示最长前缀匹配 |
| VLAN 隔离可视化 | 编排端口与 Trunk，划分广播域 |
| 端口速率双工看板 | 标出半双工与速率不匹配端口 |
| AS 号校验 | 校验 AS 号范围，区分公有/私有，附 BGP 配置 |
| ACL 规则助手 | 转换 ACL 规则、检查冲突，生成设备配置参考 |
| DNS 记录校验器 | 校验 zone 记录格式，发现 CNAME 冲突与重复 |
| IPAM 地址规划器 | 管理基础网段内的子网分配，检测重叠并寻找下一个可用子网 |
| MTU 分片可视化 | 设定 MTU 与报文大小，演示 IPv4 分片与 DF 置位 |
| 报文头部可视化 | 逐字段拆解 IPv4/TCP/UDP 头部并实时计算校验和 |
| Chmod 权限 | 勾选权限位实时生成 chmod 命令，支持数字与符号写法互转 |
| Umask 与文件权限计算器 | umask 与默认权限换算、八进制与 rwx 符号互转并生成 chmod 命令 |
| 磁盘水位预估 | 按当前使用量与日均增长推算达到水位线和写满的时间，反推扩容容量 |
| Fstab 生成与校验 | 编辑 /etc/fstab 条目并实时校验，生成可粘贴的配置与验证命令 |
| Sysctl 参数生成器 | 按场景挑选内核参数，生成 sysctl.d 配置与 sysctl -w 命令 |
| Systemd Unit 生成器 | 按表单生成 .service 文件与安装命令，含依赖、重启策略与资源限制 |
| 路由配置生成 | 按厂商与类型生成 Cisco / 华为 / H3C 的路由器、交换机配置模板 |
| dmesg 关键字过滤 | 粘贴内核日志按 OOM、IO 错误、链路抖动筛选并生成过滤命令 |
| LVM 规划计算器 | 按磁盘与 PE 规划 VG 容量、拆分 LV 并生成创建命令 |
| NVR 存储计算器 | 按码率估算监控录像容量与所需硬盘数量 |
| 文件系统配额估算 | 按用户数与文件大小估算容量与 inode 缺口并生成配额命令 |
| RAID 容量计算器 | 计算各 RAID 级别可用容量、冗余开销与容错能力 |
| lsblk 解析器 | 还原磁盘分区结构，标出未挂载/未格式化设备并给出命令 |
| sshd_config 生成器 | 按安全基线生成 sshd 配置片段与校验重载命令 |
| nginx 配置生成器 | 按场景生成站点 vhost 配置与部署命令 |
| htpasswd 生成 | 离线生成 bcrypt / apr1 / SHA1 基础认证密码行 |
| tc 流量控制规则 | 生成 HTB / TBF / netem 限速与弱网模拟指令 |
| iptables 规则 | 解析防火墙规则并生成命令、脚本与常用场景配置 |
| SSH 密钥生成器 | 本地生成 Ed25519 / RSA / ECDSA 密钥对与 SHA256 指纹 |

- 每个工具都记得上次填的内容（键 `tool.<工具 id>`，值是一小段 JSON），离开页面时与停止输入 400 ms 后各写一次盘
- 有 tab 的工具可以在设置页选「默认标签页」（掩码互转、带宽换算、DHCP 地址池、网络诊断、iptables 规则）
- 联网工具只发 HTTPS 请求（`dart:io` 的 `HttpClient`）与 TCP Socket 探测
- MAC 地址厂商数据来自 IEEE OUI 标准库（`https://standards-oui.ieee.org/`），由 `tool/export_oui.py` 生成并离线内置
- 结果行右侧自带复制按钮，批量类结果支持一次复制全部 / 复制报告
- 工具卡片右上角的图钉可以置顶，置顶数量可在设置页调整（2 ~ 5，默认 3）
- 工具页按分类分区展示（地址与子网 / 路由与交换 / 诊断与查询 / 协议与可视化 / 系统运维 / 安全与配置），分类下拉可只看某一类；
  搜索框按名称、卖点与分类名过滤，搜不到时给空态提示与「清空搜索」
- 工具在「工具」tab 内部打开（内嵌 `Navigator`），底部导航始终保留，返回键回到应用列表

### 设置

- 外观：跟随系统 / 浅色 / 深色
- 语言：简体中文、繁體中文、English、日本語、Español（界面与工具、命令页文案立即切换）
- 工具默认值：逐条设置带 tab 工具的默认标签页
- 系统托盘（仅 Windows 桌面版）：开「关闭窗口时最小化到托盘」后，点关闭按钮只是收进托盘，
  程序继续在后台跑；托盘图标颜色跟随浅色 / 深色展示模式，单击恢复窗口，右键菜单带图标，
  可显示 / 隐藏、切换语言与展示模式、切换这个开关或退出
- 命令数据：展示内置速查库的手册 / 命令数量、生成日期与数据来源
- 关于：版本、开源地址（一键复制）；桌面版窗口标题后附版本号（如「网工助手 1.0.0」）
- 设置只存在本机：Windows 在 `%APPDATA%\network-assistant\settings.json`，其他平台在 `~/.config/network-assistant/settings.json`

## 开发

项目用 justfile 管理，常规操作都走 `just`（在 WSL 里也会自动经 `cmd.exe` 换成 Windows 路径）：

```bash
just            # 列出全部命令
just check      # 格式检查 + 静态分析 + 全部测试（提交前必跑）
just run        # 本地运行；just windows / linux / macos / ios / android 指定平台
just icons      # 由 logo.jpg 重新生成五平台图标（Windows / Linux / macOS / iOS / Android）
just build-windows / build-linux / build-macos / build-ios / build-apk
just site       # 本地预览官网（docs/index.html，默认 8766 端口）
```

- Flutter 3.47 / Dart 3.13
- 网络计算全部写在 `lib/core/`（纯 Dart，不依赖 Flutter，可单独单测）：`ipv4.dart`、`ipv6.dart`、`number_format.dart`、`template.dart`
- 命令速查：模型 `lib/models/command_models.dart`，数据源 `lib/services/command_store.dart`（读取 `assets/db/commands.json`），页面在 `lib/ui/commands/`
- 每个工具一个目录，固定四件套：
  - `defined.dart`：`ToolInfo`（id、图标、颜色、页面构建器）
  - `<tool>_lang.dart`：五种语言的名称与卖点
  - `<tool>_strings.dart`：页面文案表 `ToolStrings`
  - `<tool>_page.dart`：页面，尽量只用共享组件拼装
  - 计算逻辑与数据放在同目录的 `<tool>.dart` 里，页面只负责取输入 + 拼结果
- 新增工具后在 `lib/ui/tools/tool_catalog.dart` 里登记；带 tab 的工具还要在 `lib/ui/tools/tool_tabs.dart` 里加一行

```
lib/
  core/        ipv4、ipv6、数字格式化、模板占位符
  l10n/        AppStrings、CommandStrings 与语言切换入口
  models/      命令速查数据模型
  services/    命令数据源、设置存储、联网客户端 / TCP 探测、托盘
  state/       SettingsController、外观通知
  theme/       AppColors 与主题
  ui/
    commands/  命令页、速查手册详情页与复制动作
    widgets/   搜索筛选栏、设置卡片等通用组件
    tools/     工具页外壳与各工具目录
assets/db/
  commands.json       网络命令速查数据（导出后离线内置）
  ieee_oui.tsv.gz     IEEE OUI 厂商数据（gzip 压缩，按前缀查询）
docs/
  index.html          静态官网（截图在 docs/screenshots 与 docs/shots）
tool/                 图标生成、命令数据导出、Android 环境辅助脚本
test/
  commands_test.dart 命令数据、文案与页面
  core_test.dart     数字格式化与模板占位符
  ip_test.dart       IPv4 / IPv6 纯计算
  tools_test.dart    工具目录、文案完整性与各工具计算
  smoke_test.dart    每个工具页在五种语言下都能渲染
```

协作约定（含「每次开发完成必须 commit 并 push」的硬性要求）见 [AGENTS.md](AGENTS.md)。

## 许可

见 [LICENSE](LICENSE)。
