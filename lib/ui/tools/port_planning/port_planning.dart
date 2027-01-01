/// 端口规划表：解析端口 / 范围，检测冲突与公网暴露风险，
/// 生成 Markdown / CSV 规划表与核对命令。
library;

enum PortProtocol { tcp, udp, both }

enum PortExpose { localhost, internal, public }

class PortRow {
  const PortRow({
    required this.id,
    this.service = '',
    this.protocol = PortProtocol.tcp,
    this.port = '',
    this.node = '*',
    this.expose = PortExpose.internal,
    this.note = '',
  });

  final String id;
  final String service;
  final PortProtocol protocol;
  final String port;
  final String node;
  final PortExpose expose;
  final String note;

  PortRow copyWith({
    String? service,
    PortProtocol? protocol,
    String? port,
    String? node,
    PortExpose? expose,
    String? note,
  }) => PortRow(
    id: id,
    service: service ?? this.service,
    protocol: protocol ?? this.protocol,
    port: port ?? this.port,
    node: node ?? this.node,
    expose: expose ?? this.expose,
    note: note ?? this.note,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'service': service,
    'protocol': protocol.name,
    'port': port,
    'node': node,
    'expose': expose.name,
    'note': note,
  };

  static PortRow fromJson(Map<String, Object?> j) {
    final p = j['protocol'];
    final e = j['expose'];
    return PortRow(
      id: (j['id'] ?? '').toString(),
      service: (j['service'] ?? '').toString(),
      protocol: PortProtocol.values.firstWhere(
        (v) => v.name == p,
        orElse: () => PortProtocol.tcp,
      ),
      port: (j['port'] ?? '').toString(),
      node: (j['node'] ?? '*').toString(),
      expose: PortExpose.values.firstWhere(
        (v) => v.name == e,
        orElse: () => PortExpose.internal,
      ),
      note: (j['note'] ?? '').toString(),
    );
  }
}

class ParsedPort {
  const ParsedPort(this.start, this.end);

  final int start;
  final int end;

  int get count => end - start + 1;
}

class PortIssue {
  final bool isError;
  final String key;
  final List<Object?> args;

  const PortIssue.error(this.key, [this.args = const <Object?>[]])
    : isError = true;

  const PortIssue.warning(this.key, [this.args = const <Object?>[]])
    : isError = false;
}

class PortSummary {
  const PortSummary({
    required this.entries,
    required this.totalPorts,
    required this.publicEntries,
    required this.errorCount,
    required this.warningCount,
  });

  final int entries;
  final int totalPorts;
  final int publicEntries;
  final int errorCount;
  final int warningCount;
}

class PortPreset {
  const PortPreset({
    required this.key,
    required this.labelKey,
    required this.descKey,
    required this.rows,
  });

  final String key;
  final String labelKey;
  final String descKey;
  final List<PortRowSeed> rows;
}

class PortRowSeed {
  const PortRowSeed({
    this.service = '',
    this.protocol = PortProtocol.tcp,
    this.port = '',
    this.node = '*',
    this.expose = PortExpose.internal,
    this.note = '',
  });

  final String service;
  final PortProtocol protocol;
  final String port;
  final String node;
  final PortExpose expose;
  final String note;

  PortRow withId(String id) => PortRow(
    id: id,
    service: service,
    protocol: protocol,
    port: port,
    node: node,
    expose: expose,
    note: note,
  );
}

const int kPortEphemeralStart = 32768;
const int kPortEphemeralEnd = 60999;
const int kPortLargeRange = 1024;
const int kPortPublicLargeRange = 100;

const Map<int, String> kPortHighRisk = <int, String>{
  21: 'FTP',
  23: 'Telnet',
  445: 'SMB',
  2375: 'Docker',
  2379: 'etcd',
  2380: 'etcd',
  3306: 'MySQL',
  3389: 'RDP',
  5432: 'PostgreSQL',
  5672: 'RabbitMQ',
  5900: 'VNC',
  6379: 'Redis',
  6443: 'Kubernetes API',
  9200: 'Elasticsearch',
  9300: 'Elasticsearch',
  10250: 'Kubelet',
  15672: 'RabbitMQ',
  27017: 'MongoDB',
};

const List<PortPreset> kPortPresets = <PortPreset>[
  PortPreset(
    key: 'web',
    labelKey: 'presetWeb',
    descKey: 'presetWebDesc',
    rows: [
      PortRowSeed(
        service: 'Nginx HTTP',
        port: '80',
        expose: PortExpose.public,
        note: '对外 Web 访问，可跳转 HTTPS',
      ),
      PortRowSeed(
        service: 'Nginx HTTPS',
        port: '443',
        expose: PortExpose.public,
        note: '对外 HTTPS 服务',
      ),
      PortRowSeed(
        service: 'SSH',
        port: '22',
        expose: PortExpose.internal,
        note: '运维登录，建议限制堡垒机/办公网',
      ),
      PortRowSeed(
        service: '应用服务',
        port: '8080',
        node: 'app-*',
        expose: PortExpose.internal,
        note: '后端应用监听，由 Nginx 反向代理',
      ),
      PortRowSeed(
        service: '健康检查',
        port: '9000',
        node: 'app-*',
        expose: PortExpose.localhost,
        note: '应用健康检查 / 指标端口',
      ),
    ],
  ),
  PortPreset(
    key: 'database',
    labelKey: 'presetDb',
    descKey: 'presetDbDesc',
    rows: [
      PortRowSeed(
        service: 'MySQL',
        port: '3306',
        node: 'db-*',
        note: '业务数据库，仅允许应用网段访问',
      ),
      PortRowSeed(
        service: 'Redis',
        port: '6379',
        node: 'db-*',
        note: '缓存服务，建议设置密码并绑定内网',
      ),
      PortRowSeed(
        service: 'PostgreSQL',
        port: '5432',
        node: 'db-*',
        note: '业务数据库，按需放开给指定应用',
      ),
      PortRowSeed(
        service: '主机监控指标',
        port: '9100',
        node: 'db-*',
        note: 'node_exporter 指标采集端口',
      ),
      PortRowSeed(
        service: '数据库监控指标',
        port: '9104',
        node: 'db-*',
        note: 'mysqld_exporter 指标采集端口',
      ),
    ],
  ),
  PortPreset(
    key: 'kubernetes',
    labelKey: 'presetK8s',
    descKey: 'presetK8sDesc',
    rows: [
      PortRowSeed(
        service: 'Kubernetes API Server',
        port: '6443',
        node: 'cp-*',
        note: 'kube-apiserver，仅控制面与节点访问',
      ),
      PortRowSeed(
        service: 'etcd 客户端',
        port: '2379',
        node: 'cp-*',
        note: 'etcd 客户端与健康检查端口',
      ),
      PortRowSeed(
        service: 'etcd 对等通信',
        port: '2380',
        node: 'cp-*',
        note: 'etcd 节点间数据同步端口',
      ),
      PortRowSeed(
        service: 'Kubelet API',
        port: '10250',
        node: 'node-*',
        note: 'kubelet API，仅控制面访问',
      ),
      PortRowSeed(
        service: 'NodePort 服务',
        port: '30000-32767',
        node: 'node-*',
        note: 'Kubernetes NodePort 端口范围',
      ),
    ],
  ),
  PortPreset(
    key: 'middleware',
    labelKey: 'presetMw',
    descKey: 'presetMwDesc',
    rows: [
      PortRowSeed(
        service: 'RabbitMQ AMQP',
        port: '5672',
        node: 'mq-*',
        note: 'AMQP 协议端口，供业务应用连接',
      ),
      PortRowSeed(
        service: 'RabbitMQ 管理台',
        port: '15672',
        node: 'mq-*',
        note: '管理界面，建议限制管理网段',
      ),
      PortRowSeed(
        service: 'Kafka Broker',
        port: '9092',
        node: 'kafka-*',
        note: 'Kafka 客户端接入端口',
      ),
      PortRowSeed(
        service: 'ZooKeeper 客户端',
        port: '2181',
        node: 'zk-*',
        note: 'ZooKeeper 客户端端口',
      ),
      PortRowSeed(
        service: 'Elasticsearch HTTP',
        port: '9200',
        node: 'es-*',
        note: 'REST 接口，禁止公网暴露',
      ),
      PortRowSeed(
        service: 'Elasticsearch 传输',
        port: '9300',
        node: 'es-*',
        note: '节点间传输端口',
      ),
    ],
  ),
  PortPreset(
    key: 'monitor',
    labelKey: 'presetMonitor',
    descKey: 'presetMonitorDesc',
    rows: [
      PortRowSeed(
        service: 'Prometheus',
        port: '9090',
        node: 'mon-*',
        note: 'Prometheus 服务与 Web 界面',
      ),
      PortRowSeed(
        service: 'Grafana',
        port: '3000',
        node: 'mon-*',
        note: 'Grafana 可视化面板',
      ),
      PortRowSeed(
        service: 'Loki HTTP',
        port: '3100',
        node: 'mon-*',
        note: 'Loki 日志写入与查询接口',
      ),
      PortRowSeed(
        service: '节点指标采集',
        port: '9100',
        node: 'node-*',
        note: 'node_exporter 主机指标',
      ),
      PortRowSeed(
        service: 'Alertmanager',
        port: '9093',
        node: 'mon-*',
        note: '告警通知与去重',
      ),
    ],
  ),
];

List<PortRow> rowsFromPreset(String key) {
  final preset = kPortPresets.firstWhere(
    (p) => p.key == key,
    orElse: () => kPortPresets.first,
  );
  return [
    for (var i = 0; i < preset.rows.length; i++)
      preset.rows[i].withId('${preset.key}-${i + 1}'),
  ];
}

List<PortRow> get kDefaultPortRows => rowsFromPreset('web');

int _rowSeq = 0;

PortRow createEmptyPortRow() {
  _rowSeq++;
  return PortRow(id: 'custom-$_rowSeq');
}

({ParsedPort? range, String? code}) parsePortRange(String input) {
  final raw = input.replaceAll(RegExp(r'\s+'), '');
  if (raw.isEmpty) return (range: null, code: 'empty');
  final m = RegExp(r'^(\d+)(?:-(\d+))?$').firstMatch(raw);
  if (m == null) return (range: null, code: 'format');
  final start = int.tryParse(m.group(1)!);
  final end = m.group(2) == null ? start : int.tryParse(m.group(2)!);
  if (start == null ||
      end == null ||
      start < 1 ||
      start > 65535 ||
      end < 1 ||
      end > 65535) {
    return (range: null, code: 'range');
  }
  if (start > end) return (range: null, code: 'order');
  return (range: ParsedPort(start, end), code: null);
}

String normalizePortNode(String node) {
  final n = node.trim();
  return n.isEmpty || n == '*' ? '*' : n;
}

List<String> _protocolList(PortProtocol p) =>
    p == PortProtocol.both ? const ['tcp', 'udp'] : [p.name];

String? _protocolOverlapLabel(PortProtocol a, PortProtocol b) {
  final pa = _protocolList(a);
  final pb = _protocolList(b);
  final shared = pa.where(pb.contains).toList();
  if (shared.isEmpty) return null;
  if (shared.length == 2) return 'TCP+UDP';
  return shared.first == 'tcp' ? 'TCP' : 'UDP';
}

bool _patternOverlap(String a, String b) {
  if (a == b) return true;
  RegExp toRe(String p) =>
      RegExp('^${p.split('*').map(RegExp.escape).join('.*')}\$');
  if (a.contains('*') && toRe(a).hasMatch(b)) return true;
  if (b.contains('*') && toRe(b).hasMatch(a)) return true;
  return false;
}

bool portNodesConflict(String a, String b) {
  final na = normalizePortNode(a);
  final nb = normalizePortNode(b);
  if (na == '*' || nb == '*') return true;
  return _patternOverlap(na, nb);
}

bool _rangesOverlap(ParsedPort a, ParsedPort b) =>
    a.start <= b.end && b.start <= a.end;

String _displayService(PortRow row) {
  final s = row.service.trim();
  return s.isEmpty ? '未命名' : s;
}

String _conflictNodeLabel(String a, String b) {
  final na = normalizePortNode(a);
  final nb = normalizePortNode(b);
  if (na == nb) return na;
  if (na == '*') return nb;
  if (nb == '*') return na;
  return '$na / $nb';
}

List<PortIssue> validatePortPlan(List<PortRow> rows) {
  final issues = <PortIssue>[];
  if (rows.isEmpty) {
    issues.add(const PortIssue.error('errNoRows'));
    return issues;
  }
  final parsed = <ParsedPort?>[];
  for (var i = 0; i < rows.length; i++) {
    final row = rows[i];
    final rowNo = i + 1;
    final svc = _displayService(row);
    if (row.service.trim().isEmpty) {
      issues.add(PortIssue.error('errSvc', [rowNo]));
    }
    final res = parsePortRange(row.port);
    parsed.add(res.range);
    if (res.range == null) {
      final key = switch (res.code) {
        'empty' => 'errPortEmpty',
        'format' => 'errPortFormat',
        'range' => 'errPortRange',
        _ => 'errPortOrder',
      };
      issues.add(PortIssue.error(key, [rowNo, svc]));
    }
  }
  for (var i = 0; i < rows.length; i++) {
    final ra = parsed[i];
    if (ra == null) continue;
    for (var j = i + 1; j < rows.length; j++) {
      final rb = parsed[j];
      if (rb == null) continue;
      final a = rows[i];
      final b = rows[j];
      final proto = _protocolOverlapLabel(a.protocol, b.protocol);
      if (proto == null) continue;
      if (!_rangesOverlap(ra, rb)) continue;
      if (!portNodesConflict(a.node, b.node)) continue;
      issues.add(
        PortIssue.error('errConflict', [
          _conflictNodeLabel(a.node, b.node),
          proto,
          a.port.trim(),
          b.port.trim(),
          _displayService(a),
          _displayService(b),
        ]),
      );
    }
  }
  return issues;
}

bool _rangeCovers(ParsedPort range, int start, int end) =>
    range.start <= end && range.end >= start;

List<PortIssue> checkPortWarnings(List<PortRow> rows) {
  final issues = <PortIssue>[];
  final valid = <({PortRow row, ParsedPort range})>[];
  for (final row in rows) {
    final res = parsePortRange(row.port);
    if (res.range != null) valid.add((row: row, range: res.range!));
  }
  String joinList(Iterable<({PortRow row, ParsedPort range})> xs) => xs
      .map((x) => '${_displayService(x.row)}（${x.row.port.trim()}）')
      .join('、');

  final privileged = valid.where((x) => x.range.start <= 1023).toList();
  if (privileged.isNotEmpty) {
    issues.add(PortIssue.warning('warnPrivileged', [joinList(privileged)]));
  }
  final ephemeral = valid
      .where(
        (x) => _rangeCovers(x.range, kPortEphemeralStart, kPortEphemeralEnd),
      )
      .toList();
  if (ephemeral.isNotEmpty) {
    issues.add(PortIssue.warning('warnEphemeral', [joinList(ephemeral)]));
  }
  for (final x in valid) {
    if (x.range.count > kPortLargeRange) {
      issues.add(
        PortIssue.warning('warnLarge', [
          _displayService(x.row),
          x.row.port.trim(),
          x.range.count,
        ]),
      );
    }
  }
  final publicRows = valid.where((x) => x.row.expose == PortExpose.public);
  if (publicRows.isNotEmpty) {
    final risky = <String>[];
    for (final x in publicRows) {
      final hit = <String>[];
      for (final e in kPortHighRisk.entries) {
        if (x.range.start <= e.key && x.range.end >= e.key) {
          hit.add('${e.value}（${e.key}）');
        }
      }
      if (hit.isNotEmpty) {
        risky.add('${_displayService(x.row)}（${hit.join('、')}）');
      }
    }
    if (risky.isNotEmpty) {
      issues.add(PortIssue.warning('warnPublicRisk', [risky.join('；')]));
    }
    final ssh = publicRows
        .where((x) => x.range.start <= 22 && x.range.end >= 22)
        .toList();
    if (ssh.isNotEmpty) {
      issues.add(PortIssue.warning('warnPublicSsh', [joinList(ssh)]));
    }
    for (final x in publicRows) {
      if (x.range.count > kPortPublicLargeRange) {
        issues.add(
          PortIssue.warning('warnPublicLarge', [
            _displayService(x.row),
            x.row.port.trim(),
            x.range.count,
          ]),
        );
      }
    }
  }
  return issues;
}

PortSummary summarizePortPlan(List<PortRow> rows) {
  var totalPorts = 0;
  for (final row in rows) {
    final res = parsePortRange(row.port);
    if (res.range != null) totalPorts += res.range!.count;
  }
  return PortSummary(
    entries: rows.length,
    totalPorts: totalPorts,
    publicEntries: rows.where((r) => r.expose == PortExpose.public).length,
    errorCount: validatePortPlan(rows).length,
    warningCount: checkPortWarnings(rows).length,
  );
}

String _escapeMdCell(String value) =>
    value.replaceAll(RegExp(r'\r?\n'), ' ').replaceAll('|', r'\|').trim();

String _protocolLabel(PortProtocol p) => switch (p) {
  PortProtocol.tcp => 'TCP',
  PortProtocol.udp => 'UDP',
  PortProtocol.both => 'TCP+UDP',
};

String _exposeLabel(PortExpose e, String Function(String) t) => switch (e) {
  PortExpose.localhost => t('exposeLocal'),
  PortExpose.internal => t('exposeInternal'),
  PortExpose.public => t('exposePublic'),
};

String buildPortMarkdown(List<PortRow> rows, String Function(String) t) {
  final lines = <String>[
    '# ${t('mdTitle')}',
    '| ${t('colService')} | ${t('colProtocol')} | ${t('colPort')} | '
        '${t('colNode')} | ${t('colExpose')} | ${t('colNote')} |',
    '| --- | --- | --- | --- | --- | --- |',
  ];
  for (final row in rows) {
    final cells = [
      _escapeMdCell(row.service),
      _protocolLabel(row.protocol),
      _escapeMdCell(row.port),
      normalizePortNode(row.node),
      _exposeLabel(row.expose, t),
      _escapeMdCell(row.note),
    ];
    lines.add('| ${cells.join(' | ')} |');
  }
  return lines.join('\n');
}

String _escapeCsvCell(String value) {
  final v = value.replaceAll(RegExp(r'\r?\n'), ' ');
  if (v.contains(',') || v.contains('"')) {
    return '"${v.replaceAll('"', '""')}"';
  }
  return v;
}

String buildPortCsv(List<PortRow> rows, String Function(String) t) {
  final lines = <String>[
    [
      t('colService'),
      t('colProtocol'),
      t('colPort'),
      t('colNode'),
      t('colExpose'),
      t('colNote'),
    ].map(_escapeCsvCell).join(','),
  ];
  for (final row in rows) {
    lines.add(
      [
        row.service.trim(),
        _protocolLabel(row.protocol),
        row.port.trim(),
        normalizePortNode(row.node),
        _exposeLabel(row.expose, t),
        row.note.trim(),
      ].map(_escapeCsvCell).join(','),
    );
  }
  return lines.join('\n');
}

String buildPortCheckCommands(List<PortRow> rows) {
  final lines = <String>[
    '# 端口核对命令（请在目标主机或可访问目标主机的环境中按最小权限执行）',
    '# 1. 查看实际监听端口（ss）',
    'ss -tulnp',
  ];
  final valid = <({PortRow row, ParsedPort range})>[];
  for (final row in rows) {
    final res = parsePortRange(row.port);
    if (res.range != null) valid.add((row: row, range: res.range!));
  }
  final singlePorts = <String>{
    for (final x in valid)
      if (x.range.start == x.range.end) '${x.range.start}',
  }.toList();
  if (singlePorts.isNotEmpty) {
    lines.add('# 仅过滤规划中涉及的端口');
    lines.add("ss -tulnp | grep -E ':(${singlePorts.join('|')})\\b'");
  }
  lines.add('# 2. 查看指定端口占用进程（lsof / fuser）');
  final seen = <String>{};
  for (final x in valid) {
    final port = x.row.port.trim();
    for (final proto in _protocolList(x.row.protocol)) {
      final cmd = proto == 'tcp'
          ? 'lsof -nP -iTCP:$port -sTCP:LISTEN'
          : 'lsof -nP -iUDP:$port';
      if (seen.add(cmd)) lines.add(cmd);
    }
  }
  if (singlePorts.isNotEmpty) {
    lines.add('fuser -vn tcp ${singlePorts.join(' ')}');
  }
  lines.addAll([
    '# 3. 核对防火墙与安全组放行规则',
    'firewall-cmd --list-all',
    'ufw status verbose',
    'nft list ruleset',
    'iptables -S',
    '# 云服务器需同时核对安全组 / 网络 ACL；Kubernetes 需核对 Service、NodePort、NetworkPolicy 与负载均衡监听',
    '# 4. 外部连通性验证（将 <目标主机> 替换为实际地址）',
  ]);
  for (final p in singlePorts) {
    lines.add('nc -zv <目标主机> $p');
  }
  final nmapPorts = <String>{
    for (final r in rows)
      if (r.port.trim().isNotEmpty) r.port.trim(),
  }.toList();
  if (nmapPorts.isNotEmpty) {
    lines.add('nmap -Pn -p ${nmapPorts.join(',')} <目标主机>');
  }
  return lines.join('\n');
}
