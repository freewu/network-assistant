/// ss / netstat 输出解析：识别多种输出格式，统计监听端口 / 状态 / 进程，
/// 标记暴露风险并生成排查命令。
library;

enum SsOutputFormat { empty, ss, netstat, windows, unknown }

enum SsRiskLevel { high, medium, low }

class SsProcess {
  const SsProcess({required this.name, this.pid, this.fd});

  final String name;
  final int? pid;
  final int? fd;
}

class SsConnection {
  const SsConnection({
    required this.line,
    required this.format,
    required this.proto,
    required this.state,
    required this.recvQ,
    required this.sendQ,
    required this.localAddress,
    required this.localPort,
    required this.localRaw,
    required this.remoteAddress,
    required this.remotePort,
    required this.remoteRaw,
    required this.process,
    required this.pid,
    required this.pidList,
    required this.processes,
    required this.raw,
  });

  final int line;
  final SsOutputFormat format;
  final String proto;
  final String state;
  final int recvQ;
  final int sendQ;
  final String localAddress;
  final int? localPort;
  final String localRaw;
  final String remoteAddress;
  final int? remotePort;
  final String remoteRaw;
  final String process;
  final int? pid;
  final List<int> pidList;
  final List<SsProcess> processes;
  final String raw;
}

class SsParseResult {
  const SsParseResult({
    required this.format,
    required this.connections,
    required this.totalLines,
    required this.skippedLines,
  });

  final SsOutputFormat format;
  final List<SsConnection> connections;
  final int totalLines;
  final int skippedLines;
}

class SsStats {
  const SsStats({
    required this.total,
    required this.listenPorts,
    required this.established,
    required this.uniqueProcesses,
    required this.udpCount,
    required this.missingProcess,
    required this.stateCounts,
  });

  final int total;
  final int listenPorts;
  final int established;
  final int uniqueProcesses;
  final int udpCount;
  final int missingProcess;
  final Map<String, int> stateCounts;
}

class SsRisk {
  const SsRisk(this.level, this.key, [this.args = const <Object?>[]]);

  final SsRiskLevel level;
  final String key;
  final List<Object?> args;
}

class SsPreset {
  const SsPreset({
    required this.key,
    required this.labelKey,
    required this.input,
  });

  final String key;
  final String labelKey;
  final String input;
}

const String kSsSample = '''
Netid State      Recv-Q Send-Q Local Address:Port Peer Address:Port Process
tcp   LISTEN     0      128    0.0.0.0:22         0.0.0.0:*         users:(("sshd",pid=1234,fd=3))
tcp   LISTEN     0      511    0.0.0.0:80         0.0.0.0:*         users:(("nginx",pid=2045,fd=6),("nginx",pid=2046,fd=6))
tcp   LISTEN     0      511    0.0.0.0:443        0.0.0.0:*         users:(("nginx",pid=2045,fd=7),("nginx",pid=2046,fd=7))
tcp   LISTEN     0      128    127.0.0.1:3306     0.0.0.0:*         users:(("mysqld",pid=3100,fd=20))
tcp   LISTEN     1      511    0.0.0.0:6379       0.0.0.0:*         users:(("redis-server",pid=3300,fd=6))
tcp   LISTEN     0      4096   0.0.0.0:2375       0.0.0.0:*         users:(("dockerd",pid=2900,fd=8))
tcp   ESTAB      0      0      10.0.0.5:22        10.0.0.9:52344    users:(("sshd",pid=4100,fd=4))
tcp   ESTAB      131072 0      10.0.0.5:80        10.0.0.9:53120    users:(("nginx",pid=2045,fd=10))
tcp   CLOSE-WAIT 1      0      10.0.0.5:80        10.0.0.7:51002    users:(("nginx",pid=2046,fd=11))
tcp   CLOSE-WAIT 1      0      10.0.0.5:443       10.0.0.7:51003    users:(("nginx",pid=2046,fd=12))
tcp   TIME-WAIT  0      0      10.0.0.5:80        10.0.0.8:49876    users:(("nginx",pid=2045,fd=13))
udp   UNCONN     0      0      0.0.0.0:53         0.0.0.0:*         users:(("systemd-resolve",pid=901,fd=14))
''';

const String kNetstatSample = '''
Active Internet connections (only servers)
Proto Recv-Q Send-Q Local Address           Foreign Address         State       PID/Program name
tcp        0      0 0.0.0.0:22              0.0.0.0:*               LISTEN      1234/sshd
tcp        0      0 127.0.0.1:3306          0.0.0.0:*               LISTEN      3100/mysqld
tcp        0      0 0.0.0.0:6379            0.0.0.0:*               LISTEN      3300/redis-server
tcp        0      0 0.0.0.0:80              0.0.0.0:*               LISTEN      2045/nginx
tcp        0      0 10.0.0.5:22             10.0.0.9:52344          ESTABLISHED 4100/sshd
tcp        0      0 10.0.0.5:80             10.0.0.7:51002          CLOSE_WAIT  2046/nginx: worker process
udp        0      0 0.0.0.0:53              0.0.0.0:*                           901/systemd-resolve
udp        0      0 0.0.0.0:5353            0.0.0.0:*                           700/avahi-daemon: running [web01.local]
''';

const List<SsPreset> kSsPresets = <SsPreset>[
  SsPreset(key: 'ss', labelKey: 'presetSs', input: kSsSample),
  SsPreset(key: 'netstat', labelKey: 'presetNetstat', input: kNetstatSample),
];

const Map<int, String> kSsSensitivePorts = <int, String>{
  1433: 'SQL Server',
  1521: 'Oracle',
  2181: 'ZooKeeper',
  2375: 'Docker API',
  2376: 'Docker API (TLS)',
  2379: 'etcd',
  3306: 'MySQL',
  5432: 'PostgreSQL',
  5672: 'RabbitMQ',
  6379: 'Redis',
  6443: 'Kubernetes API',
  9042: 'Cassandra',
  9200: 'Elasticsearch',
  9300: 'Elasticsearch',
  11211: 'Memcached',
  27017: 'MongoDB',
  27018: 'MongoDB',
};

const int kSsTimeWaitWarn = 10;
const int kSsQueueBacklogWarn = 65536;

const Map<String, String> _stateMap = <String, String>{
  'LISTEN': 'LISTEN',
  'LISTENING': 'LISTEN',
  'ESTAB': 'ESTABLISHED',
  'ESTABLISHED': 'ESTABLISHED',
  'TIME-WAIT': 'TIME-WAIT',
  'TIME_WAIT': 'TIME-WAIT',
  'CLOSE-WAIT': 'CLOSE-WAIT',
  'CLOSE_WAIT': 'CLOSE-WAIT',
  'FIN-WAIT-1': 'FIN-WAIT-1',
  'FIN_WAIT1': 'FIN-WAIT-1',
  'FIN-WAIT-2': 'FIN-WAIT-2',
  'FIN_WAIT2': 'FIN-WAIT-2',
  'SYN-SENT': 'SYN-SENT',
  'SYN_SENT': 'SYN-SENT',
  'SYN-RECV': 'SYN-RECV',
  'SYN_RECV': 'SYN-RECV',
  'LAST-ACK': 'LAST-ACK',
  'LAST_ACK': 'LAST-ACK',
  'CLOSING': 'CLOSING',
  'UNCONN': 'UNCONN',
};

const Set<String> _protoSet = <String>{
  'tcp',
  'udp',
  'tcp6',
  'udp6',
  'raw',
  'raw6',
  'sctp',
};

String normalizeSsState(String raw) {
  final key = raw.trim().toUpperCase();
  return _stateMap[key] ?? key;
}

({String address, int? port, String raw}) parseSsAddress(String raw) {
  final s = raw.trim();
  final idx = s.lastIndexOf(':');
  if (idx < 0) {
    return (address: s.replaceAll(RegExp(r'^\[|\]$'), ''), port: null, raw: s);
  }
  var address = s.substring(0, idx);
  final portStr = s.substring(idx + 1);
  if (address.startsWith('[') && address.endsWith(']')) {
    address = address.substring(1, address.length - 1);
  }
  address = address.replaceFirst(RegExp(r'%.*$'), '');
  final port = RegExp(r'^\d+$').hasMatch(portStr) ? int.parse(portStr) : null;
  return (address: address, port: port, raw: s);
}

bool isSsWildcardAddress(String addr) =>
    addr == '0.0.0.0' || addr == '::' || addr == '*' || addr == '';

List<SsProcess> _parseSsProcesses(String seg) {
  final out = <SsProcess>[];
  final re = RegExp(r'"([^"]+)",pid=(\d+)(?:,fd=(\d+))?');
  for (final m in re.allMatches(seg)) {
    out.add(
      SsProcess(
        name: m.group(1)!,
        pid: m.group(2) != null ? int.parse(m.group(2)!) : null,
        fd: m.group(3) != null ? int.parse(m.group(3)!) : null,
      ),
    );
  }
  return out;
}

List<SsProcess> _parsePidProgram(String text) {
  final t = text.trim();
  if (t.isEmpty) return [];
  final m = RegExp(r'^(\d+|-)\/(.*)$').firstMatch(t);
  if (m == null) {
    if (RegExp(r'^\d+$').hasMatch(t)) {
      return [SsProcess(name: '', pid: int.parse(t))];
    }
    return [];
  }
  return [
    SsProcess(
      name: m.group(2)!.trim(),
      pid: m.group(1) == '-' ? null : int.parse(m.group(1)!),
    ),
  ];
}

bool _isHeaderLine(String trimmed) {
  if (trimmed.startsWith('#')) return true;
  if (RegExp(
    r'^(Netid|Proto|Active\s|Socket\b|State\s+Recv-Q)',
    caseSensitive: false,
  ).hasMatch(trimmed)) {
    return true;
  }
  if (RegExp(
    r'^Proto\s+Local Address',
    caseSensitive: false,
  ).hasMatch(trimmed)) {
    return true;
  }
  return false;
}

SsConnection _makeConn(
  SsOutputFormat format,
  int line,
  String raw, {
  required String proto,
  required String state,
  required int recvQ,
  required int sendQ,
  required String local,
  required String remote,
  required List<SsProcess> processes,
}) {
  final l = parseSsAddress(local);
  final r = parseSsAddress(remote);
  final pidList = [
    for (final p in processes)
      if (p.pid != null) p.pid!,
  ];
  return SsConnection(
    line: line,
    format: format,
    proto: proto,
    state: state,
    recvQ: recvQ,
    sendQ: sendQ,
    localAddress: l.address,
    localPort: l.port,
    localRaw: l.raw,
    remoteAddress: r.address,
    remotePort: r.port,
    remoteRaw: r.raw,
    process: processes.isNotEmpty ? processes.first.name : '',
    pid: processes.isNotEmpty ? processes.first.pid : null,
    pidList: pidList,
    processes: processes,
    raw: raw,
  );
}

({SsOutputFormat format, SsConnection conn})? parseSsLine(
  String raw, {
  int lineNo = 0,
}) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  final tokens = trimmed.split(RegExp(r'\s+'));
  if (tokens.length < 4) return null;

  if (RegExp(r'^(TCP|UDP|TCPV6|UDPV6)$').hasMatch(tokens[0]) &&
      tokens[1].contains(':')) {
    final proto = tokens[0].toLowerCase().startsWith('udp') ? 'udp' : 'tcp';
    final local = tokens[1];
    final remote = tokens[2];
    var state = '';
    String? pidToken;
    if (tokens.length >= 5) {
      state = normalizeSsState(tokens[3]);
      pidToken = tokens[4];
    } else if (tokens.length == 4) {
      pidToken = tokens[3];
      state = proto == 'udp' ? 'UNCONN' : '';
    }
    final process = RegExp(r'^\d+$').hasMatch(pidToken ?? '')
        ? SsProcess(name: '', pid: int.parse(pidToken!))
        : null;
    final conn = _makeConn(
      SsOutputFormat.windows,
      lineNo,
      raw,
      proto: proto,
      state: state.isEmpty && proto == 'udp' ? 'UNCONN' : state,
      recvQ: 0,
      sendQ: 0,
      local: local,
      remote: remote,
      processes: process != null ? [process] : const [],
    );
    return (format: SsOutputFormat.windows, conn: conn);
  }

  final first = tokens[0].toLowerCase();
  if (_protoSet.contains(first)) {
    if (RegExp(r'^\d+$').hasMatch(tokens[1])) {
      return _parseNetstatLine(raw, lineNo);
    }
    return _parseSsLineInternal(raw, trimmed, tokens, lineNo);
  }

  if (RegExp(r'^[A-Z][A-Z0-9-]*$').hasMatch(tokens[0]) &&
      RegExp(r'^\d+$').hasMatch(tokens[1])) {
    return _parseSsLineInternal(raw, trimmed, tokens, lineNo);
  }
  return null;
}

({SsOutputFormat format, SsConnection conn})? _parseSsLineInternal(
  String raw,
  String trimmed,
  List<String> tokens,
  int lineNo,
) {
  var segment = '';
  var prefix = trimmed;
  final usersIdx = trimmed.indexOf('users:(');
  if (usersIdx >= 0) {
    prefix = trimmed.substring(0, usersIdx).trim();
    segment = trimmed.substring(usersIdx);
  }
  final parts = prefix.split(RegExp(r'\s+'));
  var proto = '';
  var offset = 0;
  if (_protoSet.contains(parts[0].toLowerCase())) {
    proto = parts[0].toLowerCase();
    offset = 1;
  }
  if (parts.length < offset + 5) return null;
  final stateRaw = parts[offset];
  final recv = parts[offset + 1];
  final send = parts[offset + 2];
  final local = parts[offset + 3];
  final remote = parts[offset + 4];
  if (!RegExp(r'^\d+$').hasMatch(recv) || !RegExp(r'^\d+$').hasMatch(send)) {
    return null;
  }
  final state = normalizeSsState(stateRaw);
  if (state.isEmpty) return null;
  if (proto.isEmpty) proto = state == 'UNCONN' ? 'udp' : 'tcp';
  final processes = _parseSsProcesses(segment);
  final conn = _makeConn(
    SsOutputFormat.ss,
    lineNo,
    raw,
    proto: proto,
    state: state,
    recvQ: int.parse(recv),
    sendQ: int.parse(send),
    local: local,
    remote: remote,
    processes: processes,
  );
  return (format: SsOutputFormat.ss, conn: conn);
}

const Set<String> _netstatStates = <String>{
  'LISTEN',
  'ESTABLISHED',
  'TIME_WAIT',
  'TIME-WAIT',
  'CLOSE_WAIT',
  'CLOSE-WAIT',
  'FIN_WAIT1',
  'FIN_WAIT2',
  'SYN_SENT',
  'SYN_RECV',
  'LAST_ACK',
  'CLOSING',
  'UNCONN',
};

({SsOutputFormat format, SsConnection conn})? _parseNetstatLine(
  String raw,
  int lineNo,
) {
  final tokens = raw.trim().split(RegExp(r'\s+'));
  if (tokens.length < 6) return null;
  final proto = tokens[0].toLowerCase();
  final recv = tokens[1];
  final send = tokens[2];
  final local = tokens[3];
  final remote = tokens[4];
  if (!RegExp(r'^\d+$').hasMatch(recv) || !RegExp(r'^\d+$').hasMatch(send)) {
    return null;
  }
  var state = '';
  var tail = tokens.sublist(5).join(' ');
  final maybeState = tokens[5].toUpperCase();
  if (_netstatStates.contains(maybeState)) {
    state = normalizeSsState(maybeState);
    tail = tokens.sublist(6).join(' ');
  } else if (proto.startsWith('udp')) {
    state = 'UNCONN';
  }
  final processes = _parsePidProgram(tail);
  final conn = _makeConn(
    SsOutputFormat.netstat,
    lineNo,
    raw,
    proto: proto,
    state: state,
    recvQ: int.parse(recv),
    sendQ: int.parse(send),
    local: local,
    remote: remote,
    processes: processes,
  );
  return (format: SsOutputFormat.netstat, conn: conn);
}

SsParseResult parseSsOutput(String text) {
  final lines = text.replaceAll(RegExp(r'\r\n?'), '\n').split('\n');
  final connections = <SsConnection>[];
  var totalLines = 0;
  var skippedLines = 0;
  final counts = <String, int>{'ss': 0, 'netstat': 0, 'windows': 0};
  for (var i = 0; i < lines.length; i++) {
    final raw = lines[i];
    final trimmed = raw.trim();
    if (trimmed.isEmpty) continue;
    totalLines++;
    if (_isHeaderLine(trimmed)) continue;
    final parsed = parseSsLine(raw, lineNo: i + 1);
    if (parsed == null) {
      skippedLines++;
      continue;
    }
    connections.add(parsed.conn);
    final k = switch (parsed.format) {
      SsOutputFormat.ss => 'ss',
      SsOutputFormat.netstat => 'netstat',
      SsOutputFormat.windows => 'windows',
      _ => 'ss',
    };
    counts[k] = (counts[k] ?? 0) + 1;
  }
  var format = SsOutputFormat.empty;
  if (totalLines > 0) {
    final w = counts['windows'] ?? 0;
    final s = counts['ss'] ?? 0;
    final n = counts['netstat'] ?? 0;
    if (connections.isEmpty) {
      format = SsOutputFormat.unknown;
    } else if (w >= s && w >= n && w > 0) {
      format = SsOutputFormat.windows;
    } else if (s >= n) {
      format = SsOutputFormat.ss;
    } else {
      format = SsOutputFormat.netstat;
    }
  }
  return SsParseResult(
    format: format,
    connections: connections,
    totalLines: totalLines,
    skippedLines: skippedLines,
  );
}

SsStats computeSsStats(List<SsConnection> connections) {
  final stateCounts = <String, int>{};
  final listenPorts = <String>{};
  final processes = <String>{};
  var established = 0;
  var udpCount = 0;
  var missingProcess = 0;
  for (final c in connections) {
    final state = c.state.isEmpty ? 'UNKNOWN' : c.state;
    stateCounts[state] = (stateCounts[state] ?? 0) + 1;
    if (c.state == 'LISTEN') {
      listenPorts.add(c.localPort != null ? '${c.localPort}' : c.localRaw);
    }
    if (c.state == 'ESTABLISHED') established++;
    if (c.proto.startsWith('udp')) udpCount++;
    if (c.pid == null) missingProcess++;
    if (c.pid != null) {
      processes.add('pid:${c.pid}');
    } else if (c.process.isNotEmpty) {
      processes.add('name:${c.process}');
    }
  }
  return SsStats(
    total: connections.length,
    listenPorts: listenPorts.length,
    established: established,
    uniqueProcesses: processes.length,
    udpCount: udpCount,
    missingProcess: missingProcess,
    stateCounts: stateCounts,
  );
}

List<SsConnection> findSsExposed(List<SsConnection> connections) =>
    connections.where((c) {
      if (c.localPort == null) return false;
      if (!kSsSensitivePorts.containsKey(c.localPort)) return false;
      if (!isSsWildcardAddress(c.localAddress)) return false;
      return c.state == 'LISTEN' || c.proto.startsWith('udp');
    }).toList();

List<SsRisk> analyzeSsRisks(List<SsConnection> connections, [SsStats? stats]) {
  final st = stats ?? computeSsStats(connections);
  final risks = <SsRisk>[];
  final seenExposed = <String>{};
  for (final c in findSsExposed(connections)) {
    final key = '${c.localAddress}:${c.localPort}';
    if (seenExposed.contains(key)) continue;
    seenExposed.add(key);
    final service = kSsSensitivePorts[c.localPort]!;
    risks.add(
      SsRisk(SsRiskLevel.high, 'riskExposed', [
        c.localPort!,
        service,
        c.localAddress,
      ]),
    );
  }
  final listenBacklog = connections
      .where((c) => c.state == 'LISTEN' && c.recvQ > 0)
      .toList();
  if (listenBacklog.isNotEmpty) {
    final ports = <int>{
      for (final c in listenBacklog)
        if (c.localPort != null) c.localPort!,
    };
    risks.add(
      SsRisk(SsRiskLevel.medium, 'riskBacklog', [
        listenBacklog.length,
        ports.isEmpty ? '-' : ports.join(', '),
      ]),
    );
  }
  final closeWait = connections.where((c) => c.state == 'CLOSE-WAIT').length;
  if (closeWait > 0) {
    risks.add(SsRisk(SsRiskLevel.medium, 'riskCloseWait', [closeWait]));
  }
  final timeWait = connections.where((c) => c.state == 'TIME-WAIT').length;
  if (timeWait >= kSsTimeWaitWarn) {
    risks.add(SsRisk(SsRiskLevel.medium, 'riskTimeWait', [timeWait]));
  }
  final backlog = connections
      .where(
        (c) =>
            c.state != 'LISTEN' &&
            (c.recvQ >= kSsQueueBacklogWarn || c.sendQ >= kSsQueueBacklogWarn),
      )
      .length;
  if (backlog > 0) {
    risks.add(
      SsRisk(SsRiskLevel.medium, 'riskQueue', [backlog, kSsQueueBacklogWarn]),
    );
  }
  if (st.missingProcess > 0) {
    risks.add(
      SsRisk(SsRiskLevel.low, 'riskMissingProcess', [st.missingProcess]),
    );
  }
  return risks;
}

SsRiskLevel overallSsRisk(List<SsRisk> risks) {
  if (risks.any((r) => r.level == SsRiskLevel.high)) return SsRiskLevel.high;
  if (risks.any((r) => r.level == SsRiskLevel.medium)) {
    return SsRiskLevel.medium;
  }
  return SsRiskLevel.low;
}

List<String> validateSsInput(String text) {
  if (text.trim().isEmpty) return ['errEmpty'];
  final parsed = parseSsOutput(text);
  if (parsed.format == SsOutputFormat.empty) return ['errEmpty'];
  if (parsed.connections.isEmpty) return ['errNoConn'];
  return const [];
}

List<SsConnection> filterSsConnections(
  List<SsConnection> connections,
  String stateFilter,
  String query,
) {
  final q = query.trim().toLowerCase();
  return connections.where((c) {
    if (stateFilter == 'UDP') {
      if (!c.proto.startsWith('udp')) return false;
    } else if (stateFilter != 'ALL' && c.state != stateFilter) {
      return false;
    }
    if (q.isEmpty) return true;
    final hay = [
      c.localAddress,
      c.localPort != null ? '${c.localPort}' : '',
      c.remoteAddress,
      c.remotePort != null ? '${c.remotePort}' : '',
      c.process,
      c.pid != null ? '${c.pid}' : '',
      ...c.pidList.map((p) => '$p'),
    ].join(' ').toLowerCase();
    return hay.contains(q);
  }).toList();
}

String buildSsTsv(List<SsConnection> connections) {
  final header = [
    '协议',
    '状态',
    '本地地址',
    '本地端口',
    '远端地址',
    '远端端口',
    'Recv-Q',
    'Send-Q',
    '进程',
    'PID',
  ];
  final rows = connections.map((c) {
    return [
      c.proto,
      c.state,
      c.localAddress,
      c.localPort != null ? '${c.localPort}' : '*',
      c.remoteAddress,
      c.remotePort != null ? '${c.remotePort}' : '*',
      '${c.recvQ}',
      '${c.sendQ}',
      c.process.isEmpty ? '-' : c.process,
      c.pidList.isNotEmpty ? c.pidList.join(',') : '-',
    ].join('\t');
  });
  return [header.join('\t'), ...rows].join('\n');
}

String buildSsTroubleshootCommands(SsConnection conn) {
  final port = conn.localPort != null ? '${conn.localPort}' : '<端口>';
  final lines = <String>[];
  lines.add('# 1. 按端口与状态过滤（ss）');
  if (conn.state == 'LISTEN') {
    lines.add("ss -lntp 'sport = :$port'");
  } else if (conn.state.isNotEmpty && conn.state != 'UNCONN') {
    lines.add(
      "ss -tanp state ${conn.state.toLowerCase()} '( sport = :$port or dport = :$port )'",
    );
  } else {
    lines.add("ss -tanp '( sport = :$port or dport = :$port )'");
  }
  if (conn.state == 'CLOSE-WAIT') {
    lines.add(
      "ss -tanp state close-wait '( sport = :$port or dport = :$port )'",
    );
  }
  lines.add('# 2. 查哪个进程占用端口（lsof）');
  lines.add('lsof -i :$port -nP');
  if (conn.pid != null) {
    lines.add('# 3. 定位进程与可执行文件（ps 与 /proc）');
    lines.add('ps -fp ${conn.pid}');
    lines.add('ls -l /proc/${conn.pid}/exe');
  } else {
    lines.add('# 3. 输出缺少 PID：请用 sudo 重新采集，或按进程名查找');
  }
  if (conn.process.isNotEmpty) {
    lines.add('# 4. 按进程名查找（pgrep）');
    lines.add("pgrep -a '${conn.process}'");
  }
  lines.add('# 5. 确认异常后再停止进程（先确认业务影响）');
  if (conn.pid != null) {
    lines.add('sudo kill -15 ${conn.pid}');
  } else if (conn.process.isNotEmpty) {
    lines.add("pkill -15 -x '${conn.process}'");
  } else {
    lines.add('# 缺少 PID 与进程名，无法自动生成停止命令');
  }
  return lines.join('\n');
}
