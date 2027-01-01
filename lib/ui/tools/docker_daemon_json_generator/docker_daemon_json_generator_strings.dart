import '../../../l10n/app_language.dart';
import '../widgets/tool_localization.dart';

/// 「Docker daemon.json 生成器」页的文案。
const ToolStrings
kDockerDaemonJsonGeneratorStrings = <AppLanguage, Map<String, String>>{
  AppLanguage.zhHans: <String, String>{
    'title': 'Docker daemon.json 生成器',
    'desc': '可视化生成 /etc/docker/daemon.json，覆盖数据目录、日志轮转、网络地址池、镜像源与安全选项，附校验与排障命令',
    'presetTitle': '场景预设',
    'presetProd': '生产推荐',
    'presetProdDesc': 'overlay2 + 日志轮转 + live-restore',
    'presetLogrotate': '日志轮转与磁盘保护',
    'presetLogrotateDesc': 'json-file 100m × 5 + live-restore',
    'presetK8s': 'K8s 节点',
    'presetK8sDesc': 'systemd cgroup + userland-proxy 关闭 + 地址池规划',
    'presetMirror': '镜像加速与日志轮转',
    'presetMirrorDesc': 'registry-mirrors + DNS + 日志轮转',
    'presetSecurity': '安全加固',
    'presetSecurityDesc': 'no-new-privileges + 本地日志驱动 + 指标端口',
    'logTitle': '数据目录、存储与日志',
    'dataRoot': '数据目录（data-root）',
    'storageDriver': '存储驱动（storage-driver）',
    'storageDefault': '不指定（默认 overlay2）',
    'storageOverlay2': 'overlay2（推荐）',
    'storageBtrfs': 'btrfs',
    'storageZfs': 'zfs',
    'storageVfs': 'vfs（无 CoW，性能差）',
    'cgroupDriver': 'cgroup 驱动（exec-opts）',
    'cgroupDefault': '不指定',
    'cgroupSystemd': 'systemd（K8s / systemd 主机推荐）',
    'cgroupCgroupfs': 'cgroupfs',
    'logDriver': '日志驱动（log-driver）',
    'logJsonFile': 'json-file（默认）',
    'logLocal': 'local（推荐，结构化小体积）',
    'logJournald': 'journald（写入 systemd-journald）',
    'logSyslog': 'syslog（转发 syslog）',
    'logNone': 'none（丢弃日志，不建议）',
    'maxSize': '日志单文件上限（max-size）',
    'maxFile': '日志保留文件数（max-file）',
    'liveRestore': 'live-restore（重启 dockerd 时保持容器运行）',
    'logHint':
        'json-file 与 local 支持 max-size / max-file，可防止容器日志写满磁盘；live-restore 与 Docker Swarm 模式不兼容，单机 / Compose 场景更适用。修改 data-root 不会自动迁移已有数据。',
    'netTitle': '网络、地址池与镜像仓库',
    'bip': '默认网桥网关（bip）',
    'fixedCidr': '默认网桥容器网段（fixed-cidr）',
    'poolBase': '默认地址池 base',
    'poolSize': '默认地址池子网大小 size',
    'disableBridge': '禁用默认 docker0 网桥（bridge: none）',
    'iptables': 'iptables（默认启用，关闭会写入 false）',
    'ipForward': 'ip-forward',
    'ipMasq': 'ip-masq',
    'userlandProxy': 'userland-proxy（关闭后写入 false）',
    'registryMirrors': '镜像加速地址 registry-mirrors（每行一个 URL）',
    'insecureRegistries':
        '不安全仓库 insecure-registries（每行一个 host/IP/CIDR，不含 http://）',
    'dns': 'DNS 服务器（逗号或空格分隔，可选）',
    'dnsSearch': 'DNS 搜索域 dns-search（可选）',
    'netHint':
        '地址池用于自动创建自定义网络（docker network create），可避开公司内网与 K8s Pod/Service 网段；镜像加速地址需包含 http(s)://，优先使用 HTTPS。',
    'resourceTitle': '资源限制、安全与监控',
    'maxDownloads': '最大并发下载（留空默认）',
    'maxUploads': '最大并发上传（留空默认）',
    'metricsAddr': 'metrics-addr（Prometheus 指标地址，可选）',
    'noNewPrivileges': '启用 no-new-privileges（禁止容器内 setuid 提权）',
    'enableUlimits': '配置 default-ulimits（nofile）',
    'experimental': '同时写入 experimental: true（部分 Docker 版本开启 metrics 需要）',
    'resourceHint1':
        'no-new-privileges 适合安全基线，但可能影响依赖 sudo/su 或 setuid 的容器镜像；default-ulimits 可提高容器内文件描述符上限（默认继承 dockerd 的限制）。',
    'resourceHint2':
        '设置 metrics-addr 后，Docker 会在该地址暴露 Prometheus 指标（如 http://127.0.0.1:9323/metrics）；建议绑定 127.0.0.1 并通过防火墙或反向代理限制访问。',
    'resourceHint3':
        '关闭 userland-proxy 可减少 docker-proxy 进程、提升端口转发性能，但要求 iptables 开启；两者同时关闭会导致 -p 端口发布失效。',
    'errorsTitle': '参数有误',
    'errDataRootEmpty': '数据目录（data-root）不能为空',
    'errDataRootAbs': '数据目录（data-root）必须是绝对路径（以 / 开头）',
    'errDataRootSpace': '数据目录（data-root）不能包含空白字符',
    'errMaxSize': '日志单文件上限 max-size 格式无效，示例：100m 或 1g',
    'errMaxFile': '日志保留文件数 max-file 必须为正整数',
    'errBridgeBip': '已禁用默认网桥（bridge: none），不能再配置 bip 与 fixed-cidr',
    'errBip': '默认网桥网关（bip）格式无效，示例：172.17.0.1/16',
    'errFixedCidr': '默认网桥容器网段（fixed-cidr）格式无效，示例：172.17.0.0/16',
    'errFixedInBip': 'fixed-cidr 必须包含在 bip 指定的网段内',
    'errPoolBase': '默认地址池 base 格式无效，示例：10.20.0.0/16',
    'errPoolSizeEmpty': '填写默认地址池 base 后需同时填写子网大小 size（16~32）',
    'errPoolSizeRange': '默认地址池子网大小 size 必须为 16 到 32 之间的整数',
    'errPoolSizeSmall': '默认地址池 size 不能小于 base 的前缀长度',
    'errPoolOverlapBip': '默认地址池与默认网桥 bip 网段重叠，请更换地址池',
    'errPoolBaseEmpty': '填写默认地址池 size 前需先填写 base 网段',
    'errMirror': '镜像加速地址必须以 http:// 或 https:// 开头',
    'errInsecure': '不安全仓库格式无效（仅填 host、IP 或 CIDR，不要带 http://）',
    'errDns': 'DNS 服务器格式无效（逗号或空格分隔的 IPv4 地址）',
    'errDnsSearch': 'DNS 搜索域格式无效（逗号或空格分隔的域名）',
    'errDownloads': '最大并发下载必须为正整数',
    'errUploads': '最大并发上传必须为正整数',
    'errMetrics': 'metrics-addr 格式无效，示例：127.0.0.1:9323',
    'errUlimitEmpty': 'default-ulimits 的值不能为空，格式为 Soft:Hard（如 65535:65535）',
    'errUlimitFormat': 'default-ulimits 格式无效，示例：65535:65535',
    'errUlimitOrder': 'default-ulimits 的 Soft 不能大于 Hard',
    'okTitle': '配置校验通过',
    'okText':
        '配置校验通过：数据目录、日志轮转、网络地址池、DNS、资源限制与指标地址等检查均正常。部署前请确认 systemd drop-in 中没有与 daemon.json 冲突的启动参数。',
    'resultTitle': '生成结果',
    'tabJson': 'daemon.json',
    'tabDeploy': '部署步骤',
    'tabCheck': '校验与排查',
    'copyConfig': '复制配置',
    'copyCommands': '复制命令',
    'saveTo': '保存到 /etc/docker/daemon.json',
    'jsonHint':
        '请将 JSON 保存到 /etc/docker/daemon.json，确保文件是合法 JSON 且没有 systemd drop-in 冲突参数；重启 Docker 可能影响正在运行的容器，建议在可中断窗口操作并准备回滚备份。',
    'riskTitle': '风险与建议',
    'riskLevel': '风险等级',
    'riskHigh': '高',
    'riskMedium': '中',
    'riskLow': '低',
    'noRisk': '未发现明显风险。仍建议遵循最小权限原则，修改配置前备份并在可中断窗口重启 Docker。',
    'riskDataRoot':
        '修改了数据目录 data-root（{0}）：Docker 不会自动迁移旧数据目录，需停止服务后同步原有镜像与容器数据，并确认新目录空间充足',
    'riskVfs': '使用 vfs 存储驱动：无写时复制（CoW），性能与磁盘占用表现差，仅建议用于测试环境',
    'riskCgroupfs':
        '显式指定 cgroupfs：K8s / systemd 主机建议使用 native.cgroupdriver=systemd，与 kubelet 保持一致',
    'riskLogNone': '日志驱动 none 会丢弃全部容器日志，不建议用于生产环境',
    'riskLogDriver': '当前日志驱动 {0} 不写入本地文件，max-size 与 max-file 不会写入配置',
    'riskLogRotation': '未完整配置日志轮转（max-size 与 max-file）：容器日志可能写满磁盘，建议两者同时设置',
    'riskLiveRestore':
        '已启用 live-restore：重启 dockerd 时可保持容器运行，但与 Docker Swarm 模式不兼容，单机 / Compose 场景更适用',
    'riskDisableBridge': '禁用了默认 docker0 网桥（bridge: none）：未指定自定义网络的容器将无法使用默认网桥',
    'riskNoIptablesProxy':
        '同时关闭 iptables 与 userland-proxy：容器 -p 端口发布将失效，只能依赖 host 网络或外部转发',
    'riskNoIptables': '关闭 iptables：Docker 不再管理防火墙规则，端口发布与容器网络隔离需自行维护',
    'riskNoProxy':
        '关闭 userland-proxy：减少 docker-proxy 进程并提升端口转发性能，依赖 iptables 开启',
    'riskNoIpForward': '关闭 ip-forward：容器访问外部网络与端口转发可能失效',
    'riskNoIpMasq': '关闭 ip-masq：容器访问外部地址时不做源地址转换，需自行配置 SNAT',
    'riskHttpMirror': '镜像加速地址使用 http:// 明文：存在被中继篡改的风险，优先使用 HTTPS 地址',
    'riskInsecure':
        '配置了 insecure-registries：允许 HTTP 或跳过 TLS 校验，存在中间人风险，仅用于受信内网',
    'riskNoNewPriv':
        '已启用 no-new-privileges：适合安全基线，但可能影响依赖 sudo/su 或 setuid 的容器镜像',
    'riskUlimits':
        '已配置 default-ulimits（nofile {0}）：容器内文件描述符上限会继承该值，默认继承 dockerd 的限制',
    'riskMetricsLocal':
        '已开启 metrics-addr（{0}）：指标通过 http://{0}/metrics 暴露，建议用防火墙或反向代理限制访问',
    'riskMetricsPublic':
        'metrics-addr 监听了非回环地址（{0}）：Prometheus 指标会暴露到外部网络，建议绑定 127.0.0.1 并限制访问',
    'riskExperimental':
        '已写入 experimental: true：部分 Docker 版本开启 metrics-addr 等特性需要 experimental',
    'notesTitle': '配置说明与安全建议',
    'note1':
        'daemon.json 位于 /etc/docker/daemon.json；修改后需要重启 docker 服务生效（live-restore 可减少容器中断，但不能替代配置变更后的重启）。',
    'note2':
        'log-driver 为 json-file 或 local 时支持 max-size 与 max-file，强烈建议配置日志轮转避免磁盘被容器日志写满。',
    'note3':
        'data-root 修改后 Docker 不会自动迁移旧数据目录，需要停止 Docker 后同步原有镜像与容器数据；storage-driver 切换通常只影响新建容器与镜像。',
    'note4':
        'bip / fixed-cidr 控制默认 docker0 网桥与容器地址段，default-address-pools 控制 docker network create 自动分配的子网；请避开内网、K8s Pod/Service 与 VPC 已使用网段。',
    'note5':
        'registry-mirrors 仅加速 Docker Hub 拉取，不会代理私有仓库；insecure-registries 会允许 HTTP 或跳过 TLS 校验，存在中间人风险，仅用于受信内网。',
    'note6':
        'systemd drop-in（如 /etc/systemd/system/docker.service.d/*.conf）中的 --data-root、--log-driver、--bip 等参数会覆盖或冲突 daemon.json，修改前请用 grep -R ExecStart 检查。',
    'note7':
        '重启 Docker 前请确认业务可中断，downtime 影响可通过多节点编排、提前迁移或 live-restore 降低；出现异常可用备份恢复 daemon.json 并查看 journalctl -u docker。',
    'copied': '已复制',
  },
  AppLanguage.zhHant: <String, String>{
    'title': 'Docker daemon.json 產生器',
    'desc':
        '視覺化產生 /etc/docker/daemon.json，涵蓋資料目錄、日誌輪替、網路位址池、鏡像來源與安全選項，附校驗與排錯命令',
    'presetTitle': '情境預設',
    'presetProd': '生產推薦',
    'presetProdDesc': 'overlay2 + 日誌輪替 + live-restore',
    'presetLogrotate': '日誌輪替與磁碟保護',
    'presetLogrotateDesc': 'json-file 100m × 5 + live-restore',
    'presetK8s': 'K8s 節點',
    'presetK8sDesc': 'systemd cgroup + 關閉 userland-proxy + 位址池規劃',
    'presetMirror': '鏡像加速與日誌輪替',
    'presetMirrorDesc': 'registry-mirrors + DNS + 日誌輪替',
    'presetSecurity': '安全加固',
    'presetSecurityDesc': 'no-new-privileges + 本地日誌驅動 + 指標連接埠',
    'logTitle': '資料目錄、儲存與日誌',
    'dataRoot': '資料目錄（data-root）',
    'storageDriver': '儲存驅動（storage-driver）',
    'storageDefault': '不指定（預設 overlay2）',
    'storageOverlay2': 'overlay2（推薦）',
    'storageBtrfs': 'btrfs',
    'storageZfs': 'zfs',
    'storageVfs': 'vfs（無 CoW，效能差）',
    'cgroupDriver': 'cgroup 驅動（exec-opts）',
    'cgroupDefault': '不指定',
    'cgroupSystemd': 'systemd（K8s / systemd 主機推薦）',
    'cgroupCgroupfs': 'cgroupfs',
    'logDriver': '日誌驅動（log-driver）',
    'logJsonFile': 'json-file（預設）',
    'logLocal': 'local（推薦，結構化小體積）',
    'logJournald': 'journald（寫入 systemd-journald）',
    'logSyslog': 'syslog（轉發 syslog）',
    'logNone': 'none（捨棄日誌，不建議）',
    'maxSize': '日誌單檔上限（max-size）',
    'maxFile': '日誌保留檔案數（max-file）',
    'liveRestore': 'live-restore（重啟 dockerd 時保持容器執行）',
    'logHint':
        'json-file 與 local 支援 max-size / max-file，可防止容器日誌寫滿磁碟；live-restore 與 Docker Swarm 模式不相容，單機 / Compose 情境更適用。修改 data-root 不會自動遷移既有資料。',
    'netTitle': '網路、位址池與鏡像倉庫',
    'bip': '預設網橋閘道（bip）',
    'fixedCidr': '預設網橋容器網段（fixed-cidr）',
    'poolBase': '預設位址池 base',
    'poolSize': '預設位址池子網大小 size',
    'disableBridge': '停用預設 docker0 網橋（bridge: none）',
    'iptables': 'iptables（預設啟用，關閉會寫入 false）',
    'ipForward': 'ip-forward',
    'ipMasq': 'ip-masq',
    'userlandProxy': 'userland-proxy（關閉後寫入 false）',
    'registryMirrors': '鏡像加速位址 registry-mirrors（每行一個 URL）',
    'insecureRegistries':
        '不安全倉庫 insecure-registries（每行一個 host/IP/CIDR，不含 http://）',
    'dns': 'DNS 伺服器（逗號或空格分隔，可選）',
    'dnsSearch': 'DNS 搜尋網域 dns-search（可選）',
    'netHint':
        '位址池用於自動建立自訂網路（docker network create），可避開公司內網與 K8s Pod/Service 網段；鏡像加速位址需包含 http(s)://，優先使用 HTTPS。',
    'resourceTitle': '資源限制、安全與監控',
    'maxDownloads': '最大並行下載（留空預設）',
    'maxUploads': '最大並行上傳（留空預設）',
    'metricsAddr': 'metrics-addr（Prometheus 指標位址，可選）',
    'noNewPrivileges': '啟用 no-new-privileges（禁止容器內 setuid 提權）',
    'enableUlimits': '設定 default-ulimits（nofile）',
    'experimental': '同時寫入 experimental: true（部分 Docker 版本開啟 metrics 需要）',
    'resourceHint1':
        'no-new-privileges 適合安全基線，但可能影響依賴 sudo/su 或 setuid 的容器鏡像；default-ulimits 可提高容器內檔案描述符上限（預設繼承 dockerd 的限制）。',
    'resourceHint2':
        '設定 metrics-addr 後，Docker 會在該位址暴露 Prometheus 指標（如 http://127.0.0.1:9323/metrics）；建議繫結 127.0.0.1 並透過防火牆或反向代理限制存取。',
    'resourceHint3':
        '關閉 userland-proxy 可減少 docker-proxy 行程、提升連接埠轉送效能，但要求 iptables 開啟；兩者同時關閉會導致 -p 連接埠發布失效。',
    'errorsTitle': '參數有誤',
    'errDataRootEmpty': '資料目錄（data-root）不能為空',
    'errDataRootAbs': '資料目錄（data-root）必須是絕對路徑（以 / 開頭）',
    'errDataRootSpace': '資料目錄（data-root）不能包含空白字元',
    'errMaxSize': '日誌單檔上限 max-size 格式無效，範例：100m 或 1g',
    'errMaxFile': '日誌保留檔案數 max-file 必須為正整數',
    'errBridgeBip': '已停用預設網橋（bridge: none），不能再設定 bip 與 fixed-cidr',
    'errBip': '預設網橋閘道（bip）格式無效，範例：172.17.0.1/16',
    'errFixedCidr': '預設網橋容器網段（fixed-cidr）格式無效，範例：172.17.0.0/16',
    'errFixedInBip': 'fixed-cidr 必須包含在 bip 指定的網段內',
    'errPoolBase': '預設位址池 base 格式無效，範例：10.20.0.0/16',
    'errPoolSizeEmpty': '填寫預設位址池 base 後需同時填寫子網大小 size（16~32）',
    'errPoolSizeRange': '預設位址池子網大小 size 必須為 16 到 32 之間的整數',
    'errPoolSizeSmall': '預設位址池 size 不能小於 base 的前綴長度',
    'errPoolOverlapBip': '預設位址池與預設網橋 bip 網段重疊，請更換位址池',
    'errPoolBaseEmpty': '填寫預設位址池 size 前需先填寫 base 網段',
    'errMirror': '鏡像加速位址必須以 http:// 或 https:// 開頭',
    'errInsecure': '不安全倉庫格式無效（僅填 host、IP 或 CIDR，不要帶 http://）',
    'errDns': 'DNS 伺服器格式無效（逗號或空格分隔的 IPv4 位址）',
    'errDnsSearch': 'DNS 搜尋網域格式無效（逗號或空格分隔的網域）',
    'errDownloads': '最大並行下載必須為正整數',
    'errUploads': '最大並行上傳必須為正整數',
    'errMetrics': 'metrics-addr 格式無效，範例：127.0.0.1:9323',
    'errUlimitEmpty': 'default-ulimits 的值不能為空，格式為 Soft:Hard（如 65535:65535）',
    'errUlimitFormat': 'default-ulimits 格式無效，範例：65535:65535',
    'errUlimitOrder': 'default-ulimits 的 Soft 不能大於 Hard',
    'okTitle': '設定校驗通過',
    'okText':
        '設定校驗通過：資料目錄、日誌輪替、網路位址池、DNS、資源限制與指標位址等檢查均正常。部署前請確認 systemd drop-in 中沒有與 daemon.json 衝突的啟動參數。',
    'resultTitle': '產生結果',
    'tabJson': 'daemon.json',
    'tabDeploy': '部署步驟',
    'tabCheck': '校驗與排查',
    'copyConfig': '複製設定',
    'copyCommands': '複製命令',
    'saveTo': '儲存到 /etc/docker/daemon.json',
    'jsonHint':
        '請將 JSON 儲存到 /etc/docker/daemon.json，確保檔案是合法 JSON 且沒有 systemd drop-in 衝突參數；重啟 Docker 可能影響執行中的容器，建議在可中斷視窗操作並準備回滾備份。',
    'riskTitle': '風險與建議',
    'riskLevel': '風險等級',
    'riskHigh': '高',
    'riskMedium': '中',
    'riskLow': '低',
    'noRisk': '未發現明顯風險。仍建議遵循最小權限原則，修改設定前備份並在可中斷視窗重啟 Docker。',
    'riskDataRoot':
        '修改了資料目錄 data-root（{0}）：Docker 不會自動遷移舊資料目錄，需停止服務後同步原有鏡像與容器資料，並確認新目錄空間充足',
    'riskVfs': '使用 vfs 儲存驅動：無寫時複製（CoW），效能與磁碟佔用表現差，僅建議用於測試環境',
    'riskCgroupfs':
        '明確指定 cgroupfs：K8s / systemd 主機建議使用 native.cgroupdriver=systemd，與 kubelet 保持一致',
    'riskLogNone': '日誌驅動 none 會捨棄全部容器日誌，不建議用於生產環境',
    'riskLogDriver': '目前日誌驅動 {0} 不寫入本地檔案，max-size 與 max-file 不會寫入設定',
    'riskLogRotation': '未完整設定日誌輪替（max-size 與 max-file）：容器日誌可能寫滿磁碟，建議兩者同時設定',
    'riskLiveRestore':
        '已啟用 live-restore：重啟 dockerd 時可保持容器執行，但與 Docker Swarm 模式不相容，單機 / Compose 情境更適用',
    'riskDisableBridge': '停用了預設 docker0 網橋（bridge: none）：未指定自訂網路的容器將無法使用預設網橋',
    'riskNoIptablesProxy':
        '同時關閉 iptables 與 userland-proxy：容器 -p 連接埠發布將失效，只能依賴 host 網路或外部轉送',
    'riskNoIptables': '關閉 iptables：Docker 不再管理防火牆規則，連接埠發布與容器網路隔離需自行維護',
    'riskNoProxy':
        '關閉 userland-proxy：減少 docker-proxy 行程並提升連接埠轉送效能，依賴 iptables 開啟',
    'riskNoIpForward': '關閉 ip-forward：容器存取外部網路與連接埠轉送可能失效',
    'riskNoIpMasq': '關閉 ip-masq：容器存取外部位址時不做來源位址轉換，需自行設定 SNAT',
    'riskHttpMirror': '鏡像加速位址使用 http:// 明文：存在被中繼竄改的風險，優先使用 HTTPS 位址',
    'riskInsecure':
        '設定了 insecure-registries：允許 HTTP 或跳過 TLS 校驗，存在中間人風險，僅用於受信內網',
    'riskNoNewPriv':
        '已啟用 no-new-privileges：適合安全基線，但可能影響依賴 sudo/su 或 setuid 的容器鏡像',
    'riskUlimits':
        '已設定 default-ulimits（nofile {0}）：容器內檔案描述符上限會繼承該值，預設繼承 dockerd 的限制',
    'riskMetricsLocal':
        '已開啟 metrics-addr（{0}）：指標透過 http://{0}/metrics 暴露，建議用防火牆或反向代理限制存取',
    'riskMetricsPublic':
        'metrics-addr 監聽了非回環位址（{0}）：Prometheus 指標會暴露到外部網路，建議繫結 127.0.0.1 並限制存取',
    'riskExperimental':
        '已寫入 experimental: true：部分 Docker 版本開啟 metrics-addr 等特性需要 experimental',
    'notesTitle': '設定說明與安全建議',
    'note1':
        'daemon.json 位於 /etc/docker/daemon.json；修改後需要重啟 docker 服務生效（live-restore 可減少容器中斷，但不能取代設定變更後的重啟）。',
    'note2':
        'log-driver 為 json-file 或 local 時支援 max-size 與 max-file，強烈建議設定日誌輪替避免磁碟被容器日誌寫滿。',
    'note3':
        'data-root 修改後 Docker 不會自動遷移舊資料目錄，需要停止 Docker 後同步原有鏡像與容器資料；storage-driver 切換通常只影響新建容器與鏡像。',
    'note4':
        'bip / fixed-cidr 控制預設 docker0 網橋與容器位址段，default-address-pools 控制 docker network create 自動分配的子網；請避開內網、K8s Pod/Service 與 VPC 已使用網段。',
    'note5':
        'registry-mirrors 僅加速 Docker Hub 拉取，不會代理私有倉庫；insecure-registries 會允許 HTTP 或跳過 TLS 校驗，存在中間人風險，僅用於受信內網。',
    'note6':
        'systemd drop-in（如 /etc/systemd/system/docker.service.d/*.conf）中的 --data-root、--log-driver、--bip 等參數會覆蓋或衝突 daemon.json，修改前請用 grep -R ExecStart 檢查。',
    'note7':
        '重啟 Docker 前請確認業務可中斷，downtime 影響可透過多節點編排、提前遷移或 live-restore 降低；出現異常可用備份還原 daemon.json 並查看 journalctl -u docker。',
    'copied': '已複製',
  },
  AppLanguage.en: <String, String>{
    'title': 'Docker daemon.json generator',
    'desc':
        'Visually build /etc/docker/daemon.json covering data-root, log rotation, address pools, registry mirrors and security options, with validation and troubleshooting commands',
    'presetTitle': 'Presets',
    'presetProd': 'Production recommended',
    'presetProdDesc': 'overlay2 + log rotation + live-restore',
    'presetLogrotate': 'Log rotation & disk protection',
    'presetLogrotateDesc': 'json-file 100m × 5 + live-restore',
    'presetK8s': 'K8s node',
    'presetK8sDesc': 'systemd cgroup + userland-proxy off + address pool',
    'presetMirror': 'Registry mirror & log rotation',
    'presetMirrorDesc': 'registry-mirrors + DNS + log rotation',
    'presetSecurity': 'Security hardening',
    'presetSecurityDesc': 'no-new-privileges + local log driver + metrics port',
    'logTitle': 'Data root, storage & logging',
    'dataRoot': 'Data root (data-root)',
    'storageDriver': 'Storage driver (storage-driver)',
    'storageDefault': 'Unset (defaults to overlay2)',
    'storageOverlay2': 'overlay2 (recommended)',
    'storageBtrfs': 'btrfs',
    'storageZfs': 'zfs',
    'storageVfs': 'vfs (no CoW, poor performance)',
    'cgroupDriver': 'cgroup driver (exec-opts)',
    'cgroupDefault': 'Unset',
    'cgroupSystemd': 'systemd (recommended for K8s / systemd hosts)',
    'cgroupCgroupfs': 'cgroupfs',
    'logDriver': 'Log driver (log-driver)',
    'logJsonFile': 'json-file (default)',
    'logLocal': 'local (recommended, compact structured logs)',
    'logJournald': 'journald (to systemd-journald)',
    'logSyslog': 'syslog (forward to syslog)',
    'logNone': 'none (discard logs, not recommended)',
    'maxSize': 'Max log file size (max-size)',
    'maxFile': 'Log files to keep (max-file)',
    'liveRestore': 'live-restore (keep containers running on dockerd restart)',
    'logHint':
        'json-file and local support max-size / max-file to avoid logs filling the disk; live-restore is incompatible with Docker Swarm and suits standalone / Compose. Changing data-root does not migrate existing data automatically.',
    'netTitle': 'Network, address pools & registries',
    'bip': 'Default bridge gateway (bip)',
    'fixedCidr': 'Default bridge container subnet (fixed-cidr)',
    'poolBase': 'Default address pool base',
    'poolSize': 'Default address pool subnet size',
    'disableBridge': 'Disable default docker0 bridge (bridge: none)',
    'iptables': 'iptables (enabled by default, writes false when off)',
    'ipForward': 'ip-forward',
    'ipMasq': 'ip-masq',
    'userlandProxy': 'userland-proxy (writes false when off)',
    'registryMirrors': 'Registry mirrors (one URL per line)',
    'insecureRegistries':
        'Insecure registries (one host/IP/CIDR per line, no http://)',
    'dns': 'DNS servers (comma or space separated, optional)',
    'dnsSearch': 'DNS search domains (optional)',
    'netHint':
        'Address pools are used when creating custom networks (docker network create) and should avoid corporate, K8s Pod/Service and VPC subnets; mirrors need http(s):// and HTTPS is preferred.',
    'resourceTitle': 'Resource limits, security & metrics',
    'maxDownloads': 'Max concurrent downloads (blank = default)',
    'maxUploads': 'Max concurrent uploads (blank = default)',
    'metricsAddr': 'metrics-addr (Prometheus metrics address, optional)',
    'noNewPrivileges': 'Enable no-new-privileges (block setuid escalation)',
    'enableUlimits': 'Configure default-ulimits (nofile)',
    'experimental':
        'Also write experimental: true (needed for metrics on some Docker versions)',
    'resourceHint1':
        'no-new-privileges fits security baselines but may break images that rely on sudo/su or setuid; default-ulimits raises container fd limits (otherwise inherited from dockerd).',
    'resourceHint2':
        'With metrics-addr set, Docker exposes Prometheus metrics at http://<addr>/metrics (e.g. 127.0.0.1:9323); bind 127.0.0.1 and restrict access via firewall or reverse proxy.',
    'resourceHint3':
        'Disabling userland-proxy reduces docker-proxy processes and improves forwarding performance, but requires iptables; turning both off breaks -p port publishing.',
    'errorsTitle': 'Invalid parameters',
    'errDataRootEmpty': 'Data root (data-root) is required',
    'errDataRootAbs': 'Data root (data-root) must be absolute (start with /)',
    'errDataRootSpace': 'Data root (data-root) must not contain whitespace',
    'errMaxSize': 'Invalid max-size; examples: 100m or 1g',
    'errMaxFile': 'max-file must be a positive integer',
    'errBridgeBip': 'With bridge: none you cannot configure bip or fixed-cidr',
    'errBip': 'Invalid bip; example: 172.17.0.1/16',
    'errFixedCidr': 'Invalid fixed-cidr; example: 172.17.0.0/16',
    'errFixedInBip': 'fixed-cidr must be contained in the bip subnet',
    'errPoolBase': 'Invalid address pool base; example: 10.20.0.0/16',
    'errPoolSizeEmpty':
        'Set subnet size (16~32) when address pool base is provided',
    'errPoolSizeRange':
        'Address pool size must be an integer between 16 and 32',
    'errPoolSizeSmall': 'Address pool size cannot be smaller than base prefix',
    'errPoolOverlapBip':
        'Address pool overlaps with bip subnet; choose another pool',
    'errPoolBaseEmpty': 'Set base subnet before setting address pool size',
    'errMirror': 'Registry mirror must start with http:// or https://',
    'errInsecure':
        'Invalid insecure registry (host, IP or CIDR only, no http://)',
    'errDns': 'Invalid DNS server (comma or space separated IPv4 addresses)',
    'errDnsSearch':
        'Invalid DNS search domain (comma or space separated domains)',
    'errDownloads': 'max-concurrent-downloads must be a positive integer',
    'errUploads': 'max-concurrent-uploads must be a positive integer',
    'errMetrics': 'Invalid metrics-addr; example: 127.0.0.1:9323',
    'errUlimitEmpty':
        'default-ulimits value is required in Soft:Hard form (e.g. 65535:65535)',
    'errUlimitFormat': 'Invalid default-ulimits format; example: 65535:65535',
    'errUlimitOrder': 'default-ulimits Soft cannot exceed Hard',
    'okTitle': 'Validation passed',
    'okText':
        'Validation passed: data root, log rotation, address pools, DNS, resource limits and metrics address look good. Before deploying, check systemd drop-ins for conflicting startup flags.',
    'resultTitle': 'Generated output',
    'tabJson': 'daemon.json',
    'tabDeploy': 'Deploy steps',
    'tabCheck': 'Verify & troubleshoot',
    'copyConfig': 'Copy config',
    'copyCommands': 'Copy commands',
    'saveTo': 'Save to /etc/docker/daemon.json',
    'jsonHint':
        'Save the JSON to /etc/docker/daemon.json, ensure it is valid JSON with no conflicting systemd drop-ins; restarting Docker affects running containers, so use a maintenance window and keep a rollback backup.',
    'riskTitle': 'Risks & recommendations',
    'riskLevel': 'Risk level',
    'riskHigh': 'High',
    'riskMedium': 'Medium',
    'riskLow': 'Low',
    'noRisk':
        'No obvious risks found. Still follow least privilege, back up before changes and restart Docker in a maintenance window.',
    'riskDataRoot':
        'data-root changed ({0}): Docker will not migrate old data automatically; stop the service and sync images/containers, and ensure space on the new path',
    'riskVfs':
        'Using vfs storage driver: no copy-on-write, poor performance and disk usage; only for testing',
    'riskCgroupfs':
        'Explicit cgroupfs: on K8s / systemd hosts use native.cgroupdriver=systemd to match kubelet',
    'riskLogNone':
        'Log driver none discards all container logs; not recommended in production',
    'riskLogDriver':
        'Log driver {0} does not write local files, so max-size and max-file are not written',
    'riskLogRotation':
        'Incomplete log rotation (max-size and max-file): container logs may fill the disk; set both',
    'riskLiveRestore':
        'live-restore enabled: containers survive dockerd restarts but it is incompatible with Docker Swarm; suits standalone / Compose',
    'riskDisableBridge':
        'Default docker0 bridge disabled (bridge: none): containers without a custom network cannot use it',
    'riskNoIptablesProxy':
        'Both iptables and userland-proxy disabled: -p port publishing breaks; only host network or external forwarding works',
    'riskNoIptables':
        'iptables disabled: Docker stops managing firewall rules; maintain port publishing and isolation yourself',
    'riskNoProxy':
        'userland-proxy disabled: fewer docker-proxy processes and faster forwarding, requires iptables enabled',
    'riskNoIpForward':
        'ip-forward disabled: container outbound access and port forwarding may break',
    'riskNoIpMasq':
        'ip-masq disabled: no source NAT for container outbound traffic; configure SNAT yourself',
    'riskHttpMirror':
        'Registry mirror uses plain http://; prefer HTTPS to avoid tampering',
    'riskInsecure':
        'insecure-registries configured: allows HTTP or skips TLS verification with MITM risk; restrict to trusted networks',
    'riskNoNewPriv':
        'no-new-privileges enabled: good security baseline but may affect images using sudo/su or setuid',
    'riskUlimits':
        'default-ulimits configured (nofile {0}): container fd limits inherit this value instead of dockerd limits',
    'riskMetricsLocal':
        'metrics-addr enabled ({0}): metrics exposed at http://{0}/metrics; restrict with firewall or reverse proxy',
    'riskMetricsPublic':
        'metrics-addr listens on a non-loopback address ({0}): Prometheus metrics are exposed externally; bind 127.0.0.1 and restrict access',
    'riskExperimental':
        'experimental: true written: some Docker versions need it for metrics-addr and similar features',
    'notesTitle': 'Config notes & security tips',
    'note1':
        'daemon.json lives at /etc/docker/daemon.json and needs a docker service restart (live-restore reduces interruption but does not replace restart).',
    'note2':
        'json-file and local drivers support max-size and max-file; configure log rotation to prevent container logs filling the disk.',
    'note3':
        'Changing data-root does not migrate old data; stop Docker and sync images/containers. Switching storage-driver usually only affects new containers and images.',
    'note4':
        'bip / fixed-cidr control the default docker0 bridge and container subnet; default-address-pools controls docker network create subnets; avoid corporate, K8s Pod/Service and VPC ranges.',
    'note5':
        'registry-mirrors only accelerate Docker Hub pulls and do not proxy private registries; insecure-registries allows HTTP or skips TLS and should be limited to trusted networks.',
    'note6':
        'systemd drop-ins (/etc/systemd/system/docker.service.d/*.conf) with --data-root, --log-driver or --bip override or conflict with daemon.json; check with grep -R ExecStart.',
    'note7':
        'Confirm workloads can be interrupted before restarting Docker; reduce downtime with multi-node orchestration, migration or live-restore; on failure restore the backup and check journalctl -u docker.',
    'copied': 'Copied',
  },
};
