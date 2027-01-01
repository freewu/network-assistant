import '../../../l10n/app_language.dart';
import '../widgets/tool_localization.dart';

/// 「ss / netstat 输出解析」页的文案。
const ToolStrings kSsNetstatParserStrings = <AppLanguage, Map<String, String>>{
  AppLanguage.zhHans: <String, String>{
    'title': 'ss / netstat 输出解析',
    'desc': '粘贴 ss 或 netstat 输出，解析监听端口、连接状态与进程归属，标出暴露风险与异常连接',
    'pasteTitle': '粘贴 ss / netstat 输出',
    'presetSs': 'ss 示例',
    'presetNetstat': 'netstat 示例',
    'clear': '清空',
    'pasteHint':
        '支持 ss -tulnp、ss -antp、netstat -tunlp、netstat -antup 与 Windows netstat -ano；采集时加 -n 保留数字地址与端口。',
    'errorsTitle': '输入有误',
    'errEmpty': '请粘贴 ss 或 netstat 输出',
    'errNoConn': '未识别到有效的连接记录，请确认粘贴的是 ss 或 netstat 输出',
    'overviewTitle': '解析概览',
    'fmtEmpty': '空输入',
    'fmtSs': 'ss 格式',
    'fmtNetstat': 'netstat 格式',
    'fmtWindows': 'Windows netstat 格式',
    'fmtUnknown': '未识别',
    'total': '总连接数',
    'listenPorts': '监听端口数',
    'established': '已建立连接数',
    'uniqueProcesses': '独立进程数',
    'riskLevel': '风险等级',
    'stateDistribution': '状态分布',
    'riskTitle': '风险与问题',
    'noRisk': '未发现明显风险。仍建议结合防火墙、安全组与业务实际判断监听暴露面。',
    'riskHigh': '高',
    'riskMedium': '中',
    'riskLow': '低',
    'riskExposed':
        '端口 {0}（{1}）监听在通配地址 {2}，对全网暴露；建议只绑定 127.0.0.1 或通过防火墙、安全组限制来源',
    'riskBacklog':
        '检测到 {0} 个 LISTEN 连接 Recv-Q 非空（端口 {1}）：accept 队列有积压，请检查对应服务是否阻塞或 worker 不足',
    'riskCloseWait':
        '检测到 {0} 个 CLOSE-WAIT 连接：本端未调用 close()，持续堆积会耗尽文件描述符，请定位进程并修复代码',
    'riskTimeWait':
        '检测到 {0} 个 TIME-WAIT 连接：短连接过多可能耗尽本地端口，建议启用长连接复用或调整 tcp_tw_reuse',
    'riskQueue':
        '检测到 {0} 个连接队列积压（Recv-Q 或 Send-Q ≥ {1} 字节）：应用读取慢或网络拥塞，请结合 ss -ti 排查',
    'riskMissingProcess':
        '有 {0} 条连接缺少进程信息：输出进程名与 PID 需要 root 或 CAP_NET_ADMIN 权限，请用 sudo ss -tulnp 或 sudo netstat -tunlp 重新采集',
    'detailsTitle': '连接明细',
    'copyTsv': '复制 TSV',
    'filterAll': '全部状态',
    'filterUdp': 'UDP（UNCONN）',
    'searchHint': '按端口、IP、进程名、PID 搜索',
    'countFmt': '共 {0} 条连接',
    'skippedFmt': '跳过 {0} 行无法识别的输出',
    'colProto': '协议',
    'colState': '状态',
    'colLocal': '本地地址',
    'colRemote': '远端地址',
    'colProcess': '进程',
    'colPid': 'PID',
    'cmdTitle': '针对性排查命令',
    'copyCmds': '复制命令',
    'selectConn': '当前连接',
    'noConn': '暂无连接记录',
    'cmdHint': '点击上方任意连接行可切换到对应排查命令；停止进程前请先确认业务影响。',
    'notesTitle': '解析说明与安全建议',
    'note1':
        '支持 ss：ss -tulnp、ss -antp、ss -tanp、ss -tunlp，以及不带 Netid 的 -t / -u 输出；IPv4、IPv6（[::]、:::）、通配地址 * 都能解析。',
    'note2':
        '支持 netstat：Linux netstat -tunlp / -antup（Proto、Recv-Q、Send-Q、Local、Foreign、State、PID/Program）与 Windows netstat -ano（Proto、Local、Foreign、State、PID）。',
    'note3':
        'ss 的 Recv-Q 在 LISTEN 状态表示 accept 队列中待处理连接数，在已建立连接上表示接收缓冲中待读字节；Send-Q 在 LISTEN 是 backlog 上限，在已建立连接上是待发送字节。',
    'note4':
        '状态含义：LISTEN 监听中、ESTABLISHED 已建立、TIME-WAIT 等待关闭（短连接常见，过多需关注）、CLOSE-WAIT 本端未调用 close()（持续堆积会耗尽 fd）、UNCONN UDP 未连接。',
    'note5':
        '输出进程名与 PID 需要 root 或 CAP_NET_ADMIN 权限；没有 Process 列时请用 sudo ss -tulnp 或 sudo netstat -tunlp 重新采集。',
    'note6':
        '高危端口提醒只针对“监听在 0.0.0.0 / :: / * 且端口属于数据库、缓存、Docker API 等敏感服务”，请结合防火墙、安全组与业务实际判断。',
    'copied': '已复制',
  },
  AppLanguage.zhHant: <String, String>{
    'title': 'ss / netstat 輸出解析',
    'desc': '貼上 ss 或 netstat 輸出，解析監聽連接埠、連線狀態與行程歸屬，標出暴露風險與異常連線',
    'pasteTitle': '貼上 ss / netstat 輸出',
    'presetSs': 'ss 範例',
    'presetNetstat': 'netstat 範例',
    'clear': '清空',
    'pasteHint':
        '支援 ss -tulnp、ss -antp、netstat -tunlp、netstat -antup 與 Windows netstat -ano；擷取時加 -n 保留數字位址與連接埠。',
    'errorsTitle': '輸入有誤',
    'errEmpty': '請貼上 ss 或 netstat 輸出',
    'errNoConn': '未識別到有效的連線記錄，請確認貼上的是 ss 或 netstat 輸出',
    'overviewTitle': '解析概覽',
    'fmtEmpty': '空輸入',
    'fmtSs': 'ss 格式',
    'fmtNetstat': 'netstat 格式',
    'fmtWindows': 'Windows netstat 格式',
    'fmtUnknown': '未識別',
    'total': '總連線數',
    'listenPorts': '監聽連接埠數',
    'established': '已建立連線數',
    'uniqueProcesses': '獨立行程數',
    'riskLevel': '風險等級',
    'stateDistribution': '狀態分布',
    'riskTitle': '風險與問題',
    'noRisk': '未發現明顯風險。仍建議結合防火牆、安全群組與業務實際判斷監聽暴露面。',
    'riskHigh': '高',
    'riskMedium': '中',
    'riskLow': '低',
    'riskExposed':
        '連接埠 {0}（{1}）監聽在萬用位址 {2}，對全網暴露；建議只繫結 127.0.0.1 或透過防火牆、安全群組限制來源',
    'riskBacklog':
        '偵測到 {0} 個 LISTEN 連線 Recv-Q 非空（連接埠 {1}）：accept 佇列有積壓，請檢查對應服務是否阻塞或 worker 不足',
    'riskCloseWait':
        '偵測到 {0} 個 CLOSE-WAIT 連線：本端未呼叫 close()，持續堆積會耗盡檔案描述符，請定位行程並修復程式碼',
    'riskTimeWait':
        '偵測到 {0} 個 TIME-WAIT 連線：短連線過多可能耗盡本地連接埠，建議啟用長連線複用或調整 tcp_tw_reuse',
    'riskQueue':
        '偵測到 {0} 個連線佇列積壓（Recv-Q 或 Send-Q ≥ {1} 位元組）：應用讀取慢或網路壅塞，請結合 ss -ti 排查',
    'riskMissingProcess':
        '有 {0} 條連線缺少行程資訊：輸出行程名稱與 PID 需要 root 或 CAP_NET_ADMIN 權限，請用 sudo ss -tulnp 或 sudo netstat -tunlp 重新擷取',
    'detailsTitle': '連線明細',
    'copyTsv': '複製 TSV',
    'filterAll': '全部狀態',
    'filterUdp': 'UDP（UNCONN）',
    'searchHint': '按連接埠、IP、行程名稱、PID 搜尋',
    'countFmt': '共 {0} 條連線',
    'skippedFmt': '略過 {0} 行無法識別的輸出',
    'colProto': '協定',
    'colState': '狀態',
    'colLocal': '本地位址',
    'colRemote': '遠端位址',
    'colProcess': '行程',
    'colPid': 'PID',
    'cmdTitle': '針對性排查命令',
    'copyCmds': '複製命令',
    'selectConn': '目前連線',
    'noConn': '暫無連線記錄',
    'cmdHint': '點擊上方任意連線列可切換至對應排查命令；停止行程前請先確認業務影響。',
    'notesTitle': '解析說明與安全建議',
    'note1':
        '支援 ss：ss -tulnp、ss -antp、ss -tanp、ss -tunlp，以及不帶 Netid 的 -t / -u 輸出；IPv4、IPv6（[::]、:::）、萬用位址 * 都能解析。',
    'note2':
        '支援 netstat：Linux netstat -tunlp / -antup（Proto、Recv-Q、Send-Q、Local、Foreign、State、PID/Program）與 Windows netstat -ano（Proto、Local、Foreign、State、PID）。',
    'note3':
        'ss 的 Recv-Q 在 LISTEN 狀態表示 accept 佇列中待處理連線數，在已建立連線上表示接收緩衝中待讀位元組；Send-Q 在 LISTEN 是 backlog 上限，在已建立連線上是待傳送位元組。',
    'note4':
        '狀態含義：LISTEN 監聽中、ESTABLISHED 已建立、TIME-WAIT 等待關閉（短連線常見，過多需關注）、CLOSE-WAIT 本端未呼叫 close()（持續堆積會耗盡 fd）、UNCONN UDP 未連線。',
    'note5':
        '輸出行程名稱與 PID 需要 root 或 CAP_NET_ADMIN 權限；沒有 Process 欄時請用 sudo ss -tulnp 或 sudo netstat -tunlp 重新擷取。',
    'note6':
        '高危連接埠提醒只針對「監聽在 0.0.0.0 / :: / * 且連接埠屬於資料庫、快取、Docker API 等敏感服務」，請結合防火牆、安全群組與業務實際判斷。',
    'copied': '已複製',
  },
  AppLanguage.en: <String, String>{
    'title': 'ss / netstat output parser',
    'desc':
        'Paste ss or netstat output to parse listening ports, connection states and process ownership, highlighting exposure risks and abnormal connections',
    'pasteTitle': 'Paste ss / netstat output',
    'presetSs': 'ss sample',
    'presetNetstat': 'netstat sample',
    'clear': 'Clear',
    'pasteHint':
        'Supports ss -tulnp, ss -antp, netstat -tunlp, netstat -antup and Windows netstat -ano; add -n when capturing to keep numeric addresses and ports.',
    'errorsTitle': 'Invalid input',
    'errEmpty': 'Please paste ss or netstat output',
    'errNoConn':
        'No valid connection records recognized; make sure you pasted ss or netstat output',
    'overviewTitle': 'Parse overview',
    'fmtEmpty': 'Empty input',
    'fmtSs': 'ss format',
    'fmtNetstat': 'netstat format',
    'fmtWindows': 'Windows netstat format',
    'fmtUnknown': 'Unrecognized',
    'total': 'Total connections',
    'listenPorts': 'Listening ports',
    'established': 'Established connections',
    'uniqueProcesses': 'Unique processes',
    'riskLevel': 'Risk level',
    'stateDistribution': 'State distribution',
    'riskTitle': 'Risks & issues',
    'noRisk':
        'No obvious risks found. Still judge listening exposure together with firewalls, security groups and your workload.',
    'riskHigh': 'High',
    'riskMedium': 'Medium',
    'riskLow': 'Low',
    'riskExposed':
        'Port {0} ({1}) listens on wildcard address {2}, exposed to the whole network; bind 127.0.0.1 or restrict sources with firewalls/security groups',
    'riskBacklog':
        '{0} LISTEN connections have non-zero Recv-Q (port {1}): accept queue backlog; check whether the service is blocked or short of workers',
    'riskCloseWait':
        '{0} CLOSE-WAIT connections: the local side did not call close(); accumulation exhausts file descriptors — locate the process and fix the code',
    'riskTimeWait':
        '{0} TIME-WAIT connections: too many short connections may exhaust local ports; enable keep-alive reuse or tune tcp_tw_reuse',
    'riskQueue':
        '{0} connections have queue backlog (Recv-Q or Send-Q >= {1} bytes): slow readers or network congestion; inspect with ss -ti',
    'riskMissingProcess':
        '{0} connections lack process info: showing process names and PIDs requires root or CAP_NET_ADMIN; recapture with sudo ss -tulnp or sudo netstat -tunlp',
    'detailsTitle': 'Connection details',
    'copyTsv': 'Copy TSV',
    'filterAll': 'All states',
    'filterUdp': 'UDP (UNCONN)',
    'searchHint': 'Search by port, IP, process name or PID',
    'countFmt': '{0} connections',
    'skippedFmt': 'Skipped {0} unrecognized lines',
    'colProto': 'Proto',
    'colState': 'State',
    'colLocal': 'Local address',
    'colRemote': 'Remote address',
    'colProcess': 'Process',
    'colPid': 'PID',
    'cmdTitle': 'Troubleshooting commands',
    'copyCmds': 'Copy commands',
    'selectConn': 'Current connection',
    'noConn': 'No connections',
    'cmdHint':
        'Click any row above to switch troubleshooting commands; confirm business impact before stopping a process.',
    'notesTitle': 'Parsing notes & security tips',
    'note1':
        'Supports ss: ss -tulnp, ss -antp, ss -tanp, ss -tunlp, and -t / -u output without Netid; IPv4, IPv6 ([::], :::) and wildcard * are all parsed.',
    'note2':
        'Supports netstat: Linux netstat -tunlp / -antup (Proto, Recv-Q, Send-Q, Local, Foreign, State, PID/Program) and Windows netstat -ano (Proto, Local, Foreign, State, PID).',
    'note3':
        'In ss, Recv-Q on LISTEN is the pending accept queue length, and on established connections is unread bytes in the receive buffer; Send-Q on LISTEN is the backlog limit, and on established connections is unsent bytes.',
    'note4':
        'State meanings: LISTEN listening, ESTABLISHED connected, TIME-WAIT waiting to close (common for short connections; watch for excess), CLOSE-WAIT local side did not call close() (accumulation exhausts fds), UNCONN unconnected UDP.',
    'note5':
        'Showing process names and PIDs requires root or CAP_NET_ADMIN; if there is no Process column, recapture with sudo ss -tulnp or sudo netstat -tunlp.',
    'note6':
        'High-risk port alerts only cover sensitive services (databases, caches, Docker API, etc.) listening on 0.0.0.0 / :: / *; judge together with firewalls, security groups and your workload.',
    'copied': 'Copied',
  },
};
