<p align="center">
  <a href="README.md">English</a> ·
  <a href="README.zh-Hans.md">简体中文</a> ·
  <a href="README.zh-Hant.md">繁體中文</a> ·
  <strong>日本語</strong> ·
  <a href="README.es.md">Español</a>
</p>

# network-assistant

<img src="logo.jpg" alt="ネットワーク助手のアイコン" width="96" align="right" />

**ネットワーク助手** は、ネットワークエンジニア向けのオフライン優先 Flutter ツールボックスです。**74 個のネットワーク・運用ツール**、7 分野にわたる **34 冊のオフラインコマンド早見表（4589 コマンド）**、さらにオフラインの **IEEE OUI ベンダーデータベース** を内蔵。Windows・Linux・macOS・iOS・Android の 5 プラットフォームにネイティブ対応し、ダーク / ライトテーマと 5 つの表示言語を備えます。

サブネット分割、VLAN 設計、アドレス重複チェック、DHCP プールと機器設定の生成、ルート集約まで、開いたらすぐ計算。オフラインでもコマンドの検索とコピーができます。

## スクリーンショット

| **コマンド · 34 冊の早見表** | **ツール · 74 個** | **設定** |
| --- | --- | --- |
| <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/commands-light.png" /><img src="docs/shots/commands.png" width="230" alt="コマンド画面：34 冊のオフライン早見表と検索" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/tools-light.png" /><img src="docs/shots/tools.png" width="230" alt="ツール画面：カテゴリ別に並ぶ 74 個のツール" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/settings-light.png" /><img src="docs/shots/settings.png" width="230" alt="設定画面：外観・言語・ツールの既定値" /></picture> |
| **サブネット計算** | **アドレス重複チェック** | **DHCP プール** |
| <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/ip_calc-light.png" /><img src="docs/shots/ip_calc.png" width="230" alt="サブネット計算の結果" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/cidr_overlap-light.png" /><img src="docs/shots/cidr_overlap.png" width="230" alt="アドレス重複チェックのレポート" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/dhcp_pool-light.png" /><img src="docs/shots/dhcp_pool.png" width="230" alt="DHCP プールと設定生成" /></picture> |
| **VLAN アドレス設計** | **ルート集約** | **IPv6 サブネットツール** |
| <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/vlan_planner-light.png" /><img src="docs/shots/vlan_planner.png" width="230" alt="VLAN アドレス設計と CSV 書き出し" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/route_sum-light.png" /><img src="docs/shots/route_sum.png" width="230" alt="ルート集約の結果" /></picture> | <picture><source media="(prefers-color-scheme: light)" srcset="docs/shots/ipv6_tool-light.png" /><img src="docs/shots/ipv6_tool.png" width="230" alt="IPv6 サブネットツール" /></picture> |

<sub>モバイル版のスクリーンショット（390×844）。GitHub 上では OS のテーマに合わせてダーク / ライトの画像が切り替わります。</sub>

## 主な特徴

- **6 カテゴリ・74 個のネットワーク／運用ツール** —— 70 個は完全にローカル計算または内蔵テーブル、4 個のオンラインツールには ☁ を表示。
- **34 冊のオフラインコマンド早見表**（7 分野・4589 コマンド）。全体検索・冊子内検索・ワンタップコピーに対応。
- **オフライン IEEE OUI ベンダー検索** —— 59000 件以上の MAC 割り当てを内蔵し、通信不要。
- **5 プラットフォーム向けネイティブビルド**：Windows・Linux・macOS・iOS・Android。ダーク / ライト外観と 5 言語。
- 各ツールは前回の入力を記憶。よく使うツールはピン留め可能。結果の行やレポート全体をワンクリックでコピーできます。

## ダウンロード

**v1.4.0** の 5 プラットフォーム向けパッケージは [GitHub Releases](https://github.com/freewu/network-assistant/releases/tag/v1.4.0) で公開中です：

- [Windows x64（zip）](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-windows-x64.zip)
- [Linux x64（tar.gz）](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-linux-x64.tar.gz)
- [macOS（zip）](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-macos.zip)
- [iOS（未署名・zip）](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-ios-unsigned.zip)
- [Android（APK）](https://github.com/freewu/network-assistant/releases/download/v1.4.0/network-assistant-v1.4.0-android.apk)

## コマンド（オフライン早見表）

ナビゲーションの最初のタブ **「コマンド」** では、7 つのネットワーク分野にわたる 34 冊の早見表を一覧できます。上のカテゴリドロップダウンで分野を絞り込み、検索ボックスで全冊子のコマンドと説明を横断検索。カードを開くとグループごとに折りたたんで閲覧でき、冊子内検索とワンタップコピーが使えます。

| 分野 | 収録している早見表 |
| --- | --- |
| システムと Shell | Linux コマンド（システム / ネットワーク調査 / ファイアウォール）、Windows CMD（ネットワーク診断）、`tc` トラフィック制御、Linux パフォーマンス（CPU / メモリ / ディスク IO / ネットワーク調査と `perf` プロファイル） |
| ネットワーク診断とパケットキャプチャ | `curl`、`nmap`、`tcpdump`、Wireshark 表示フィルタ、`nc` ポート待ち受けと転送 |
| 負荷試験とパフォーマンス | `ab`、`wrk`、`wrk2`、`k6`、`vegeta`、`hey` |
| コンテナと Kubernetes | Docker、`K8S`（Service / Ingress とトラブルシュート）、`nerdctl`、`istioctl`、`cilium` |
| Web サービスとロードバランシング | Nginx、OpenResty、APISIX、Traefik、HAProxy、Keepalived |
| セキュリティと証明書 | `openssl`、`certbot`、`ssh-keygen` |
| 仮想化とアウトオブバンド管理 | `virsh`（KVM）、ESXi `esxcli`、XenServer `xe`、`ipmitool`、`racadm` |

- データはビルド時に `tool/export_commands.py` で `assets/db/commands.json` に書き出され、実行時は完全にオフラインで読み込みます（データベース不要）。
- 34 冊 / 7 分野 / 4589 コマンド。全文収録のネットワーク冊子には「よく使う組み合わせ」と「よくある質問」を掲載。
- コマンドの行または右側のコピーアイコンをタップするとコピーされ通知が表示されます。カテゴリ絞り込みと検索は併用できます。

## ツール（74 個）

**「ツール」** タブでは 74 個のツールをアプリ一覧のように表示し、タップですぐ使えます。70 個は完全ローカル計算または内蔵テーブル、4 個はネットワークが必要で ☁ を表示しています：**IP 地理位置情報、DNS 検索、WHOIS 検索、ネットワーク診断**。ページは 6 カテゴリに分かれ、カテゴリ絞り込みと検索に対応します。

### アドレスとサブネット (15)

| ツール | できること |
| --- | --- |
| **サブネット計算** | ネットワーク・ブロードキャスト・利用可能ホスト |
| **サブネット分割** | 大きなネットワークを等分 |
| **VLSM 設計** | 大きい要件から順に割り当て |
| **サブネット早見表** | 1 つのアドレスで全プレフィックスを確認 |
| **マスク変換** | マスク・ワイルドカード・CIDR を相互変換 |
| **CIDR 重複チェック** | サブネットの衝突を一括検出 |
| **DHCP プール設計** | 固定 IP を除いて設定を生成 |
| **IPv6 ツール** | 圧縮・展開・サブネット・インターフェース ID |
| **IP アドレス判定** | プライベート・ループバック・マルチキャスト |
| **IP 並べ替え** | アドレス一覧を数値順に整列 |
| **IP プロトコル番号** | TCP 6、UDP 17、ICMP 1… |
| **MAC アドレス変換** | 書式変換と EUI-64 生成 |
| **MAC ベンダー検索** | IEEE 登録のベンダーと住所を検索 |
| **ワイルドカードマスク計算** | マスク・ワイルドカード・CIDR を相互変換 |
| **IPAM アドレスプランナー** | サブネット割当を管理し重複検出と次の空きサブネットを算出 |

### ルーティングとスイッチング (8)

| ツール | できること |
| --- | --- |
| **ルート集約** | 複数の経路を 1 つに集約 |
| **ルート優先度** | Huawei と Cisco の距離比較 |
| **VLAN アドレス設計** | ホスト数からサブネットとゲートウェイを算出 |
| **VLAN ID チェック** | 1 ~ 4094 の扱いを確認 |
| **ポート速度・デュプレックスボード** | 半二重と速度不一致のポートを検出 |
| **AS 番号チェック** | AS 番号の範囲・種別を検証し BGP 設定例を生成 |
| **ACL ルールアシスタント** | ACL ルールを変換し競合を検出して設定を生成 |
| **ルート設定生成** | Cisco / Huawei / H3C のルーター・スイッチ設定テンプレートを生成 |

### 診断と検索 (8)

| ツール | できること |
| --- | --- |
| **帯域換算** | bps と B/s の変換と転送時間 |
| **帯域遅延積** | BDP = 帯域 × RTT、ウィンドウ設計 |
| **IP 地理位置 ☁** | 国・都市・ISP・ASN を検索 |
| **DNS 検索 ☁** | DoH で A / AAAA / MX / TXT を引く |
| **DNS サーバー** | 公共・キャリア DNS アドレス一覧 |
| **WHOIS 検索 ☁** | 登録業者・状態・有効期限 |
| **ネットワーク診断 ☁** | TCP 疎通・ポートスキャン・速度測定 |
| **DNS レコードチェッカー** | ゾーン記録の形式・CNAME 競合・重複を検証 |

### プロトコルと可視化 (8)

| ツール | できること |
| --- | --- |
| **マスク2進数ビジュアライザー** | CIDR を 32 ビットに展開してプレフィックスを変更 |
| **マスク数直線ビジュアライザー** | マスクビットでネットワークがどう分割されるか表示 |
| **サブネットビットビジュアライザー** | IPv4/IPv6 アドレスを 1 ビットずつ表示 |
| **CIDR アドレス空間ビジュアライザー** | サブネットを色ブロックで可視化し重複を発見 |
| **ルートパス描画** | ルーティングテーブルから転送経路を描画 |
| **VLAN 分離ビジュアライザー** | ポートとトランクを整理しブロードキャストドメインを可視化 |
| **MTU フラグメンテーション可視化** | MTU とパケット長から IPv4 分片をシミュレート |
| **パケットヘッダビジュアライザー** | IPv4/TCP/UDP ヘッダを分解しチェックサムを計算 |

### システム運用 (27)

| ツール | できること |
| --- | --- |
| **chmod パーミッション** | ビットを切り替えて chmod コマンドを生成・変換 |
| **Umask・権限計算機** | umask と既定権限の換算、8進数と rwx の相互変換と chmod 生成 |
| **ディスク水位予測** | 使用量と増加率から水位到達・満杯時期と拡張容量を試算 |
| **fstab 生成・検証** | /etc/fstab のエントリを編集して検証・コマンド生成 |
| **Sysctl パラメータ生成** | シナリオ別にカーネルパラメータを選び設定とコマンドを生成 |
| **Systemd Unit 生成** | フォームから .service ファイルとインストールコマンドを生成 |
| **dmesg キーワードフィルタ** | カーネルログを OOM や IO エラーなどで絞り込み、コマンドを生成 |
| **LVM プランナー** | ディスクと PE から VG 容量を計算し LV を分割、コマンドを生成 |
| **NVR ストレージ計算** | ビットレートから録画容量と必要なディスク数を試算 |
| **ファイルシステム配額計算** | ユーザー数とファイルサイズから容量と inode の不足を試算 |
| **RAID 容量計算** | RAID レベル別の有効容量・冗長オーバーヘッド・耐障害性を計算 |
| **lsblk パーサー** | ディスク構成を復元し、未マウント・未フォーマットを検出してコマンドを提示 |
| **tc トラフィック制御ルール** | HTB / TBF / netem の帯域制限・擬似ネットワーク障害コマンドを生成 |
| **バックアップウィンドウ・RPO/RTO 計算ツール** | データ量・バックアップ方式・帯域・圧縮/重複排除からバックアップウィンドウ、RPO/RTO、復元チェーン、保持容量を試算 |
| **ディスク IOPS / RAID 性能估算ツール** | ディスク種別・RAID レベル・読み書き比率からランダム IOPS、シーケンシャル帯域、書き込みペナルティ、再構築時間を試算 |
| **ログ容量と保持期間の見積もりツール** | ログ量・圧縮率・レプリカ数・保持日数からストレージ要件を試算し、ILM / logrotate / Loki 設定を生成 |
| **K8s ノードと Pod リソース計画計算ツール** | ノードあたりのスケジュール可能 Pod 数・必要ノード数・リソース使用率を算出し、Deployment YAML を生成 |
| **Prometheus ストレージ容量計算ツール** | アクティブシリーズ数・スクレイプ間隔・保持日数から TSDB のディスク要件と書き込み速度を見積もり、起動引数・アラートルール・解析コマンドを生成 |
| **サーバー同時接続数・帯域計算ツール** | 日次 PV・ピーク係数・応答時間・応答サイズから QPS、同時接続数、帯域を推定し、サーバー台数と Nginx/Tomcat 設定を提示 |
| **ss / netstat 出力解析ツール** | ss や netstat の出力を貼り付け、待ち受けポート・接続状態・プロセスを解析し、露出リスクと異常接続を指摘 |
| **ポート計画表ジェネレーター** | サービス・プロトコル・ポート範囲・ノード・公開範囲でポート計画を整理し、競合と公開リスクを検出して Markdown / CSV を出力 |
| **Swap / ulimit プランナー** | メモリと用途から Swap サイズと swappiness を計画し、同時接続数から nofile / nproc を算出して sysctl・limits.conf・systemd 設定を生成 |
| **Docker daemon.json ジェネレーター** | データルート・ログローテーション・アドレスプール・ミラー・セキュリティ項目を備えた /etc/docker/daemon.json を生成し、検証とトラブルシュートコマンドを出力 |
| **auditd ルールジェネレーター** | グローバル制御・watch・システムコール・特権コマンドを備えた /etc/audit/rules.d/audit.rules を生成 |
| **TLS セキュリティ設定ジェネレーター** | Nginx / Apache 向けの TLS 設定（プロトコル・暗号スイート・HSTS・OCSP・HTTP/2・mTLS）と検証コマンドを生成 |
| **Netplan 静的 IP 設定ジェネレーター** | Ubuntu / Debian 向け Netplan YAML をフォームで生成。複数 NIC・デュアルスタック・静的ルートに対応 |
| **NIC Bond / Bridge / VLAN 設定ジェネレーター** | Bond・Bridge・VLAN を組み合わせた設定を nmcli / netplan / ifcfg / systemd-networkd 形式で生成 |

### セキュリティと設定 (8)

| ツール | できること |
| --- | --- |
| **sshd_config ジェネレーター** | セキュリティ基準に沿った sshd 設定断片と検証・再読み込みコマンドを生成 |
| **nginx 設定ジェネレーター** | シナリオ別に vhost 設定とデプロイコマンドを生成 |
| **htpasswd ジェネレーター** | bcrypt / apr1 / SHA1 のベーシック認証行をオフライン生成 |
| **iptables ルール** | ファイアウォールルールを解析し、コマンド・スクリプト・定番設定を生成 |
| **SSH キー生成ツール** | Ed25519 / RSA / ECDSA のキーペアと SHA256 フィンガープリントをローカル生成 |
| **fail2ban 設定ジェネレーター** | sshd / Nginx などの Jail と遮断ポリシーから jail.local を生成し、リスク検査と解除コマンドを添付 |
| **ファイアウォールルール生成ツール（iptables / nftables）** | 既定ポリシー・SSH レート制限・許可ルールから実行可能なファイアウォールスクリプトを生成し、リスク検査と永続化コマンドを添付 |
| **sudoers 設定ジェネレーター** | ユーザー/グループ・ホスト・許可コマンドから /etc/sudoers.d 断片を生成し、リスク検査と検証・配備手順を提示 |

- 各ツールは前回の入力を記憶します（キー `tool.<ツール id>`、値は小さな JSON）。ページを離れた時と入力停止 400 ms 後に保存します。
- タブ付きツールは設定ページで既定タブを選べます：マスク変換、帯域換算、DHCP プール、ネットワーク診断、iptables ルール。
- オンラインツールは HTTPS リクエスト（`dart:io` の `HttpClient`）と TCP Socket の疎通確認のみを送信します。
- MAC ベンダーデータは IEEE OUI レジストリ（`https://standards-oui.ieee.org/`）から取得し、`tool/export_oui.py` で生成してオフライン内蔵しています。
- 結果の行には右側にコピーボタンがあり、一括結果は全行コピーやレポートコピーに対応します。
- ツールまたはコマンドマニュアルのカード右上のピンでピン留めできます。ピン留め件数は設定ページで調整可能（2 ～ 5、既定 3）で、ツールとマニュアルはそれぞれ別にカウントされます。
- ツールページは 6 カテゴリに分かれ、カテゴリドロップダウンと名前・説明・カテゴリ名の検索に対応。見つからない場合は空状態と「検索をクリア」を表示します。ツールは「ツール」タブ内のネストされた `Navigator` で開くため、ボトムナビゲーションは常に表示され、戻るキーで一覧に戻れます。

## 設定

- 外観：システムに追従 / ライト / ダーク。
- 言語：简体中文、繁體中文、English、日本語、Español（UI・ツール・コマンドページの文言が即座に切り替わります）。
- ツールの既定値：タブ付き 5 ツールの既定タブを個別に設定。
- システムトレイ（Windows デスクトップ版のみ）：「閉じるときにトレイへ最小化」を有効にすると、閉じるボタンでトレイに格納され、アプリはバックグラウンドで動作を続けます。トレイアイコンと独自描画の右クリックメニューはライト / ダーク表示モードに連動し、シングルクリックでウィンドウを復元。メニューはアイコン付きで、表示 / 非表示、言語と表示モードの切り替え、終了ができます。
- コマンドデータ：内蔵早見表の冊子数 / コマンド数、生成日、データ出典を表示。
- アプリについて：バージョンとリポジトリ URL（ワンクリックコピー）。デスクトップ版のウィンドウタイトルにはバージョン番号が付きます（例：「ネットワーク助手 1.4.0」）。
- 設定はこの端末にのみ保存されます：Windows は `%APPDATA%\network-assistant\settings.json`、その他は `~/.config/network-assistant/settings.json`。

## 開発

プロジェクトは justfile で管理し、日常操作はすべて `just` で行います（WSL では `cmd.exe` 経由で自動的に Windows パスへ変換されます）：

```bash
just            # レシピ一覧
just check      # フォーマット検査 + 静的解析 + 全テスト（コミット前に必ず実行）
just test       # 全テスト。just test-tools / test-commands / test-core / test-widget
just dev        # 現在のデスクトップ環境でデバッグ起動：Windows → windows、macOS → macos
just run        # ローカル実行。windows / linux / macos / ios / android でプラットフォーム指定
just icons      # logo.jpg から 5 プラットフォームのアイコンを再生成
just build-windows / build-linux / build-macos / build-ios / build-apk
just site       # 公式サイトをローカルプレビュー（docs/index.html、既定ポート 8766）
```

- Flutter 3.47 / Dart 3.13。
- ネットワーク計算はすべて `lib/core/`（純粋な Dart、Flutter 非依存、単独で単体テスト可能）にあります：`ipv4.dart`、`ipv6.dart`、`number_format.dart`、`template.dart`。
- コマンド早見表：モデルは `lib/models/command_models.dart`、読み込みと検索は `lib/services/command_store.dart`（`assets/db/commands.json` を読む）、ページは `lib/ui/commands/`。
- ツールごとに `lib/ui/tools/<id>/` の 1 ディレクトリ：`defined.dart`（`ToolInfo`：id、アイコン、色、カテゴリ、ページビルダー）、`<tool>_lang.dart`（5 言語の名称と説明）、`<tool>_strings.dart`（ページ文言マップ）、`<tool>_page.dart`（共有ウィジェットで組み立て）；計算処理とデータは `<tool>.dart`。新しいツールは `lib/ui/tools/tool_catalog.dart` に登録し、タブ付きなら `lib/ui/tools/tool_tabs.dart` にも追加します。
- 共有 UI：絞り込みバー `FilterSearchField` / `FilterSelectBox` は `lib/ui/widgets/filter_bar.dart`。ツールページの State は `AppAppearanceAware` をミックスインしてテーマ / 言語切り替え時に再構築し、入力草稿は `ToolDraft('<ツール id>')` を使います。
- 公式サイトは `docs/`：静的 `index.html` と `assets/site.css`、`assets/site.js`、`assets/i18n.js`。表示言語は zh-Hans / zh-Hant / en / ja / es で、ダーク / ライトを手動切替可能。スクリーンショットは 390×844 のモバイル版を `docs/shots/` に `<name>.png` と `<name>-light.png` のペアで保存しています。`just site` でプレビュー。
- `v*` タグをプッシュすると `.github/workflows/release.yml` が実行され、5 プラットフォームの GitHub Release を自動ビルド・公開します。
- 協力ルール（タスク完了時に必ず commit と push を行う要件を含む）は [AGENTS.md](AGENTS.md) を参照。

```text
lib/
  core/       純 Dart の IPv4 / IPv6 / 数値整形 / テンプレート
  l10n/       AppStrings、CommandStrings、言語切り替え
  models/     コマンド早見表データモデル
  services/   コマンドデータ読み込み、設定保存、HTTP クライアント / TCP 探査、トレイ
  state/      SettingsController、外観通知
  theme/      AppColors とテーマ
  ui/
    commands/ コマンド一覧、早見表詳細、コピー処理
    widgets/  検索絞り込みバー、設定カードなどの共通部品
    tools/    ツールページ外枠と各ツールのディレクトリ
assets/db/
  commands.json        34 冊・4589 コマンド
  ieee_oui.tsv.gz      IEEE OUI オフラインベンダーデータ
docs/
  index.html           静的公式サイト（5 言語、ダーク / ライト手動切替）
  assets/              site.css、site.js、i18n.js
  shots/               390×844 のモバイルスクリーンショット（ダーク / ライト）
tool/                  アイコン生成、コマンドデータ / OUI 書き出しスクリプト
test/
  commands_test.dart   コマンドデータ、コピー、ページ
  core_test.dart       数値整形とテンプレート
  ip_test.dart         IPv4 / IPv6 の純粋計算
  tools_test.dart      ツール一覧、文言の網羅性、各ツールの計算
  smoke_test.dart      全ツールページが 5 言語で描画できること
```

## ライセンス

MIT ライセンス —— [LICENSE](LICENSE) を参照。
