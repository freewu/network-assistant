/// 防火墙规则生成：按默认策略、SSH 限速与放行规则生成 iptables
/// 或 nftables 脚本。
library;

enum FirewallBackend { iptables, nftables }

enum DefaultPolicy { drop, accept }

extension DefaultPolicyLabel on DefaultPolicy {
  String get value => this == DefaultPolicy.drop ? 'DROP' : 'ACCEPT';
}

enum RuleProtocol { tcp, udp, both, icmp, all }

extension RuleProtocolLabel on RuleProtocol {
  String get labelKey => switch (this) {
    RuleProtocol.tcp => 'protoTcp',
    RuleProtocol.udp => 'protoUdp',
    RuleProtocol.both => 'protoBoth',
    RuleProtocol.icmp => 'protoIcmp',
    RuleProtocol.all => 'protoAll',
  };
}

enum RiskLevel { high, medium, low }

class AllowRule {
  const AllowRule({
    required this.id,
    this.port = '',
    this.protocol = RuleProtocol.tcp,
    this.source = '',
    this.note = '',
  });

  final String id;
  final String port;
  final RuleProtocol protocol;
  final String source;
  final String note;

  AllowRule copyWith({
    String? port,
    RuleProtocol? protocol,
    String? source,
    String? note,
  }) => AllowRule(
    id: id,
    port: port ?? this.port,
    protocol: protocol ?? this.protocol,
    source: source ?? this.source,
    note: note ?? this.note,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'port': port,
    'protocol': protocol.name,
    'source': source,
    'note': note,
  };

  static AllowRule? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    if (id is! String || id.isEmpty) return null;
    final protoName = raw['protocol'];
    RuleProtocol proto = RuleProtocol.tcp;
    for (final p in RuleProtocol.values) {
      if (p.name == protoName) proto = p;
    }
    return AllowRule(
      id: id,
      port: raw['port'] is String ? raw['port'] as String : '',
      protocol: proto,
      source: raw['source'] is String ? raw['source'] as String : '',
      note: raw['note'] is String ? raw['note'] as String : '',
    );
  }
}

class FirewallConfig {
  const FirewallConfig({
    this.backend = FirewallBackend.iptables,
    this.defaultPolicy = DefaultPolicy.drop,
    this.sshPort = '22',
    this.sshRateLimit = true,
    this.sshRatePerMinute = 10,
    this.allowIcmp = true,
    this.logDropped = true,
    this.loopback = true,
    this.established = true,
    this.rules = const [
      AllowRule(id: 'rule-http', port: '80', note: 'HTTP'),
      AllowRule(id: 'rule-https', port: '443', note: 'HTTPS'),
    ],
  });

  final FirewallBackend backend;
  final DefaultPolicy defaultPolicy;
  final String sshPort;
  final bool sshRateLimit;
  final double sshRatePerMinute;
  final bool allowIcmp;
  final bool logDropped;
  final bool loopback;
  final bool established;
  final List<AllowRule> rules;

  FirewallConfig copyWith({
    FirewallBackend? backend,
    DefaultPolicy? defaultPolicy,
    String? sshPort,
    bool? sshRateLimit,
    double? sshRatePerMinute,
    bool? allowIcmp,
    bool? logDropped,
    bool? loopback,
    bool? established,
    List<AllowRule>? rules,
  }) => FirewallConfig(
    backend: backend ?? this.backend,
    defaultPolicy: defaultPolicy ?? this.defaultPolicy,
    sshPort: sshPort ?? this.sshPort,
    sshRateLimit: sshRateLimit ?? this.sshRateLimit,
    sshRatePerMinute: sshRatePerMinute ?? this.sshRatePerMinute,
    allowIcmp: allowIcmp ?? this.allowIcmp,
    logDropped: logDropped ?? this.logDropped,
    loopback: loopback ?? this.loopback,
    established: established ?? this.established,
    rules: rules ?? this.rules,
  );
}

const FirewallConfig kDefaultFwConfig = FirewallConfig();

int _ruleSeq = 0;

String nextRuleId() {
  _ruleSeq += 1;
  return 'rule-$_ruleSeq';
}

class FirewallPreset {
  const FirewallPreset({
    required this.key,
    required this.labelKey,
    required this.descKey,
    required this.config,
  });

  final String key;
  final String labelKey;
  final String descKey;
  final FirewallConfig config;
}

const List<FirewallPreset> kFirewallPresets = [
  FirewallPreset(
    key: 'web',
    labelKey: 'presetWeb',
    descKey: 'presetWebDesc',
    config: FirewallConfig(
      defaultPolicy: DefaultPolicy.drop,
      sshPort: '22',
      sshRateLimit: true,
      sshRatePerMinute: 10,
      allowIcmp: true,
      logDropped: true,
      rules: [
        AllowRule(id: 'rule-http', port: '80', note: 'HTTP'),
        AllowRule(id: 'rule-https', port: '443', note: 'HTTPS'),
      ],
    ),
  ),
  FirewallPreset(
    key: 'db',
    labelKey: 'presetDb',
    descKey: 'presetDbDesc',
    config: FirewallConfig(
      defaultPolicy: DefaultPolicy.drop,
      sshPort: '22',
      sshRateLimit: true,
      sshRatePerMinute: 5,
      allowIcmp: false,
      logDropped: true,
      rules: [
        AllowRule(
          id: 'rule-mysql',
          port: '3306',
          source: '10.0.0.0/8',
          note: 'MySQL 仅内网',
        ),
      ],
    ),
  ),
  FirewallPreset(
    key: 'ssh-only',
    labelKey: 'presetSshOnly',
    descKey: 'presetSshOnlyDesc',
    config: FirewallConfig(
      defaultPolicy: DefaultPolicy.drop,
      sshPort: '22',
      sshRateLimit: true,
      sshRatePerMinute: 10,
      allowIcmp: false,
      logDropped: true,
      rules: [],
    ),
  ),
  FirewallPreset(
    key: 'open',
    labelKey: 'presetOpen',
    descKey: 'presetOpenDesc',
    config: FirewallConfig(
      defaultPolicy: DefaultPolicy.accept,
      sshPort: '22',
      sshRateLimit: false,
      sshRatePerMinute: 10,
      allowIcmp: true,
      logDropped: false,
      rules: [],
    ),
  ),
];

class FirewallRisk {
  const FirewallRisk(this.level, this.key, [this.args = const []]);

  final RiskLevel level;
  final String key;
  final List<Object?> args;
}

class FirewallIssue {
  const FirewallIssue(this.key, [this.args = const []]);

  final String key;
  final List<Object?> args;
}

final RegExp _ipv4Re = RegExp(r'^(\d{1,3}\.){3}\d{1,3}(/\d{1,2})?$');
final RegExp _ipv6Re = RegExp(r'^[0-9a-fA-F:]+(/\d{1,3})?$');

({bool valid, List<String> ports}) parsePorts(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return (valid: false, ports: <String>[]);
  if (RegExp(r'[^0-9,\-\s]').hasMatch(text)) {
    return (valid: false, ports: <String>[]);
  }
  final parts = text
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  if (parts.isEmpty) return (valid: false, ports: <String>[]);
  final ports = <String>[];
  for (final p in parts) {
    if (p.contains('-')) {
      final pair = p.split('-');
      if (pair.length != 2 ||
          !RegExp(r'^\d+$').hasMatch(pair[0]) ||
          !RegExp(r'^\d+$').hasMatch(pair[1])) {
        return (valid: false, ports: <String>[]);
      }
      final start = int.parse(pair[0]);
      final end = int.parse(pair[1]);
      if (start < 1 || end > 65535 || start >= end) {
        return (valid: false, ports: <String>[]);
      }
      ports.add('$start-$end');
    } else {
      if (!RegExp(r'^\d+$').hasMatch(p)) {
        return (valid: false, ports: <String>[]);
      }
      final n = int.parse(p);
      if (n < 1 || n > 65535) return (valid: false, ports: <String>[]);
      ports.add('$n');
    }
  }
  return (valid: true, ports: ports);
}

bool isValidSource(String raw) {
  final s = raw.trim();
  if (s.isEmpty || s == 'any') return true;
  if (_ipv4Re.hasMatch(s)) {
    if (s.contains('/')) {
      final pair = s.split('/');
      final bits = int.tryParse(pair[1]) ?? -1;
      if (bits < 0 || bits > 32) return false;
      return pair[0]
          .split('.')
          .every((o) => int.parse(o) >= 0 && int.parse(o) <= 255);
    }
    return s.split('.').every((o) => int.parse(o) >= 0 && int.parse(o) <= 255);
  }
  return _ipv6Re.hasMatch(s) && s.contains(':');
}

List<FirewallIssue> validateFirewall(FirewallConfig cfg) {
  final errors = <FirewallIssue>[];
  final sshText = cfg.sshPort.trim();
  final ssh = int.tryParse(sshText);
  if (!RegExp(r'^\d+$').hasMatch(sshText) ||
      ssh == null ||
      ssh < 1 ||
      ssh > 65535) {
    errors.add(const FirewallIssue('errSshPort'));
  }
  if (cfg.sshRateLimit &&
      (!(cfg.sshRatePerMinute >= 1) || cfg.sshRatePerMinute > 600)) {
    errors.add(const FirewallIssue('errRate'));
  }
  for (var i = 0; i < cfg.rules.length; i++) {
    final r = cfg.rules[i];
    final idx = i + 1;
    if (r.protocol == RuleProtocol.tcp ||
        r.protocol == RuleProtocol.udp ||
        r.protocol == RuleProtocol.both) {
      if (!parsePorts(r.port).valid) {
        errors.add(FirewallIssue('errPort', [idx]));
      }
    }
    if (!isValidSource(r.source)) {
      errors.add(FirewallIssue('errSource', [idx]));
    }
    if (r.note.contains('\n')) {
      errors.add(FirewallIssue('errNote', [idx]));
    }
  }
  return errors;
}

String _normalizedSource(String source) {
  final s = source.trim();
  if (s.isEmpty || s == 'any') return '';
  return s;
}

String _withPorts(List<String> ports, bool tcp) {
  if (ports.length == 1) {
    final p = ports.first;
    if (tcp) {
      return p.contains('-')
          ? '--dport ${p.replaceFirst('-', ':')}'
          : '--dport $p';
    }
    return '--dport ${p.replaceFirst('-', ':')}';
  }
  final joined = ports.map((p) => p.replaceFirst('-', ':')).join(',');
  return '-m multiport --dports $joined';
}

String buildFirewallScript(FirewallConfig cfg) {
  if (cfg.backend == FirewallBackend.nftables) return _buildNftables(cfg);
  return _buildIptables(cfg);
}

String _buildIptables(FirewallConfig cfg) {
  final lines = <String>[];
  final sshTrim = cfg.sshPort.trim();
  final ssh = sshTrim.isEmpty ? '22' : sshTrim;
  final policy = cfg.defaultPolicy.value;
  final rate = _fmtRate(cfg);
  lines.add('#!/usr/bin/env bash');
  lines.add('set -euo pipefail');
  lines.add('# iptables 防火墙规则（请用 sudo 执行）');
  lines.add(
    '# 默认策略: $policy · SSH 端口: $ssh${cfg.sshRateLimit ? '（限速 $rate 次/分钟）' : ''}',
  );
  lines.add('# 注意: 执行前确保当前会话可通过控制台访问，避免误断 SSH');
  lines.add('');
  lines.add('# 清空现有规则');
  lines.add('iptables -F');
  lines.add('iptables -X');
  lines.add('iptables -Z');
  lines.add('');
  lines.add('# 默认策略');
  lines.add('iptables -P INPUT $policy');
  lines.add('iptables -P FORWARD DROP');
  lines.add('iptables -P OUTPUT ACCEPT');
  lines.add('');
  if (cfg.loopback) {
    lines.add('# 放行回环流量');
    lines.add('iptables -A INPUT -i lo -j ACCEPT');
    lines.add('');
  }
  if (cfg.established) {
    lines.add('# 放行已建立连接');
    lines.add(
      'iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT',
    );
    lines.add('');
  }
  lines.add('# SSH');
  if (cfg.sshRateLimit) {
    lines.add('# SSH 防爆破: 单 IP 每 60 秒最多 $rate 次新连接');
    lines.add(
      'iptables -A INPUT -p tcp --dport $ssh -m conntrack --ctstate NEW -m recent --set --name SSH',
    );
    lines.add(
      'iptables -A INPUT -p tcp --dport $ssh -m conntrack --ctstate NEW -m recent --update --seconds 60 --hitcount $rate --name SSH -j DROP',
    );
  }
  lines.add('iptables -A INPUT -p tcp --dport $ssh -j ACCEPT');
  lines.add('');
  if (cfg.allowIcmp) {
    lines.add('# 允许 ICMP（ping）');
    lines.add('iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT');
    lines.add('');
  }
  if (cfg.rules.isNotEmpty) {
    lines.add('# 放行规则');
    for (final r in cfg.rules) {
      final note = r.note.trim().replaceAll('\n', ' ');
      if (note.isNotEmpty) lines.add('# $note');
      final src = _normalizedSource(r.source);
      final srcFlag = src.isNotEmpty ? '-s $src ' : '';
      if (r.protocol == RuleProtocol.icmp) {
        lines.add('iptables -A INPUT $srcFlag-p icmp -j ACCEPT');
        continue;
      }
      if (r.protocol == RuleProtocol.all) {
        lines.add('iptables -A INPUT $srcFlag-j ACCEPT');
        continue;
      }
      final parsed = parsePorts(r.port);
      final ports = parsed.valid ? parsed.ports : <String>[];
      if (r.protocol == RuleProtocol.tcp || r.protocol == RuleProtocol.both) {
        lines.add(
          'iptables -A INPUT $srcFlag-p tcp ${_withPorts(ports, true)} -j ACCEPT',
        );
      }
      if (r.protocol == RuleProtocol.udp || r.protocol == RuleProtocol.both) {
        lines.add(
          'iptables -A INPUT $srcFlag-p udp ${_withPorts(ports, false)} -j ACCEPT',
        );
      }
    }
    lines.add('');
  }
  if (cfg.defaultPolicy == DefaultPolicy.drop) {
    lines.add('# 默认拒绝（可选记录被丢弃的包）');
    if (cfg.logDropped) {
      lines.add(
        'iptables -A INPUT -j LOG --log-prefix "IPT-DROP: " --log-level 4',
      );
    }
    lines.add('iptables -A INPUT -j DROP');
    lines.add('');
  } else {
    lines.add('# 默认策略为 ACCEPT: 未匹配流量将被放行，不做丢弃处理');
    lines.add('');
  }
  lines.add('# 查看生效规则');
  lines.add('iptables -L -n -v --line-numbers');
  return lines.join('\n');
}

String _fmtRate(FirewallConfig cfg) => _fmtNum(cfg.sshRatePerMinute);

String _fmtNum(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : '$v';

String _nftPorts(List<String> ports) {
  if (ports.length == 1) return ports.first;
  return '{ ${ports.join(', ')} }';
}

String _buildNftables(FirewallConfig cfg) {
  final lines = <String>[];
  final sshTrim = cfg.sshPort.trim();
  final ssh = sshTrim.isEmpty ? '22' : sshTrim;
  final policy = cfg.defaultPolicy == DefaultPolicy.drop ? 'drop' : 'accept';
  final rate = _fmtRate(cfg);
  lines.add('#!/usr/sbin/nft -f');
  lines.add('# nftables 防火墙规则（请用 sudo nft -f ruleset.nft 加载）');
  lines.add(
    '# 默认策略: ${cfg.defaultPolicy.value} · SSH 端口: $ssh${cfg.sshRateLimit ? '（限速 $rate 次/分钟）' : ''}',
  );
  lines.add('# 注意: 加载前先确认当前会话有控制台兜底，避免误断 SSH');
  lines.add('');
  lines.add('flush ruleset');
  lines.add('');
  lines.add('table inet filter {');
  lines.add('  chain input {');
  lines.add('    type filter hook input priority 0; policy $policy;');
  if (cfg.loopback) lines.add('    iif "lo" accept');
  if (cfg.established) lines.add('    ct state established,related accept');
  if (cfg.sshRateLimit) {
    lines.add('    # SSH 防爆破: 单 IP 每分钟新连接超过 $rate 次则丢弃');
    lines.add(
      '    tcp dport $ssh ct state new meter ssh_ratelimit { ip saddr limit rate over $rate/minute } drop',
    );
  }
  lines.add('    tcp dport $ssh accept');
  if (cfg.allowIcmp) {
    lines.add('    # 允许 ICMP（ping）');
    lines.add('    ip protocol icmp accept');
    lines.add('    ip6 nexthdr icmpv6 accept');
  }
  if (cfg.rules.isNotEmpty) {
    lines.add('    # 放行规则');
    for (final r in cfg.rules) {
      final note = r.note.trim().replaceAll('\n', ' ');
      if (note.isNotEmpty) lines.add('    # $note');
      final src = _normalizedSource(r.source);
      final srcPref = src.isNotEmpty ? 'ip saddr $src ' : '';
      if (r.protocol == RuleProtocol.icmp) {
        lines.add('    ${srcPref}ip protocol icmp accept');
        continue;
      }
      if (r.protocol == RuleProtocol.all) {
        lines.add('    ${srcPref}accept');
        continue;
      }
      final parsed = parsePorts(r.port);
      final ports = parsed.valid ? parsed.ports : <String>[];
      if (r.protocol == RuleProtocol.tcp || r.protocol == RuleProtocol.both) {
        lines.add('    ${srcPref}tcp dport ${_nftPorts(ports)} accept');
      }
      if (r.protocol == RuleProtocol.udp || r.protocol == RuleProtocol.both) {
        lines.add('    ${srcPref}udp dport ${_nftPorts(ports)} accept');
      }
    }
  }
  if (cfg.defaultPolicy == DefaultPolicy.drop) {
    if (cfg.logDropped) {
      lines.add('    # 记录并丢弃未匹配流量');
      lines.add('    counter log prefix "NFT-DROP: " drop');
    }
  } else {
    lines.add('    # 默认策略为 ACCEPT: 未匹配流量将被放行');
  }
  lines.add('  }');
  lines.add('');
  lines.add('  chain forward {');
  lines.add('    type filter hook forward priority 0; policy drop;');
  lines.add('  }');
  lines.add('');
  lines.add('  chain output {');
  lines.add('    type filter hook output priority 0; policy accept;');
  lines.add('  }');
  lines.add('}');
  return lines.join('\n');
}

String buildPersistenceCommands(FirewallBackend backend) {
  if (backend == FirewallBackend.nftables) {
    return [
      '# 1. 语法检查（不会立即生效）',
      'sudo nft -c -f ruleset.nft',
      '# 2. 备份当前规则并加载',
      'sudo nft list ruleset | sudo tee /etc/nftables.conf.bak > /dev/null',
      'sudo nft -f ruleset.nft',
      'sudo nft list ruleset',
      '# 3. 写入开机持久化',
      'sudo cp ruleset.nft /etc/nftables.conf',
      'sudo systemctl enable --now nftables',
    ].join('\n');
  }
  return [
    '# 1. 备份当前规则',
    'sudo iptables-save | sudo tee /root/iptables.rules.bak > /dev/null',
    '# 2. 执行规则脚本（先确保不会断开当前 SSH）',
    'sudo bash firewall.sh',
    '# 3. 查看生效规则',
    'sudo iptables -L -n -v --line-numbers',
    '# 4. 持久化（按发行版选择其一）',
    '# Debian/Ubuntu: sudo apt-get install -y iptables-persistent && sudo netfilter-persistent save',
    '# RHEL/CentOS:   sudo dnf install -y iptables-services && sudo service iptables save',
    '# 通用导出:      sudo iptables-save | sudo tee /etc/iptables/rules.v4',
  ].join('\n');
}

List<FirewallRisk> checkFirewallRisks(FirewallConfig cfg) {
  final risks = <FirewallRisk>[];
  if (cfg.defaultPolicy == DefaultPolicy.accept) {
    risks.add(const FirewallRisk(RiskLevel.high, 'riskAccept'));
  }
  if (!cfg.sshRateLimit) {
    risks.add(const FirewallRisk(RiskLevel.medium, 'riskNoRateLimit'));
  }
  if (cfg.sshRateLimit && cfg.sshRatePerMinute > 30) {
    risks.add(const FirewallRisk(RiskLevel.low, 'riskLooseRate'));
  }
  if (cfg.defaultPolicy == DefaultPolicy.drop && !cfg.logDropped) {
    risks.add(const FirewallRisk(RiskLevel.low, 'riskNoLog'));
  }
  if (!cfg.loopback) {
    risks.add(const FirewallRisk(RiskLevel.medium, 'riskNoLoopback'));
  }
  if (!cfg.established) {
    risks.add(const FirewallRisk(RiskLevel.medium, 'riskNoEstablished'));
  }
  for (final r in cfg.rules) {
    final src = _normalizedSource(r.source);
    final openToAll = src.isEmpty || src == '0.0.0.0/0' || src == '::/0';
    if (openToAll && r.protocol == RuleProtocol.all) {
      final label = r.note.isNotEmpty
          ? r.note
          : r.port.isNotEmpty
          ? r.port
          : '';
      risks.add(FirewallRisk(RiskLevel.high, 'riskOpenAll', [label]));
    } else if (openToAll && (r.port == '22' || r.port == cfg.sshPort.trim())) {
      risks.add(const FirewallRisk(RiskLevel.low, 'riskSshOpen'));
    } else if (openToAll &&
        r.protocol == RuleProtocol.tcp &&
        r.port.contains('3306')) {
      risks.add(const FirewallRisk(RiskLevel.medium, 'riskDbOpen'));
    }
  }
  if (cfg.rules.isEmpty) {
    risks.add(const FirewallRisk(RiskLevel.low, 'riskNoRules'));
  }
  if (cfg.defaultPolicy == DefaultPolicy.drop && !cfg.allowIcmp) {
    risks.add(const FirewallRisk(RiskLevel.low, 'riskNoIcmp'));
  }
  return risks;
}

RiskLevel overallFirewallRisk(List<FirewallRisk> risks) {
  if (risks.any((r) => r.level == RiskLevel.high)) return RiskLevel.high;
  if (risks.any((r) => r.level == RiskLevel.medium)) return RiskLevel.medium;
  return RiskLevel.low;
}
