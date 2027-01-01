<p align="center">
  <a href="README.md">English</a> ·
  <strong>简体中文</strong> ·
  <a href="README.zh-Hant.md">繁體中文</a> ·
  <a href="README.ja.md">日本語</a> ·
  <a href="README.es.md">Español</a>
</p>

# network-assistant

<img src="logo.jpg" alt="网工助手图标" width="96" align="right" />

**网工助手** 是一款用 Flutter 编写的离线优先网络工程师工具箱：**74 个网络与运维工具**、**34 部离线命令速查手册（4589 条命令）** 覆盖 7 个领域，还内置离线 **IEEE OUI 厂商数据库**。原生支持 Windows、Linux、macOS、iOS、Android 五个平台，提供深色 / 浅色主题与五种界面语言。

划分子网、规划 VLAN、检查地址重叠、生成 DHCP 地址池与设备配置、汇总路由，打开就能算；断网也能搜索和复制命令。

## 界面截图

| **命令 · 34 部离线手册** | **工具 · 74 个工具** | **设置** |
| --- | --- | --- |
| <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/commands-light.png" /><img src="docs/shots/commands.png" width="230" alt="命令页：34 部离线手册与搜索" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/tools-light.png" /><img src="docs/shots/tools.png" width="230" alt="工具页：按分类展示 74 个工具" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/settings-light.png" /><img src="docs/shots/settings.png" width="230" alt="设置页：外观、语言与工具默认值" /></picture> |
| **子网计算器** | **网段重叠检测** | **DHCP 地址池** |
| <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/ip_calc-light.png" /><img src="docs/shots/ip_calc.png" width="230" alt="子网计算器结果" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/cidr_overlap-light.png" /><img src="docs/shots/cidr_overlap.png" width="230" alt="网段重叠检测报告" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/dhcp_pool-light.png" /><img src="docs/shots/dhcp_pool.png" width="230" alt="DHCP 地址池与配置生成" /></picture> |
| **VLAN 地址规划** | **路由汇总** | **IPv6 子网工具** |
| <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/vlan_planner-light.png" /><img src="docs/shots/vlan_planner.png" width="230" alt="VLAN 地址规划与 CSV 导出" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/route_sum-light.png" /><img src="docs/shots/route_sum.png" width="230" alt="路由汇总结果" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/ipv6_tool-light.png" /><img src="docs/shots/ipv6_tool.png" width="230" alt="IPv6 子网工具" /></picture> |

<sub>移动端截图（390×844）。在 GitHub 上每张图都会跟随系统主题在深色与浅色之间切换。</sub>

## 主要特点

- **74 个网络与运维工具**，按 6 个分类整理 —— 70 个纯本地计算或内置表，4 个联网工具带 ☁ 标记。
- **34 部离线命令速查手册**（7 个领域、4589 条命令），支持全局搜索、手册内搜索与一键复制。
- **离线 IEEE OUI 厂商查询** —— 内置 59000+ 条 MAC 分配记录，无需联网。
- **五平台原生构建**：Windows、Linux、macOS、iOS、Android；深色 / 浅色外观与五种界面语言。
- 每个工具都会记住上次输入；可置顶常用工具；单条结果与整份报告都能一键复制。

## 下载

**v1.4.0** 的五平台安装包已发布在 [GitHub Releases](https://github.com/freewu/network-assistant/releases/tag/v1.4.0)：

- [Windows x64（zip）](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-windows-x64.zip)
- [Linux x64（tar.gz）](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-linux-x64.tar.gz)
- [macOS（zip）](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-macos.zip)
- [iOS（未签名，zip）](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-ios-unsigned.zip)
- [Android（APK）](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-android.apk)

## 命令（离线速查）

导航栏第一个 **「命令」** 页按 7 个网络领域列出全部 34 部内置速查手册：顶部分类下拉可只看某一领域，搜索框在全部手册的命令与说明里检索；点卡片进入详情页可按分组折叠浏览、页内搜索并一键复制命令。

| 领域 | 内置手册 |
| --- | --- |
| 系统与 Shell | Linux 常用命令（系统 / 网络排查 / 防火墙）、Windows CMD（网络诊断）、`tc` 流量控制、Linux 性能（CPU / 内存 / 磁盘 IO / 网络排查与 `perf` 剖析） |
| 网络诊断与抓包 | `curl`、`nmap`、`tcpdump`、Wireshark 显示过滤器、`nc` 端口监听与转发 |
| 压测与性能 | `ab`、`wrk`、`wrk2`、`k6`、`vegeta`、`hey` |
| 容器与 Kubernetes | Docker、`K8S`（Service / Ingress 与排障）、`nerdctl`、`istioctl`、`cilium` |
| Web 服务与负载均衡 | Nginx、OpenResty、APISIX、Traefik、HAProxy、Keepalived |
| 安全与证书 | `openssl`、`certbot`、`ssh-keygen` |
| 虚拟化与带外管理 | `virsh`（KVM）、ESXi `esxcli`、XenServer `xe`、`ipmitool`、`racadm` |

- 数据在构建期由 `tool/export_commands.py` 导出为 `assets/db/commands.json`，运行时纯离线加载，无数据库依赖。
- 共 34 部手册 / 7 个领域 / 4589 条命令；整部保留的网络手册带「常用组合」与「常见问题」。
- 点击命令或右侧复制按钮都会复制并提示；分类下拉与搜索可叠加使用。

## 工具（74 个）

**「工具」** 页以应用商店的形式列出全部 74 个工具，点开即用。其中 70 个纯本地计算或使用内置表；四个需要联网，卡片上带 ☁ 标记：**IP 归属地、DNS 查询、WHOIS 查询、网络诊断**。页面按 6 个分类分区展示，并提供分类下拉筛选与搜索。

### 地址与子网 (15)

| 工具 | 作用 |
| --- | --- |
| **子网计算器** | 网络地址、广播与可用主机一次算清 |
| **子网划分** | 一个大网段拆成等长子网 |
| **VLSM 规划** | 按需求大小从大到小分地址段 |
| **子网速查表** | 一个地址，看清所有前缀的网段 |
| **掩码互转** | 掩码、反掩码、CIDR 三向转换 |
| **网段重叠检测** | 批量检查地址规划有没有撞车 |
| **DHCP 地址池** | 扣掉静态地址，顺手生成配置 |
| **IPv6 子网工具** | 压缩、展开、网段与接口标识 |
| **IP 属性判断** | 私网、回环、组播一次看清 |
| **IP 排序去重** | 粘贴一列地址，按数值排好 |
| **IP 协议号** | TCP 6、UDP 17、ICMP 1… |
| **MAC 地址转换** | 多种写法互换，顺带算 EUI-64 |
| **MAC 地址厂商** | 输入 MAC 查 IEEE 注册厂商与地址 |
| **通配符掩码计算器** | 掩码、通配符、CIDR 互转与连续性校验 |
| **IPAM 地址规划器** | 管理基础网段内的子网分配，检测重叠并寻找下一个可用子网 |

### 路由与交换 (8)

| 工具 | 作用 |
| --- | --- |
| **路由汇总** | 多条明细合成一条汇总路由 |
| **路由优先级** | 华为优先级 / 思科 AD 对照表 |
| **VLAN 地址规划** | 按主机数切分子网，配好网关 |
| **VLAN ID 校验** | 1 ~ 4094 哪些能用一查就懂 |
| **端口速率双工看板** | 标出半双工与速率不匹配端口 |
| **AS 号校验** | 校验 AS 号范围，区分公有/私有，附 BGP 配置 |
| **ACL 规则助手** | 转换 ACL 规则、检查冲突，生成设备配置参考 |
| **路由配置生成** | 按厂商与类型生成 Cisco / 华为 / H3C 的路由器、交换机配置模板 |

### 诊断与查询 (8)

| 工具 | 作用 |
| --- | --- |
| **带宽换算** | bps 与 B/s 互换，算清传输耗时 |
| **带宽时延** | BDP = 带宽 × RTT，窗口该开多大 |
| **IP 归属地 ☁** | 国家、省市、运营商与 ASN 一查就知道 |
| **DNS 查询 ☁** | 走 DoH 查 A / AAAA / MX / TXT 记录 |
| **DNS 服务器** | 公共与三大运营商 DNS 地址速查 |
| **WHOIS 查询 ☁** | 域名注册商、状态与到期时间 |
| **网络诊断 ☁** | TCP 探测、端口扫描与下载测速 |
| **DNS 记录校验器** | 校验 zone 记录格式，发现 CNAME 冲突与重复 |

### 协议与可视化 (8)

| 工具 | 作用 |
| --- | --- |
| **掩码二进制可视化** | 把 CIDR 展开成 32 位色块，点任意位改前缀 |
| **掩码数轴可视化** | 数轴上演示掩码连续 1 位如何切分子网 |
| **子网比特可视化** | 逐比特展示 IPv4/IPv6 地址，网络位分色 |
| **CIDR 地址空间可视化** | 把网段画成色块，一眼看出重叠与浪费 |
| **路由路径绘图器** | 按路由表画出转发路径，演示最长前缀匹配 |
| **VLAN 隔离可视化** | 编排端口与 Trunk，划分广播域 |
| **MTU 分片可视化** | 设定 MTU 与报文大小，演示 IPv4 分片与 DF 置位 |
| **报文头部可视化** | 逐字段拆解 IPv4/TCP/UDP 头部并实时计算校验和 |

### 系统运维 (27)

| 工具 | 作用 |
| --- | --- |
| **Chmod 权限** | 勾选权限位实时生成 chmod 命令，支持数字与符号写法互转 |
| **Umask 与文件权限计算器** | umask 与默认权限换算、八进制与 rwx 符号互转并生成 chmod 命令 |
| **磁盘水位预估** | 按当前使用量与日均增长推算达到水位线和写满的时间，反推扩容容量 |
| **Fstab 生成与校验** | 编辑 /etc/fstab 条目并实时校验，生成可粘贴的配置与验证命令 |
| **Sysctl 参数生成器** | 按场景挑选内核参数，生成 sysctl.d 配置与 sysctl -w 命令 |
| **Systemd Unit 生成器** | 按表单生成 .service 文件与安装命令，含依赖、重启策略与资源限制 |
| **dmesg 关键字过滤** | 粘贴内核日志按 OOM、IO 错误、链路抖动筛选并生成过滤命令 |
| **LVM 规划计算器** | 按磁盘与 PE 规划 VG 容量、拆分 LV 并生成创建命令 |
| **NVR 存储计算器** | 按码率估算监控录像容量与所需硬盘数量 |
| **文件系统配额估算** | 按用户数与文件大小估算容量与 inode 缺口并生成配额命令 |
| **RAID 容量计算器** | 计算各 RAID 级别可用容量、冗余开销与容错能力 |
| **lsblk 解析器** | 还原磁盘分区结构，标出未挂载/未格式化设备并给出命令 |
| **tc 流量控制规则** | 生成 HTB / TBF / netem 限速与弱网模拟指令 |
| **备份窗口与 RPO/RTO 计算器** | 按数据量、备份策略、带宽与压缩去重估算备份窗口、RPO/RTO、恢复链与保留容量 |
| **磁盘 IOPS / RAID 性能估算器** | 按磁盘类型、RAID 级别与读写比例估算随机 IOPS、顺序带宽、写惩罚与重建时间 |
| **日志容量与保留估算器** | 按日志量、压缩比、副本与保留天数估算存储需求，生成 ILM / logrotate / Loki 配置 |
| **K8s 节点与 Pod 资源规划计算器** | 估算单节点可调度 Pod、所需节点数与资源利用率，生成 Deployment YAML |
| **Prometheus 存储容量估算器** | 按活跃序列数、采集间隔与保留天数估算 TSDB 磁盘需求、写入速率，生成启动参数、告警规则与分析命令 |
| **服务器并发与带宽估算器** | 按日均 PV、峰值系数、响应时间与响应大小估算 QPS、并发连接与带宽，给出服务器台数及 Nginx/Tomcat 配置建议 |
| **ss / netstat 输出解析** | 粘贴 ss 或 netstat 输出，解析监听端口、连接状态与进程归属，标出暴露风险与异常连接 |
| **端口规划表生成** | 按服务、协议、端口范围、节点与暴露范围整理端口规划，自动检测端口冲突与公网高危暴露，导出 Markdown / CSV |
| **Swap / ulimit 规划器** | 按内存与业务场景规划 Swap 大小、swappiness，按并发连接推算 nofile / nproc 并生成 sysctl、limits.conf 与 systemd 配置 |
| **Docker daemon.json 生成器** | 可视化生成 /etc/docker/daemon.json，覆盖数据目录、日志轮转、网络地址池、镜像源与安全选项，附校验与排障命令 |
| **auditd 审计规则生成器** | 可视化生成 /etc/audit/rules.d/audit.rules，覆盖全局控制、watch、系统调用与特权命令 |
| **TLS 安全配置生成器** | 为 Nginx / Apache 生成现代 TLS 配置，覆盖协议、套件、HSTS、OCSP、HTTP/2、mTLS 与验证命令 |
| **Netplan 静态 IP 配置生成** | 表单化生成 Ubuntu / Debian Netplan YAML，支持多网卡、双栈、静态路由，并附校验与部署命令 |
| **网卡 Bond / Bridge / VLAN 配置生成** | 组合生成 Bond、Bridge 与 VLAN 配置，支持 nmcli / netplan / ifcfg / systemd-networkd 四种后端与风险提示 |

### 安全与配置 (8)

| 工具 | 作用 |
| --- | --- |
| **sshd_config 生成器** | 按安全基线生成 sshd 配置片段与校验重载命令 |
| **nginx 配置生成器** | 按场景生成站点 vhost 配置与部署命令 |
| **htpasswd 生成** | 离线生成 bcrypt / apr1 / SHA1 基础认证密码行 |
| **iptables 规则** | 解析防火墙规则并生成命令、脚本与常用场景配置 |
| **SSH 密钥生成器** | 本地生成 Ed25519 / RSA / ECDSA 密钥对与 SHA256 指纹 |
| **fail2ban 配置生成器** | 按 sshd / Nginx 等 Jail 与封禁策略生成 jail.local，附风险检查与解封命令 |
| **防火墙规则生成器（iptables / nftables）** | 按默认策略、SSH 限速与放行规则生成可执行防火墙脚本，附风险检查与持久化命令 |
| **sudoers 配置生成器** | 按用户/组、主机与命令白名单生成 /etc/sudoers.d 片段，附风险检查与校验部署步骤 |

- 每个工具都会记住上次填的内容（键 `tool.<工具 id>`，值是一小段 JSON），离开页面时与停止输入 400 ms 后各写一次盘。
- 有 tab 的工具可以在设置页选「默认标签页」：掩码互转、带宽换算、DHCP 地址池、网络诊断、iptables 规则。
- 联网工具只发 HTTPS 请求（`dart:io` 的 `HttpClient`）与 TCP Socket 探测。
- MAC 地址厂商数据来自 IEEE OUI 标准库（`https://standards-oui.ieee.org/`），由 `tool/export_oui.py` 生成并离线内置。
- 结果行右侧自带复制按钮，批量类结果支持一次复制全部或复制报告。
- 工具或命令手册卡片右上角的图钉可以置顶，置顶数量可在设置页调整（2 ~ 5，默认 3）；工具与手册各自独立计数。
- 工具页按 6 个分类分区展示，支持分类下拉筛选，以及按名称、卖点和分类名搜索，搜不到时给空态提示与「清空搜索」。工具在「工具」tab 内部打开（内嵌 `Navigator`），底部导航始终保留，返回键回到应用列表。

## 设置

- 外观：跟随系统 / 浅色 / 深色。
- 语言：简体中文、繁體中文、English、日本語、Español（界面与工具、命令页文案立即切换）。
- 工具默认值：逐条设置 5 个带 tab 工具的默认标签页。
- 系统托盘（仅 Windows 桌面版）：开启「关闭窗口时最小化到托盘」后，点关闭按钮只是收进托盘，程序继续在后台运行；托盘图标与自绘右键菜单配色跟随浅色 / 深色展示模式，单击恢复窗口，右键菜单带图标，可显示 / 隐藏、切换语言与展示模式或退出。
- 命令数据：展示内置速查库的手册 / 命令数量、生成日期与数据来源。
- 关于：版本与开源地址（一键复制）；桌面版窗口标题后附版本号（如「网工助手 1.4.0」）。
- 设置只存在本机：Windows 在 `%APPDATA%\network-assistant\settings.json`，其他平台在 `~/.config/network-assistant/settings.json`。

## 开发

项目用 justfile 管理，常规操作都走 `just`（在 WSL 里会自动经 `cmd.exe` 换成 Windows 路径）：

```bash
just            # 列出全部命令
just check      # 格式检查 + 静态分析 + 全部测试（提交前必跑）
just test       # 全部测试；just test-tools / test-commands / test-core / test-widget
just dev        # 在当前桌面平台启动调试：Windows → windows，macOS → macos
just run        # 本地运行；just windows / linux / macos / ios / android 指定平台
just icons      # 由 logo.jpg 重新生成五平台图标
just build-windows / build-linux / build-macos / build-ios / build-apk
just site       # 本地预览官网（docs/index.html，默认 8766 端口）
```

- Flutter 3.47 / Dart 3.13。
- 网络计算全部写在 `lib/core/`（纯 Dart，不依赖 Flutter，可单独单测）：`ipv4.dart`、`ipv6.dart`、`number_format.dart`、`template.dart`。
- 命令速查：模型在 `lib/models/command_models.dart`，加载与检索在 `lib/services/command_store.dart`（读取 `assets/db/commands.json`），页面在 `lib/ui/commands/`。
- 每个工具一个目录 `lib/ui/tools/<id>/`：`defined.dart`（`ToolInfo`：id、图标、颜色、分类、页面构建器）、`<tool>_lang.dart`（五种语言的名称与卖点）、`<tool>_strings.dart`（页面文案表）、`<tool>_page.dart`（用共享组件拼装）；计算逻辑与数据放在 `<tool>.dart`。新增工具后在 `lib/ui/tools/tool_catalog.dart` 登记，带 tab 的还要在 `lib/ui/tools/tool_tabs.dart` 加一行。
- 共享组件：筛选栏 `FilterSearchField` / `FilterSelectBox` 在 `lib/ui/widgets/filter_bar.dart`；工具页 State 混入 `AppAppearanceAware` 以在切换主题 / 语言时重建，输入草稿用 `ToolDraft('<工具 id>')`。
- 官网在 `docs/`：静态 `index.html` + `assets/site.css`、`assets/site.js`、`assets/i18n.js`；界面语言为 zh-Hans / zh-Hant / en / ja / es，支持手动切换深 / 浅色；截图是 390×844 移动端截图，在 `docs/shots/` 中按 `<name>.png` 与 `<name>-light.png` 成对存放；用 `just site` 预览。
- 推送 `v*` tag 会触发 `.github/workflows/release.yml`，自动构建并发布五平台 GitHub Release。
- 协作约定（含「每次开发完成必须 commit 并 push」的硬性要求）见 [AGENTS.md](AGENTS.md)。

```text
lib/
  core/       纯 Dart IPv4 / IPv6 / 数字格式化 / 模板占位符
  l10n/       AppStrings、CommandStrings 与语言切换入口
  models/     命令速查数据模型
  services/   命令数据源、设置存储、联网客户端 / TCP 探测、托盘
  state/      SettingsController、外观通知
  theme/      AppColors 与主题
  ui/
    commands/ 命令页、速查手册详情页与复制动作
    widgets/  搜索筛选栏、设置卡片等通用组件
    tools/    工具页外壳与各工具目录
assets/db/
  commands.json        34 部手册、4589 条命令
  ieee_oui.tsv.gz      IEEE OUI 离线厂商数据
docs/
  index.html           静态官网（五种语言，手动深浅色切换）
  assets/              site.css、site.js、i18n.js
  shots/               390×844 移动端截图，深 / 浅色成对
tool/                  图标生成、命令数据与 OUI 导出脚本
test/
  commands_test.dart   命令数据、复制与页面
  core_test.dart       数字格式化与模板占位符
  ip_test.dart         IPv4 / IPv6 纯计算
  tools_test.dart      工具目录、文案完整性与各工具计算
  smoke_test.dart      每个工具页在五种语言下都能渲染
```

## 许可

MIT 许可，见 [LICENSE](LICENSE)。
