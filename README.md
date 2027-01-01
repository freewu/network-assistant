<p align="center">
  <strong>English</strong> ·
  <a href="README.zh-Hans.md">简体中文</a> ·
  <a href="README.zh-Hant.md">繁體中文</a> ·
  <a href="README.ja.md">日本語</a> ·
  <a href="README.es.md">Español</a>
</p>

# network-assistant

<img src="logo.jpg" alt="Network Assistant icon" width="96" align="right" />

**Network Assistant** is an offline-first Flutter toolbox for network engineers: **74 networking and operations tools**, **34 offline command cheat sheets (4,589 commands)** across 7 domains, and an offline **IEEE OUI vendor database**. It ships native builds for Windows, Linux, macOS, iOS and Android, with dark / light themes and five UI languages.

Do subnetting, VLAN planning, CIDR overlap checks, DHCP pools, device config generation and route summarization right after opening it — and search or copy commands even without a network connection.

## Screenshots

| **Commands · 34 cheat sheets** | **Tools · 74 tools** | **Settings** |
| --- | --- | --- |
| <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/commands-light.png" /><img src="docs/shots/commands.png" width="230" alt="Commands screen: 34 offline cheat sheets and search" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/tools-light.png" /><img src="docs/shots/tools.png" width="230" alt="Tools screen: 74 tools grouped by category" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/settings-light.png" /><img src="docs/shots/settings.png" width="230" alt="Settings screen: appearance, language and tool defaults" /></picture> |
| **Subnet calculator** | **CIDR overlap** | **DHCP pool** |
| <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/ip_calc-light.png" /><img src="docs/shots/ip_calc.png" width="230" alt="Subnet calculator result" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/cidr_overlap-light.png" /><img src="docs/shots/cidr_overlap.png" width="230" alt="CIDR overlap detection report" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/dhcp_pool-light.png" /><img src="docs/shots/dhcp_pool.png" width="230" alt="DHCP pool and config generator" /></picture> |
| **VLAN address planner** | **Route summarizer** | **IPv6 subnet tool** |
| <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/vlan_planner-light.png" /><img src="docs/shots/vlan_planner.png" width="230" alt="VLAN address planner with CSV export" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/route_sum-light.png" /><img src="docs/shots/route_sum.png" width="230" alt="Route summarizer result" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/ipv6_tool-light.png" /><img src="docs/shots/ipv6_tool.png" width="230" alt="IPv6 subnet tool" /></picture> |

<sub>Mobile captures (390×844). GitHub switches each image between dark and light with your system theme.</sub>

## Highlights

- **74 network & ops tools** in 6 categories — 70 calculate entirely on-device or use bundled tables; the 4 network tools are marked ☁.
- **34 offline command cheat sheets** (7 domains, 4,589 commands) with global and in-sheet search plus one-tap copy.
- **Offline IEEE OUI vendor lookup** — 59,000+ MAC assignments built in, no network needed.
- **Native builds** for Windows, Linux, macOS, iOS and Android; dark / light appearance and five UI languages.
- Every tool remembers its last input; pin favorites; copy individual result rows or whole reports.

## Download

Version **v1.4.0** packages for all five platforms are published on [GitHub Releases](https://github.com/freewu/network-assistant/releases/tag/v1.4.0):

- [Windows x64 (zip)](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-windows-x64.zip)
- [Linux x64 (tar.gz)](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-linux-x64.tar.gz)
- [macOS (zip)](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-macos.zip)
- [iOS (unsigned, zip)](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-ios-unsigned.zip)
- [Android (APK)](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-android.apk)

## Commands (offline reference)

The first navigation tab, **Commands**, lists all 34 built-in cheat sheets across 7 networking domains. Filter by domain, search commands and descriptions across every sheet, open a sheet to browse collapsible groups, search within it, and tap a command to copy it.

| Domain | Bundled cheat sheets |
| --- | --- |
| System & Shell | Linux (system / network troubleshooting / firewall), Windows CMD (network diagnostics), `tc` traffic control, Linux performance (CPU / memory / disk IO / network troubleshooting and `perf` profiling) |
| Network Diagnostics & Packet Capture | `curl`, `nmap`, `tcpdump`, Wireshark display filters, `nc` port listening and forwarding |
| Load Testing & Performance | `ab`, `wrk`, `wrk2`, `k6`, `vegeta`, `hey` |
| Containers & Kubernetes | Docker, `K8S` (Service / Ingress and troubleshooting), `nerdctl`, `istioctl`, `cilium` |
| Web Services & Load Balancing | Nginx, OpenResty, APISIX, Traefik, HAProxy, Keepalived |
| Security & Certificates | `openssl`, `certbot`, `ssh-keygen` |
| Virtualization & Out-of-Band Management | `virsh` (KVM), ESXi `esxcli`, XenServer `xe`, `ipmitool`, `racadm` |

- Data is exported at build time to `assets/db/commands.json` by `tool/export_commands.py` and loaded fully offline at runtime — no database dependency.
- 34 cheat sheets / 7 domains / 4,589 commands; full network cheat sheets include “Common combos” and “FAQ”.
- Tap a command row or its copy icon to copy with a toast; the domain dropdown and search can be combined.

## Tools (74)

The **Tools** tab presents all 74 tools as an app list — open one and use it right away. 70 tools calculate purely on-device or use bundled tables; four need a network connection and are marked ☁: **IP geolocation, DNS lookup, WHOIS lookup and Network diagnostics**. The page groups tools into six categories with a category dropdown and search.

### Addressing & Subnets (15)

| Tool | What it does |
| --- | --- |
| **IP Subnet Calculator** | Network, broadcast and usable hosts |
| **Subnet Splitter** | Split a network into equal subnets |
| **VLSM Planner** | Allocate subnets largest-first |
| **Subnet Cheat Sheet** | Every prefix for one address |
| **Mask Converter** | Mask, wildcard and CIDR in one place |
| **CIDR Overlap Checker** | Batch-detect colliding subnets |
| **DHCP Pool Planner** | Excludes static hosts, emits config |
| **IPv6 Tool** | Compress, expand, subnet and interface ID |
| **IP Address Inspector** | Private, loopback, multicast at a glance |
| **IP Sorter** | Sort and de-duplicate address lists |
| **IP Protocol Numbers** | TCP 6, UDP 17, ICMP 1… |
| **MAC Address Tool** | Format conversion and EUI-64 |
| **MAC Vendor Lookup** | Identify IEEE vendor and address |
| **Wildcard Mask Calculator** | Convert mask, wildcard and CIDR with contiguity checks |
| **IPAM Address Planner** | Manage subnet allocations, detect overlaps and find next free subnet |

### Routing & Switching (8)

| Tool | What it does |
| --- | --- |
| **Route Summarization** | Combine routes into one summary |
| **Administrative Distance** | Huawei preference vs Cisco AD |
| **VLAN Address Planner** | Subnets and gateways per VLAN |
| **VLAN ID Checker** | What 1 - 4094 really means |
| **Port Speed & Duplex Board** | Flag half-duplex and speed-mismatched ports |
| **AS Number Check** | Validate AS ranges, public/private, with BGP config |
| **ACL Rule Assistant** | Convert ACL rules, detect conflicts, generate config |
| **Route Config Generator** | Generate Cisco / Huawei / H3C router and switch config templates |

### Diagnostics & Lookup (8)

| Tool | What it does |
| --- | --- |
| **Bandwidth Converter** | bps and B/s, plus transfer time |
| **Bandwidth-Delay** | BDP = bandwidth × RTT, window sizing |
| **IP Geolocation ☁** | Country, city, ISP and ASN lookup |
| **DNS Lookup ☁** | A / AAAA / MX / TXT records over DoH |
| **DNS Servers** | Public and carrier DNS addresses |
| **WHOIS Lookup ☁** | Registrar, status and expiry dates |
| **Network Diagnostics ☁** | TCP probe, port scan and speed test |
| **DNS Record Checker** | Validate zone records, spot CNAME conflicts and duplicates |

### Protocols & Visuals (8)

| Tool | What it does |
| --- | --- |
| **Mask Binary Visualizer** | Expand a CIDR into 32 bits; tap to change the prefix |
| **Mask Number Line** | See how consecutive mask bits split a network |
| **Subnet Bits Visualizer** | Every bit of an IPv4/IPv6 address, network bits highlighted |
| **CIDR Address Space Visualizer** | Draw subnets as blocks and spot overlaps |
| **Route Path Drawer** | Draw forwarding paths and longest-prefix match |
| **VLAN Isolation Visualizer** | Map ports and trunks into broadcast domains |
| **MTU Fragmentation Visualizer** | Simulate IPv4 fragmentation and the DF flag |
| **Packet Header Visualizer** | Break down IPv4/TCP/UDP headers with live checksums |

### System Ops (27)

| Tool | What it does |
| --- | --- |
| **chmod Permissions** | Toggle permission bits to build chmod commands and convert modes |
| **Umask & Permission Calculator** | Convert umask to default permissions, swap octal/rwx and build chmod commands |
| **Disk Watermark Forecast** | Forecast when a volume reaches its watermark or fills up and size expansion |
| **Fstab Generator & Validator** | Edit /etc/fstab entries with live validation and generated commands |
| **Sysctl Generator** | Pick kernel parameters by scenario and generate sysctl.d config and commands |
| **Systemd Unit Generator** | Generate a .service unit file and install commands with dependencies and limits |
| **dmesg Keyword Filter** | Filter and highlight kernel logs by OOM, IO errors and link flaps |
| **LVM Planner** | Plan VG capacity by disks and PE, split LVs and generate commands |
| **NVR Storage Calculator** | Estimate surveillance recording capacity and disks from bitrate |
| **Filesystem Quota Planner** | Estimate capacity and inode gaps and generate quota commands |
| **RAID Capacity Calculator** | Calculate usable capacity, overhead and tolerance per RAID level |
| **lsblk Parser** | Visualize disk layout, flag unmounted or unformatted devices, and suggest commands |
| **tc Traffic Control Rules** | Generate HTB / TBF / netem shaping and impairment commands |
| **Backup Window & RPO/RTO Calculator** | Estimate backup window, actual RPO/RTO, restore chain and retention capacity from data size, policy, bandwidth and compression/dedup |
| **Disk IOPS / RAID Performance Estimator** | Estimate random IOPS, sequential bandwidth, write penalty and rebuild time from disk type, RAID level and read/write ratio |
| **Log Capacity & Retention Estimator** | Estimate storage, nodes and ES shards from log volume, compression, replicas and retention; generate ILM / logrotate / Loki configs |
| **K8s Node & Pod Resource Planner** | Estimate schedulable Pods per node, required nodes and utilization; generate Deployment YAML |
| **Prometheus storage capacity calculator** | Estimate TSDB disk needs and write rate from active series, scrape interval and retention days, and generate startup flags, alert rules and analysis commands |
| **Server concurrency & bandwidth calculator** | Estimate QPS, concurrent connections and bandwidth from daily PV, peak factor, response time and size, with server count and Nginx/Tomcat suggestions |
| **ss / netstat output parser** | Paste ss or netstat output to parse listening ports, connection states and process ownership, highlighting exposure risks and abnormal connections |
| **Port planning table generator** | Organize port plans by service, protocol, port range, node and exposure scope; detect conflicts and public exposure risks; export Markdown / CSV |
| **Swap / ulimit planner** | Plan Swap size and swappiness by RAM and workload, derive nofile/nproc from concurrency and generate sysctl, limits.conf and systemd configs |
| **Docker daemon.json generator** | Visually build /etc/docker/daemon.json covering data-root, log rotation, address pools, registry mirrors and security options, with validation and troubleshooting commands |
| **auditd rules generator** | Build /etc/audit/rules.d/audit.rules covering global controls, watches, syscalls and privileged commands |
| **TLS security config generator** | Generate modern Nginx / Apache TLS configs covering protocols, ciphers, HSTS, OCSP, HTTP/2, mTLS and verification commands |
| **Netplan static IP generator** | Form-driven Ubuntu / Debian Netplan YAML with multi-NIC, dual-stack, static routes, validation and deploy commands |
| **Bond / Bridge / VLAN config generator** | Compose Bond, Bridge and VLAN configs with nmcli, netplan, ifcfg and systemd-networkd output plus risk hints |

### Security & Config (8)

| Tool | What it does |
| --- | --- |
| **sshd_config Generator** | Generate hardened sshd_config snippets with validation and reload commands |
| **nginx Config Generator** | Generate vhost configs and deploy commands for common scenarios |
| **htpasswd Generator** | Generate bcrypt / apr1 / SHA1 HTTP basic auth lines offline |
| **iptables Rules** | Parse firewall rules and generate commands, scripts and common scenarios |
| **SSH Key Generator** | Generate Ed25519 / RSA / ECDSA key pairs and SHA256 fingerprints locally |
| **fail2ban Config Generator** | Generate jail.local from sshd / Nginx jails and ban policy, with risk checks and unban commands |
| **Firewall Rule Generator (iptables / nftables)** | Generate ready-to-run firewall scripts from default policy, SSH rate limiting and allow rules, with risk checks and persistence commands |
| **sudoers Config Generator** | Generate /etc/sudoers.d snippets from user/group, hosts and command allowlists, with risk checks and validation/deploy steps |

- Every tool remembers its last input (key `tool.<tool id>`, a small JSON blob), saved when leaving the page and 400 ms after typing stops.
- Tabbed tools have a configurable default tab in Settings: Mask converter, Bandwidth converter, DHCP pool, Network diagnostics and iptables rules.
- Network tools only send HTTPS requests (`dart:io` `HttpClient`) and TCP socket probes.
- MAC vendor data comes from the IEEE OUI registry (`https://standards-oui.ieee.org/`), generated by `tool/export_oui.py` and bundled offline.
- Result rows have a copy button on the right; batch results can copy all rows or copy a report.
- Pin a tool or command handbook with the pin icon in the top-right corner; the pinned count is adjustable in Settings (2–5, default 3) and counted separately for tools and handbooks.
- The Tools page groups tools into six categories, offers a category dropdown and search by name, tagline and category name, with an empty state and “Clear search”. Tools open inside the Tools tab’s nested `Navigator`, so the bottom navigation stays visible and Back returns to the list.

## Settings

- Appearance: follow system / light / dark.
- Language: 简体中文、繁體中文、English、日本語、Español (UI, tools and command pages switch immediately).
- Tool defaults: per-tool default tab for the five tabbed tools.
- System tray (Windows desktop only): enable “Minimize to tray on close” so the close button hides the window to the tray while the app keeps running; the tray icon and owner-drawn context menu follow the light / dark display mode, a single click restores the window, and the menu offers show / hide, language and display-mode switching, and quit.
- Command data: sheet / command counts, generation date and data source.
- About: version and repository link (one-click copy); desktop window titles append the version (e.g. “Network Assistant 1.4.0”).
- Settings are stored on this device only: `%APPDATA%\network-assistant\settings.json` on Windows, `~/.config/network-assistant/settings.json` elsewhere.

## Development

The project is managed with justfile — routine operations go through `just` (on WSL it automatically switches to Windows paths via `cmd.exe`):

```bash
just            # list all recipes
just check      # format check + static analysis + all tests (required before commit)
just test       # all tests; just test-tools / test-commands / test-core / test-widget
just dev        # debug on the current desktop platform: Windows → windows, macOS → macos
just run        # run locally; windows / linux / macos / ios / android select a platform
just icons      # regenerate five-platform icons from logo.jpg
just build-windows / build-linux / build-macos / build-ios / build-apk
just site       # preview the website (docs/index.html, port 8766)
```

- Flutter 3.47 / Dart 3.13.
- All network calculations live in `lib/core/` (pure Dart, independent of Flutter and unit-tested): `ipv4.dart`, `ipv6.dart`, `number_format.dart`, `template.dart`.
- Command reference: models in `lib/models/command_models.dart`, loading and search in `lib/services/command_store.dart` (`assets/db/commands.json`), pages in `lib/ui/commands/`.
- One directory per tool in `lib/ui/tools/<id>/`: `defined.dart` (`ToolInfo`: id, icon, color, category, page builder), `<tool>_lang.dart` (name and tagline in five languages), `<tool>_strings.dart` (page copy map), `<tool>_page.dart` (assembles shared components); calculations and data live in `<tool>.dart`. Register new tools in `lib/ui/tools/tool_catalog.dart` and, if tabbed, in `lib/ui/tools/tool_tabs.dart`.
- Shared UI: `FilterSearchField` / `FilterSelectBox` in `lib/ui/widgets/filter_bar.dart`; tool pages mix in `AppAppearanceAware` to rebuild on theme / language changes and use `ToolDraft('<tool id>')` for drafts.
- Website in `docs/`: static `index.html` with `assets/site.css`, `assets/site.js` and `assets/i18n.js`; UI languages are zh-Hans / zh-Hant / en / ja / es with manual dark / light switching; screenshots are 390×844 mobile captures stored as `<name>.png` plus `<name>-light.png` pairs in `docs/shots/`; preview with `just site`.
- Pushing a `v*` tag triggers `.github/workflows/release.yml`, which builds and publishes the five-platform GitHub Release.
- Collaboration conventions (including the requirement to commit and push after every task) are in [AGENTS.md](AGENTS.md).

```text
lib/
  core/       pure Dart IPv4 / IPv6 / formatting / template helpers
  l10n/       app strings, command strings, language switch
  models/     command data models
  services/   command store, settings store, network client, tray
  state/      SettingsController, appearance notifier
  theme/      AppColors and themes
  ui/
    commands/ command list, sheet detail and copy actions
    widgets/  filter bar, setting cards and shared widgets
    tools/    tools shell and one directory per tool
assets/db/
  commands.json        34 cheat sheets, 4,589 commands
  ieee_oui.tsv.gz      offline IEEE OUI vendor database
docs/
  index.html           static website (5 languages, manual dark / light)
  assets/              site.css, site.js, i18n.js
  shots/               mobile screenshots (390×844), dark + light pairs
tool/                  icon generation, command / OUI export scripts
test/
  commands_test.dart   command data, copy and page
  core_test.dart       number formatting and templates
  ip_test.dart         IPv4 / IPv6 pure calculations
  tools_test.dart      catalog, localization completeness and tool logic
  smoke_test.dart      every tool page renders in all five languages
```

## License

MIT License — see [LICENSE](LICENSE).
