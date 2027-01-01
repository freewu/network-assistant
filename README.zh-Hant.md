<p align="center">
  <a href="README.md">English</a> ·
  <a href="README.zh-Hans.md">简体中文</a> ·
  <strong>繁體中文</strong> ·
  <a href="README.ja.md">日本語</a> ·
  <a href="README.es.md">Español</a>
</p>

# network-assistant

<img src="logo.jpg" alt="網工助手圖示" width="96" align="right" />

**網工助手** 是一款用 Flutter 撰寫的離線優先網路工程師工具箱：**74 個網路與維運工具**、**34 部離線命令速查手冊（4589 條命令）** 涵蓋 7 個領域，並內建離線 **IEEE OUI 廠商資料庫**。原生支援 Windows、Linux、macOS、iOS、Android 五個平台，提供深色 / 淺色主題與五種介面語言。

劃分子網路、規劃 VLAN、檢查位址重疊、產生 DHCP 位址池與裝置設定、彙總路由，打開就能算；斷網也能搜尋和複製命令。

## 介面截圖

| **命令 · 34 部離線手冊** | **工具 · 74 個工具** | **設定** |
| --- | --- | --- |
| <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/commands-light.png" /><img src="docs/shots/commands.png" width="230" alt="命令頁：34 部離線手冊與搜尋" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/tools-light.png" /><img src="docs/shots/tools.png" width="230" alt="工具頁：依分類顯示 74 個工具" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/settings-light.png" /><img src="docs/shots/settings.png" width="230" alt="設定頁：外觀、語言與工具預設值" /></picture> |
| **子網路計算器** | **網段重疊檢測** | **DHCP 位址池** |
| <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/ip_calc-light.png" /><img src="docs/shots/ip_calc.png" width="230" alt="子網路計算器結果" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/cidr_overlap-light.png" /><img src="docs/shots/cidr_overlap.png" width="230" alt="網段重疊檢測報告" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/dhcp_pool-light.png" /><img src="docs/shots/dhcp_pool.png" width="230" alt="DHCP 位址池與設定產生" /></picture> |
| **VLAN 位址規劃** | **路由彙總** | **IPv6 子網路工具** |
| <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/vlan_planner-light.png" /><img src="docs/shots/vlan_planner.png" width="230" alt="VLAN 位址規劃與 CSV 匯出" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/route_sum-light.png" /><img src="docs/shots/route_sum.png" width="230" alt="路由彙總結果" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/ipv6_tool-light.png" /><img src="docs/shots/ipv6_tool.png" width="230" alt="IPv6 子網路工具" /></picture> |

<sub>行動裝置截圖（390×844）。在 GitHub 上每張圖都會跟隨系統主題在深色與淺色之間切換。</sub>

## 主要特點

- **74 個網路與維運工具**，依 6 個分類整理 —— 70 個純本機計算或內建表，4 個聯網工具帶 ☁ 標記。
- **34 部離線命令速查手冊**（7 個領域、4589 條命令），支援全域搜尋、手冊內搜尋與一鍵複製。
- **離線 IEEE OUI 廠商查詢** —— 內建 59000+ 筆 MAC 分配記錄，無需聯網。
- **五平台原生建置**：Windows、Linux、macOS、iOS、Android；深色 / 淺色外觀與五種介面語言。
- 每個工具都會記住上次輸入；可釘選常用工具；單筆結果與整份報告都能一鍵複製。

## 下載

**v1.4.0** 的五平台安裝包已發佈在 [GitHub Releases](https://github.com/freewu/network-assistant/releases/tag/v1.4.0)：

- [Windows x64（zip）](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-windows-x64.zip)
- [Linux x64（tar.gz）](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-linux-x64.tar.gz)
- [macOS（zip）](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-macos.zip)
- [iOS（未簽署，zip）](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-ios-unsigned.zip)
- [Android（APK）](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-android.apk)

## 命令（離線速查）

導覽列第一個 **「命令」** 頁依 7 個網路領域列出全部 34 部內建速查手冊：頂部分類下拉可只看某一領域，搜尋框在全部手冊的命令與說明裡檢索；點卡片進入詳情頁可依分組摺疊瀏覽、頁內搜尋並一鍵複製命令。

| 領域 | 內建手冊 |
| --- | --- |
| 系統與 Shell | Linux 常用命令（系統 / 網路排查 / 防火牆）、Windows CMD（網路診斷）、`tc` 流量控制、Linux 效能（CPU / 記憶體 / 磁碟 IO / 網路排查與 `perf` 剖析） |
| 網路診斷與抓包 | `curl`、`nmap`、`tcpdump`、Wireshark 顯示過濾器、`nc` 連接埠監聽與轉發 |
| 壓測與效能 | `ab`、`wrk`、`wrk2`、`k6`、`vegeta`、`hey` |
| 容器與 Kubernetes | Docker、`K8S`（Service / Ingress 與排障）、`nerdctl`、`istioctl`、`cilium` |
| Web 服務與負載平衡 | Nginx、OpenResty、APISIX、Traefik、HAProxy、Keepalived |
| 安全與憑證 | `openssl`、`certbot`、`ssh-keygen` |
| 虛擬化與帶外管理 | `virsh`（KVM）、ESXi `esxcli`、XenServer `xe`、`ipmitool`、`racadm` |

- 資料在建置期由 `tool/export_commands.py` 匯出為 `assets/db/commands.json`，執行時純離線載入，無資料庫相依。
- 共 34 部手冊 / 7 個領域 / 4589 條命令；整部保留的網路手冊附「常用組合」與「常見問題」。
- 點選命令或右側複製按鈕都會複製並提示；分類下拉與搜尋可疊加使用。

## 工具（74 個）

**「工具」** 頁以應用程式商店的形式列出全部 74 個工具，點開即用。其中 70 個純本機計算或使用內建表；四個需要聯網，卡片上帶 ☁ 標記：**IP 歸屬地、DNS 查詢、WHOIS 查詢、網路診斷**。頁面依 6 個分類分區顯示，並提供分類下拉篩選與搜尋。

### 位址與子網路 (15)

| 工具 | 作用 |
| --- | --- |
| **子網路計算器** | 網路位址、廣播與可用主機一次算清 |
| **子網劃分** | 一個大網段拆成等長子網 |
| **VLSM 規劃** | 按需求大小從大到小分配位址段 |
| **子網速查表** | 一個位址，看清所有前綴的網段 |
| **遮罩互轉** | 遮罩、反遮罩、CIDR 三向轉換 |
| **網段重疊偵測** | 批次檢查位址規劃有沒有撞車 |
| **DHCP 位址池** | 扣掉靜態位址，順手產生設定 |
| **IPv6 子網工具** | 壓縮、展開、網段與介面識別碼 |
| **IP 屬性判斷** | 私網、迴路、群播一次看清 |
| **IP 排序去重** | 貼上一列位址，按數值排好 |
| **IP 協定號** | TCP 6、UDP 17、ICMP 1… |
| **MAC 位址轉換** | 多種寫法互換，順便算 EUI-64 |
| **MAC 位址廠商** | 輸入 MAC 查 IEEE 註冊廠商與位址 |
| **萬用字元遮罩計算器** | 遮罩、萬用字元、CIDR 互轉與連續性校驗 |
| **IPAM 位址規劃器** | 管理基礎網段內的子網路分配，偵測重疊並尋找下一個可用子網路 |

### 路由與交換 (8)

| 工具 | 作用 |
| --- | --- |
| **路由彙總** | 多條明細合成一條彙總路由 |
| **路由優先級** | 華為優先級 / 思科 AD 對照表 |
| **VLAN 位址規劃** | 按主機數切分子網，配好閘道 |
| **VLAN ID 檢核** | 1 ~ 4094 哪些能用一查就懂 |
| **連接埠速率雙工看板** | 標出半雙工與速率不匹配連接埠 |
| **AS 號校驗** | 校驗 AS 號範圍，區分公有/私有，附 BGP 設定 |
| **ACL 規則助手** | 轉換 ACL 規則、檢查衝突，產生裝置設定參考 |
| **路由設定產生** | 依廠商與類型產生 Cisco / 華為 / H3C 的路由器、交換器設定範本 |

### 診斷與查詢 (8)

| 工具 | 作用 |
| --- | --- |
| **頻寬換算** | bps 與 B/s 互換，算清傳輸耗時 |
| **頻寬時延** | BDP = 頻寬 × RTT，視窗該開多大 |
| **IP 歸屬地 ☁** | 國家、省市、電信商與 ASN 一查就知道 |
| **DNS 查詢 ☁** | 走 DoH 查 A / AAAA / MX / TXT 記錄 |
| **DNS 伺服器** | 公用與三大電信商 DNS 位址速查 |
| **WHOIS 查詢 ☁** | 網域註冊商、狀態與到期時間 |
| **網路診斷 ☁** | TCP 探測、連接埠掃描與下載測速 |
| **DNS 記錄校驗器** | 校驗 zone 記錄格式，發現 CNAME 衝突與重複 |

### 協定與視覺化 (8)

| 工具 | 作用 |
| --- | --- |
| **遮罩二進位視覺化** | 把 CIDR 展開成 32 位色塊，點任意位改前綴 |
| **遮罩數軸視覺化** | 數軸上展示遮罩連續 1 位如何切分子網 |
| **子網位元視覺化** | 逐位元展示 IPv4/IPv6 位址，網路位分色 |
| **CIDR 位址空間視覺化** | 把網段畫成色塊，一眼看出重疊與浪費 |
| **路由路徑繪圖器** | 按路由表畫出轉發路徑，展示最長前綴匹配 |
| **VLAN 隔離視覺化** | 編排連接埠與 Trunk，劃分廣播域 |
| **MTU 分片視覺化** | 設定 MTU 與封包大小，展示 IPv4 分片與 DF 設定 |
| **封包標頭視覺化** | 逐欄位拆解 IPv4/TCP/UDP 標頭並即時計算校驗和 |

### 系統維運 (27)

| 工具 | 作用 |
| --- | --- |
| **Chmod 權限** | 勾選權限位即時產生 chmod 命令，支援數字與符號寫法互轉 |
| **Umask 與檔案權限計算器** | umask 與預設權限換算、八進位與 rwx 符號互轉並產生 chmod 指令 |
| **磁碟水位預估** | 依目前使用量與日均成長推算達到水位線和寫滿的時間，反推擴充容量 |
| **Fstab 產生與校驗** | 編輯 /etc/fstab 項目並即時校驗，產生可貼上的設定與驗證指令 |
| **Sysctl 參數產生器** | 依情境挑選核心參數，產生 sysctl.d 設定與 sysctl -w 指令 |
| **Systemd Unit 產生器** | 依表單產生 .service 檔案與安裝指令，含相依性、重啟策略與資源限制 |
| **dmesg 關鍵字過濾** | 貼上核心日誌依 OOM、IO 錯誤、鏈路抖動篩選並產生過濾指令 |
| **LVM 規劃計算器** | 依磁碟與 PE 規劃 VG 容量、拆分 LV 並產生建立指令 |
| **NVR 儲存計算器** | 依碼率估算監控錄影容量與所需硬碟數量 |
| **檔案系統配額估算** | 依使用者數與檔案大小估算容量與 inode 缺口並產生配額指令 |
| **RAID 容量計算器** | 計算各 RAID 級別可用容量、冗餘開銷與容錯能力 |
| **lsblk 解析器** | 還原磁碟分割結構，標出未掛載/未格式化裝置並給出指令 |
| **tc 流量控制規則** | 產生 HTB / TBF / netem 限速與弱網模擬指令 |
| **備份視窗與 RPO/RTO 計算器** | 依資料量、備份策略、頻寬與壓縮去重估算備份視窗、RPO/RTO、復原鏈與保留容量 |
| **磁碟 IOPS / RAID 效能估算器** | 依磁碟類型、RAID 級別與讀寫比例估算隨機 IOPS、順序頻寬、寫入懲罰與重建時間 |
| **日誌容量與保留估算器** | 依日誌量、壓縮比、副本與保留天數估算儲存需求，產生 ILM / logrotate / Loki 設定 |
| **K8s 節點與 Pod 資源規劃計算器** | 估算單節點可調度 Pod、所需節點數與資源使用率，產生 Deployment YAML |
| **Prometheus 儲存容量估算器** | 按活躍序列數、採集間隔與保留天數估算 TSDB 磁碟需求、寫入速率，產生啟動參數、告警規則與分析命令 |
| **伺服器並發與頻寬估算器** | 按日均 PV、峰值係數、回應時間與回應大小估算 QPS、並發連線與頻寬，給出伺服器台數及 Nginx/Tomcat 設定建議 |
| **ss / netstat 輸出解析** | 貼上 ss 或 netstat 輸出，解析監聽連接埠、連線狀態與行程歸屬，標出暴露風險與異常連線 |
| **連接埠規劃表產生** | 按服務、協定、連接埠範圍、節點與暴露範圍整理連接埠規劃，自動偵測連接埠衝突與公網高危暴露，匯出 Markdown / CSV |
| **Swap / ulimit 規劃器** | 依記憶體與業務情境規劃 Swap 大小、swappiness，依並行連線推算 nofile / nproc 並產生 sysctl、limits.conf 與 systemd 設定 |
| **Docker daemon.json 產生器** | 視覺化產生 /etc/docker/daemon.json，涵蓋資料目錄、日誌輪替、網路位址池、鏡像來源與安全選項，附校驗與排錯命令 |
| **auditd 審計規則產生器** | 視覺化產生 /etc/audit/rules.d/audit.rules，涵蓋全域控制、watch、系統呼叫與特權命令 |
| **TLS 安全設定產生器** | 為 Nginx / Apache 產生現代 TLS 設定，涵蓋協定、套件、HSTS、OCSP、HTTP/2、mTLS 與驗證命令 |
| **Netplan 靜態 IP 設定產生器** | 表單化產生 Ubuntu / Debian Netplan YAML，支援多網卡、雙棧、靜態路由，並附校驗與部署命令 |
| **網卡 Bond / Bridge / VLAN 設定產生器** | 組合產生 Bond、Bridge 與 VLAN 設定，支援 nmcli / netplan / ifcfg / systemd-networkd 四種後端與風險提示 |

### 安全與設定 (8)

| 工具 | 作用 |
| --- | --- |
| **sshd_config 產生器** | 按安全基線產生 sshd 設定片段與校驗重載指令 |
| **nginx 設定產生器** | 按場景產生站點 vhost 設定與部署指令 |
| **htpasswd 產生** | 離線產生 bcrypt / apr1 / SHA1 基礎認證密碼行 |
| **iptables 規則** | 解析防火牆規則並產生指令、腳本與常用場景設定 |
| **SSH 金鑰產生器** | 本機產生 Ed25519 / RSA / ECDSA 金鑰對與 SHA256 指紋 |
| **fail2ban 設定產生器** | 按 sshd / Nginx 等 Jail 與封禁策略產生 jail.local，附風險檢查與解除封禁指令 |
| **防火牆規則產生器（iptables / nftables）** | 按預設策略、SSH 限速與放行規則產生可執行防火牆腳本，附風險檢查與持久化指令 |
| **sudoers 設定產生器** | 按使用者/群組、主機與命令白名單產生 /etc/sudoers.d 設定片段，附風險檢查與校驗部署步驟 |

- 每個工具都會記住上次填的內容（鍵 `tool.<工具 id>`，值是一小段 JSON），離開頁面時與停止輸入 400 ms 後各寫一次磁碟。
- 有 tab 的工具可以在設定頁選「預設分頁」：遮罩轉換、頻寬換算、DHCP 位址池、網路診斷、iptables 規則。
- 聯網工具只發 HTTPS 請求（`dart:io` 的 `HttpClient`）與 TCP Socket 探測。
- MAC 位址廠商資料來自 IEEE OUI 標準庫（`https://standards-oui.ieee.org/`），由 `tool/export_oui.py` 產生並離線內建。
- 結果列右側自帶複製按鈕，批次類結果支援一次複製全部或複製報告。
- 工具或命令手冊卡片右上角的圖釘可以釘選，釘選數量可在設定頁調整（2 ~ 5，預設 3）；工具與手冊各自獨立計算。
- 工具頁依 6 個分類分區顯示，支援分類下拉篩選，以及依名稱、賣點與分類名搜尋，找不到時給空狀態提示與「清空搜尋」。工具在「工具」tab 內部開啟（內嵌 `Navigator`），底部導覽列始終保留，返回鍵回到應用程式列表。

## 設定

- 外觀：跟隨系統 / 淺色 / 深色。
- 語言：简体中文、繁體中文、English、日本語、Español（介面與工具、命令頁文案立即切換）。
- 工具預設值：逐條設定 5 個帶 tab 工具的預設分頁。
- 系統匣（僅 Windows 桌面版）：開啟「關閉視窗時最小化到系統匣」後，點關閉按鈕只是收進系統匣，程式繼續在背景執行；系統匣圖示與自繪右鍵選單配色跟隨淺色 / 深色展示模式，單擊恢復視窗，右鍵選單帶圖示，可顯示 / 隱藏、切換語言與展示模式或結束。
- 命令資料：顯示內建速查庫的手冊 / 命令數量、產生日期與資料來源。
- 關於：版本與開源位址（一鍵複製）；桌面版視窗標題後附版本號（如「網工助手 1.4.0」）。
- 設定只存在本機：Windows 在 `%APPDATA%\network-assistant\settings.json`，其他平台在 `~/.config/network-assistant/settings.json`。

## 開發

專案用 justfile 管理，例行操作都走 `just`（在 WSL 裡會自動經 `cmd.exe` 換成 Windows 路徑）：

```bash
just            # 列出全部命令
just check      # 格式檢查 + 靜態分析 + 全部測試（提交前必跑）
just test       # 全部測試；just test-tools / test-commands / test-core / test-widget
just dev        # 在目前桌面平台啟動除錯：Windows → windows，macOS → macos
just run        # 本機執行；just windows / linux / macos / ios / android 指定平台
just icons      # 由 logo.jpg 重新產生五平台圖示
just build-windows / build-linux / build-macos / build-ios / build-apk
just site       # 本機預覽官網（docs/index.html，預設 8766 埠）
```

- Flutter 3.47 / Dart 3.13。
- 網路計算全部寫在 `lib/core/`（純 Dart，不依賴 Flutter，可單獨單測）：`ipv4.dart`、`ipv6.dart`、`number_format.dart`、`template.dart`。
- 命令速查：模型在 `lib/models/command_models.dart`，載入與檢索在 `lib/services/command_store.dart`（讀取 `assets/db/commands.json`），頁面在 `lib/ui/commands/`。
- 每個工具一個目錄 `lib/ui/tools/<id>/`：`defined.dart`（`ToolInfo`：id、圖示、顏色、分類、頁面建構器）、`<tool>_lang.dart`（五種語言的名稱與賣點）、`<tool>_strings.dart`（頁面文案表）、`<tool>_page.dart`（用共享元件組裝）；計算邏輯與資料放在 `<tool>.dart`。新增工具後在 `lib/ui/tools/tool_catalog.dart` 登記，帶 tab 的還要在 `lib/ui/tools/tool_tabs.dart` 加一行。
- 共享元件：篩選列 `FilterSearchField` / `FilterSelectBox` 在 `lib/ui/widgets/filter_bar.dart`；工具頁 State 混入 `AppAppearanceAware` 以在切換主題 / 語言時重建，輸入草稿用 `ToolDraft('<工具 id>')`。
- 官網在 `docs/`：靜態 `index.html` + `assets/site.css`、`assets/site.js`、`assets/i18n.js`；介面語言為 zh-Hans / zh-Hant / en / ja / es，支援手動切換深 / 淺色；截圖是 390×844 行動裝置截圖，在 `docs/shots/` 中依 `<name>.png` 與 `<name>-light.png` 成對存放；用 `just site` 預覽。
- 推送 `v*` tag 會觸發 `.github/workflows/release.yml`，自動建置並發佈五平台 GitHub Release。
- 協作約定（含「每次開發完成必須 commit 並 push」的硬性要求）見 [AGENTS.md](AGENTS.md)。

```text
lib/
  core/       純 Dart IPv4 / IPv6 / 數字格式化 / 模板佔位符
  l10n/       AppStrings、CommandStrings 與語言切換入口
  models/     命令速查資料模型
  services/   命令資料來源、設定儲存、聯網用戶端 / TCP 探測、系統匣
  state/      SettingsController、外觀通知
  theme/      AppColors 與主題
  ui/
    commands/ 命令頁、速查手冊詳情頁與複製動作
    widgets/  搜尋篩選列、設定卡片等通用元件
    tools/    工具頁外殼與各工具目錄
assets/db/
  commands.json        34 部手冊、4589 條命令
  ieee_oui.tsv.gz      IEEE OUI 離線廠商資料
docs/
  index.html           靜態官網（五種語言，手動深淺色切換）
  assets/              site.css、site.js、i18n.js
  shots/               390×844 行動裝置截圖，深 / 淺色成對
tool/                  圖示產生、命令資料與 OUI 匯出腳本
test/
  commands_test.dart   命令資料、複製與頁面
  core_test.dart       數字格式化與模板佔位符
  ip_test.dart         IPv4 / IPv6 純計算
  tools_test.dart      工具目錄、文案完整性與各工具計算
  smoke_test.dart      每個工具頁在五種語言下都能渲染
```

## 授權

MIT 授權，見 [LICENSE](LICENSE)。
