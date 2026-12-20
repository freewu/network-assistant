/// iptables 规则：解析命令 / iptables-save 输出，并生成规则命令与脚本。
///
/// 纯 Dart，不依赖 Flutter。
library;

/// 页签数量：简单配置 / 解析 / 生成。
const int kIptablesRulesTabCount = 3;

/// 可用表。
const List<String> kIptablesTables = [
  'filter',
  'nat',
  'mangle',
  'raw',
  'security',
];

/// 各表内置链。
const Map<String, List<String>> kBuiltinChains = {
  'filter': ['INPUT', 'FORWARD', 'OUTPUT'],
  'nat': ['PREROUTING', 'INPUT', 'OUTPUT', 'POSTROUTING'],
  'mangle': ['PREROUTING', 'INPUT', 'FORWARD', 'OUTPUT', 'POSTROUTING'],
  'raw': ['PREROUTING', 'OUTPUT'],
  'security': ['INPUT', 'FORWARD', 'OUTPUT'],
};

/// 规则操作说明（值, 名称键, 短参数）。
const List<(String, String, String)> kRuleOps = [
  ('A', 'opA', '-A'),
  ('I', 'opI', '-I'),
  ('D', 'opD', '-D'),
  ('P', 'opP', '-P'),
  ('N', 'opN', '-N'),
  ('F', 'opF', '-F'),
  ('X', 'opX', '-X'),
  ('Z', 'opZ', '-Z'),
];

/// 协议列表。
const List<String> kProtocols = [
  'tcp',
  'udp',
  'icmp',
  'icmpv6',
  'sctp',
  'esp',
  'ah',
  'gre',
  'all',
];

/// 连接状态。
const List<String> kConnStates = [
  'NEW',
  'ESTABLISHED',
  'RELATED',
  'INVALID',
  'UNTRACKED',
  'DNAT',
  'SNAT',
];

/// 常用动作。
const List<String> kTargets = [
  'ACCEPT',
  'DROP',
  'REJECT',
  'RETURN',
  'LOG',
  'QUEUE',
  'MASQUERADE',
  'SNAT',
  'DNAT',
  'REDIRECT',
  'MARK',
  'TTL',
  'TOS',
  'NFLOG',
];

/// 需要附加参数的动作 -> 参数键列表（顺序即生成顺序）。
const Map<String, List<String>> kTargetArgOrder = {
  'DNAT': ['toDestination'],
  'SNAT': ['toSource'],
  'REDIRECT': ['toPorts'],
  'MASQUERADE': ['toPorts'],
  'LOG': ['logPrefix', 'logLevel'],
  'REJECT': ['rejectWith'],
  'MARK': ['setMark'],
};

/// 动作参数键 -> 参数名。
const Map<String, String> kTargetArgFlags = {
  'toDestination': '--to-destination',
  'toSource': '--to-source',
  'toPorts': '--to-ports',
  'setMark': '--set-mark',
  'logPrefix': '--log-prefix',
  'logLevel': '--log-level',
  'rejectWith': '--reject-with',
};

/// REJECT 的 `--reject-with` 取值。
const List<String> kRejectWith = [
  'icmp-port-unreachable',
  'icmp-net-unreachable',
  'icmp-host-unreachable',
  'icmp-proto-unreachable',
  'icmp-net-prohibited',
  'icmp-host-prohibited',
  'icmp-admin-prohibited',
  'tcp-reset',
];

/// 日志级别。
const List<String> kLogLevels = ['0', '1', '2', '3', '4', '5', '6', '7'];

/// 解析示例：混用命令形式与 iptables-save 形式。
const String kSampleIptables = '''# 常见 Web 服务器防火墙
*filter
:INPUT DROP [0:0]
:FORWARD DROP [0:0]
:OUTPUT ACCEPT [0:0]
-A INPUT -i lo -j ACCEPT
-A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT
-A INPUT -p tcp --dport 22 -m comment --comment "SSH" -j ACCEPT
-A INPUT -p tcp -m multiport --dports 80,443 -j ACCEPT
-A INPUT -p icmp --icmp-type echo-request -m limit --limit 10/min --limit-burst 20 -j ACCEPT
-A INPUT -s 203.0.113.0/24 -j DROP
COMMIT

# 命令形式
sudo iptables -t nat -A PREROUTING -p tcp --dport 8080 -j REDIRECT --to-ports 80
iptables -t nat -A POSTROUTING -s 10.0.0.0/8 -o eth0 -j MASQUERADE
iptables -I INPUT 1 -s 198.51.100.9 -j DROP
iptables -P FORWARD DROP
''';

/// 简单场景。
const List<(String, String, String)> kSimpleScenes = [
  ('open', 'sceneOpen', 'sceneOpenHint'),
  ('blockIp', 'sceneBlockIp', 'sceneBlockIpHint'),
  ('blockNet', 'sceneBlockNet', 'sceneBlockNetHint'),
  ('forward', 'sceneForward', 'sceneForwardHint'),
];

/// 解析出的一条规则。
class IpRule {
  IpRule({
    required this.index,
    required this.table,
    required this.op,
    this.chain = '',
    this.position,
    this.protocol = '',
    this.source = '',
    this.destination = '',
    this.inIface = '',
    this.outIface = '',
    this.sport = '',
    this.dport = '',
    List<String>? states,
    this.target = '',
    this.policy = '',
    Map<String, String>? args,
    this.comment = '',
    this.limit = '',
    this.limitBurst = '',
    this.icmpType = '',
    List<String>? unknown,
    this.raw = '',
  }) : states = states ?? <String>[],
       args = args ?? <String, String>{},
       unknown = unknown ?? <String>[];

  final int index;
  final String table;
  final String op;
  final String chain;
  final int? position;
  final String protocol;
  final String source;
  final String destination;
  final String inIface;
  final String outIface;
  final String sport;
  final String dport;
  final List<String> states;
  final String target;
  final String policy;
  final Map<String, String> args;
  final String comment;
  final String limit;
  final String limitBurst;
  final String icmpType;
  final List<String> unknown;
  final String raw;
}

/// 解析结果。
class IptablesParseResult {
  IptablesParseResult(this.rules, this.errors);

  final List<IpRule> rules;
  final List<String> errors;
}

/// 拆分参数，支持双引号 / 单引号（如 `--log-prefix "--DROP-- "`）。
List<String> tokenizeIptablesArgs(String line) {
  final out = <String>[];
  var cur = StringBuffer();
  var quote = '';
  var has = false;
  for (var i = 0; i < line.length; i++) {
    final ch = line[i];
    if (quote.isNotEmpty) {
      if (ch == quote) {
        quote = '';
      } else if (ch == r'\' && quote == '"' && i + 1 < line.length) {
        i++;
        cur.write(line[i]);
      } else {
        cur.write(ch);
      }
      continue;
    }
    if (ch == '"' || ch == "'") {
      quote = ch;
      has = true;
      continue;
    }
    if (RegExp(r'\s').hasMatch(ch)) {
      if (has) {
        out.add(cur.toString());
        cur = StringBuffer();
        has = false;
      }
      continue;
    }
    has = true;
    cur.write(ch);
  }
  if (has) out.add(cur.toString());
  return out;
}

const Map<String, String> _longOpts = {
  '--append': '-A',
  '--insert': '-I',
  '--delete': '-D',
  '--policy': '-P',
  '--new-chain': '-N',
  '--flush': '-F',
  '--delete-chain': '-X',
  '--zero': '-Z',
  '--list': '-L',
  '--table': '-t',
  '--protocol': '-p',
  '--source': '-s',
  '--src': '-s',
  '--destination': '-d',
  '--dst': '-d',
  '--in-interface': '-i',
  '--out-interface': '-o',
  '--jump': '-j',
  '--goto': '-g',
  '--match': '-m',
  '--source-port': '--sport',
  '--destination-port': '--dport',
  '--source-ports': '--sports',
  '--destination-ports': '--dports',
  '--state': '--state',
  '--ctstate': '--ctstate',
};

const Map<String, String> _argKeys = {
  '--to-destination': 'toDestination',
  '--to-source': 'toSource',
  '--to-ports': 'toPorts',
  '--set-mark': 'setMark',
  '--log-prefix': 'logPrefix',
  '--log-level': 'logLevel',
  '--reject-with': 'rejectWith',
};

final RegExp _savePolicy = RegExp(r'^:\s*(\S+)\s+(\S+)\s*(\[\d+:\d+\])?$');

/// 解析 iptables 规则文本（可混用命令形式与 iptables-save 形式）。
IptablesParseResult parseIptables(String text) {
  final rules = <IpRule>[];
  final errors = <String>[];
  var table = 'filter';
  final lines = text.split(RegExp(r'\r?\n'));
  for (final rawLine in lines) {
    final line = rawLine.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    if (line.startsWith('*')) {
      final name = line.substring(1).trim();
      table = name.isEmpty ? 'filter' : name;
      continue;
    }
    if (RegExp(r'^COMMIT\b', caseSensitive: false).hasMatch(line)) continue;
    final pol = _savePolicy.firstMatch(line);
    if (pol != null) {
      rules.add(
        IpRule(
          index: rules.length + 1,
          table: table,
          op: 'P',
          chain: pol.group(1)!,
          policy: pol.group(2)!.toUpperCase(),
          raw: line,
        ),
      );
      continue;
    }
    var toks = tokenizeIptablesArgs(line);
    if (toks.isNotEmpty && toks[0] == 'sudo') toks = toks.sublist(1);
    if (toks.isNotEmpty && (toks[0] == 'iptables' || toks[0] == 'ip6tables')) {
      toks = toks.sublist(1);
    } else if (toks.length > 1 &&
        toks[0].contains('iptables') &&
        toks[0].startsWith('/')) {
      toks = toks.sublist(1);
    }
    final partial = _parseTokens(toks, table, line);
    if (partial == null) {
      errors.add(line);
      continue;
    }
    rules.add(partial.withIndex(rules.length + 1));
  }
  return IptablesParseResult(rules, errors);
}

class _PartialRule {
  _PartialRule({required this.table, required this.op, required this.raw});

  String table;
  String op;
  final String raw;
  String chain = '';
  int? position;
  String protocol = '';
  String source = '';
  String destination = '';
  String inIface = '';
  String outIface = '';
  String sport = '';
  String dport = '';
  List<String> states = [];
  String target = '';
  String policy = '';
  Map<String, String> args = {};
  String comment = '';
  String limit = '';
  String limitBurst = '';
  String icmpType = '';
  final List<String> unknown = [];

  IpRule withIndex(int index) => IpRule(
    index: index,
    table: table,
    op: op,
    chain: chain,
    position: position,
    protocol: protocol,
    source: source,
    destination: destination,
    inIface: inIface,
    outIface: outIface,
    sport: sport,
    dport: dport,
    states: states,
    target: target,
    policy: policy,
    args: args,
    comment: comment,
    limit: limit,
    limitBurst: limitBurst,
    icmpType: icmpType,
    unknown: unknown,
    raw: raw,
  );
}

const Set<String> _opTakesChain = {'A', 'I', 'D', 'P', 'N'};
const Set<String> _opOptionalChain = {'F', 'X', 'Z'};

_PartialRule? _parseTokens(List<String> toks, String defaultTable, String raw) {
  if (toks.isEmpty) return null;
  final r = _PartialRule(table: defaultTable, op: 'A', raw: raw);
  var hasOp = false;
  String next(int i) => i + 1 < toks.length ? toks[i + 1] : '';

  for (var i = 0; i < toks.length; i++) {
    final tk = _longOpts[toks[i]] ?? toks[i];
    final val = next(i);
    switch (tk) {
      case '-t':
        r.table = val.isEmpty ? 'filter' : val;
        i++;
      case '-A' || '-I' || '-D' || '-P' || '-N' || '-F' || '-X' || '-Z':
        hasOp = true;
        r.op = tk.substring(1);
        if (_opTakesChain.contains(r.op) &&
            val.isNotEmpty &&
            !val.startsWith('-')) {
          r.chain = val;
          i++;
        } else if (_opOptionalChain.contains(r.op) &&
            val.isNotEmpty &&
            !val.startsWith('-')) {
          r.chain = val;
          i++;
        }
        if (r.op == 'P' && next(i).isNotEmpty && !next(i).startsWith('-')) {
          final pol = next(i).toUpperCase();
          r.policy = pol;
          r.target = pol;
          i++;
        }
        if ((r.op == 'I' || r.op == 'D') &&
            RegExp(r'^\d+$').hasMatch(next(i))) {
          r.position = int.parse(next(i));
          i++;
        }
      case '-p':
        r.protocol = val;
        i++;
      case '-s':
        r.source = val;
        i++;
      case '-d':
        r.destination = val;
        i++;
      case '-i':
        r.inIface = val;
        i++;
      case '-o':
        r.outIface = val;
        i++;
      case '-m':
        if (r.protocol.isEmpty &&
            RegExp(r'^(tcp|udp|sctp|icmp)$').hasMatch(val)) {
          r.protocol = val;
        }
        i++;
      case '-j' || '-g':
        r.target = val;
        i++;
      case '--sport' || '--sports':
        r.sport = val;
        i++;
      case '--dport' || '--dports':
        r.dport = val;
        i++;
      case '--state' || '--ctstate':
        r.states = val.isEmpty
            ? []
            : val
                  .split(',')
                  .map((s) => s.trim())
                  .where((s) => s.isNotEmpty)
                  .toList();
        i++;
      case '--icmp-type':
        r.icmpType = val;
        i++;
      case '--limit':
        r.limit = val;
        i++;
      case '--limit-burst':
        r.limitBurst = val;
        i++;
      case '--comment':
        r.comment = val;
        i++;
      case '!':
        break;
      default:
        final key = _argKeys[tk];
        if (key != null) {
          r.args[key] = val;
          i++;
        } else if (tk.startsWith('-')) {
          r.unknown.add(tk);
        }
    }
  }
  if (!hasOp) return null;
  return r;
}

bool _isIpv4(String v) {
  final m = RegExp(
    r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})(?:\/(\d{1,2}))?$',
  ).firstMatch(v);
  if (m == null) return false;
  for (var i = 1; i <= 4; i++) {
    if (int.parse(m.group(i)!) > 255) return false;
  }
  return m.group(5) == null || int.parse(m.group(5)!) <= 32;
}

bool _isIpv6(String v) =>
    RegExp(r'^[0-9a-fA-F:]+(?:\/\d{1,3})?$').hasMatch(v) && v.contains(':');

bool _isHostname(String v) =>
    RegExp(
      r'^[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?(\.[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?)*$',
    ).hasMatch(v) &&
    RegExp(r'[A-Za-z]').hasMatch(v);

/// 地址是否合法（IPv4 / IPv4 CIDR / IPv6 / 主机名）。
bool isValidIptablesAddress(String v) =>
    v.isEmpty || _isIpv4(v) || _isIpv6(v) || _isHostname(v);

/// 端口是否合法（支持 80 / 80:90 / :80 / 80: / 80,443 列表）。
bool isValidIptablesPort(String v) {
  if (v.isEmpty) return true;
  for (final piece in v.split(',')) {
    final p = piece.trim();
    if (RegExp(r'^\d{1,5}$').hasMatch(p)) {
      final n = int.parse(p);
      if (n < 1 || n > 65535) return false;
      continue;
    }
    final m = RegExp(r'^(\d{1,5})?:(\d{1,5})?$').firstMatch(p);
    if (m == null) return false;
    final lo = m.group(1) == null ? 1 : int.parse(m.group(1)!);
    final hi = m.group(2) == null ? 65535 : int.parse(m.group(2)!);
    if (lo < 1 || hi > 65535 || lo > hi) return false;
  }
  return true;
}

/// 带端口的地址是否合法（1.2.3.4:80 / [::1]:80 / host:80）。
bool isValidIptablesAddressPort(String v) {
  if (v.isEmpty) return true;
  final br = RegExp(r'^\[([^\]]+)\](?::(\d+))?$').firstMatch(v);
  if (br != null) {
    return isValidIptablesAddress(br.group(1)!) &&
        (br.group(2) == null || isValidIptablesPort(br.group(2)!));
  }
  if (_isIpv4(v) || _isIpv6(v)) return true;
  final i = v.lastIndexOf(':');
  if (i > 0 &&
      RegExp(r'^\d+$').hasMatch(v.substring(i + 1)) &&
      isValidIptablesAddress(v.substring(0, i))) {
    return true;
  }
  return isValidIptablesAddress(v);
}

/// 生成配置。
class RuleConfig {
  RuleConfig({
    this.table = 'filter',
    this.op = 'A',
    this.chain = 'INPUT',
    this.position = '1',
    this.protocol = '',
    this.source = '',
    this.destination = '',
    this.inIface = '',
    this.outIface = '',
    this.sport = '',
    this.dport = '',
    List<String>? states,
    this.target = 'ACCEPT',
    Map<String, String>? args,
    this.limit = '',
    this.limitBurst = '',
    this.icmpType = '',
    this.comment = '',
    this.extra = '',
  }) : states = states ?? <String>[],
       args = args ?? <String, String>{};

  final String table;
  final String op;
  final String chain;
  final String position;
  final String protocol;
  final String source;
  final String destination;
  final String inIface;
  final String outIface;
  final String sport;
  final String dport;
  final List<String> states;
  final String target;
  final Map<String, String> args;
  final String limit;
  final String limitBurst;
  final String icmpType;
  final String comment;
  final String extra;
}

/// 由解析结果转为生成配置。
RuleConfig ruleToConfig(IpRule r) => RuleConfig(
  table: r.table,
  op: r.op,
  chain: r.chain,
  position: '${r.position ?? 1}',
  protocol: r.protocol,
  source: r.source,
  destination: r.destination,
  inIface: r.inIface,
  outIface: r.outIface,
  sport: r.sport,
  dport: r.dport,
  states: List<String>.from(r.states),
  target: r.target,
  args: Map<String, String>.from(r.args),
  limit: r.limit,
  limitBurst: r.limitBurst,
  icmpType: r.icmpType,
  comment: r.comment,
);

bool _hasMultiPort(RuleConfig c) =>
    c.sport.contains(',') ||
    c.dport.contains(',') ||
    c.extra.contains('-m multiport') ||
    c.extra.contains('--dports') ||
    c.extra.contains('--sports');

bool _hasPositionOnly(RuleConfig c) =>
    c.op == 'D' &&
    c.position.trim().isNotEmpty &&
    c.protocol.isEmpty &&
    c.source.isEmpty &&
    c.destination.isEmpty &&
    c.inIface.isEmpty &&
    c.outIface.isEmpty &&
    c.sport.isEmpty &&
    c.dport.isEmpty &&
    c.states.isEmpty;

/// 校验生成配置，返回错误码。
List<String> validateIptablesRule(RuleConfig c) {
  final errs = <String>[];
  if (c.table.trim().isEmpty) errs.add('table');
  if (c.chain.trim().isEmpty && c.op != 'F') errs.add('chain');
  if ((c.op == 'I' || c.op == 'D') &&
      c.position.isNotEmpty &&
      !RegExp(r'^\d+$').hasMatch(c.position.trim())) {
    errs.add('position');
  }
  if (!isValidIptablesAddress(c.source.trim())) errs.add('source');
  if (!isValidIptablesAddress(c.destination.trim())) errs.add('destination');
  if (!isValidIptablesPort(c.sport.trim())) errs.add('sport');
  if (!isValidIptablesPort(c.dport.trim())) errs.add('dport');
  final hasPort = c.sport.trim().isNotEmpty || c.dport.trim().isNotEmpty;
  if (hasPort &&
      !RegExp(r'^(tcp|udp|sctp|dccp)$').hasMatch(c.protocol) &&
      !_hasMultiPort(c)) {
    errs.add('port-proto');
  }
  if (const ['A', 'I', 'D'].contains(c.op) &&
      !_hasPositionOnly(c) &&
      c.target.trim().isEmpty) {
    errs.add('target');
  }
  if (c.op == 'P' &&
      !RegExp(r'^(ACCEPT|DROP)$').hasMatch(c.target.trim().toUpperCase())) {
    errs.add('policy');
  }
  if (c.args['rejectWith']?.isNotEmpty == true &&
      !RegExp(
        r'^(icmp-[\w-]+|tcp-reset|icmp6-[\w-]+)$',
      ).hasMatch(c.args['rejectWith']!)) {
    errs.add('reject-with');
  }
  if (c.args['logLevel']?.isNotEmpty == true &&
      !RegExp(r'^[0-7]$').hasMatch(c.args['logLevel']!)) {
    errs.add('log-level');
  }
  if (c.args['setMark']?.isNotEmpty == true &&
      !RegExp(
        r'^(0x[0-9a-fA-F]+|\d+)(\/0x[0-9a-fA-F]+)?$',
      ).hasMatch(c.args['setMark']!)) {
    errs.add('set-mark');
  }
  if (c.args['toDestination']?.isNotEmpty == true &&
      !isValidIptablesAddressPort(c.args['toDestination']!)) {
    errs.add('to-destination');
  }
  if (c.args['toSource']?.isNotEmpty == true &&
      !isValidIptablesAddressPort(c.args['toSource']!)) {
    errs.add('to-source');
  }
  if (c.args['toPorts']?.isNotEmpty == true &&
      !RegExp(r'^\d{1,5}([-,:]\d{1,5})?$').hasMatch(c.args['toPorts']!)) {
    errs.add('to-ports');
  }
  if (c.limit.isNotEmpty &&
      !RegExp(
        r'^\d+(\/(sec|second|min|minute|hour|day))?$',
      ).hasMatch(c.limit)) {
    errs.add('limit');
  }
  if (c.limitBurst.isNotEmpty && !RegExp(r'^\d+$').hasMatch(c.limitBurst)) {
    errs.add('limit-burst');
  }
  if (c.comment.length > 256) errs.add('comment');
  if ((c.args['logPrefix'] ?? '').length > 29) errs.add('log-prefix');
  return errs;
}

String _quote(String v) => RegExp(r'''[\s"'|&;<>\\)(]''').hasMatch(v)
    ? '"${v.replaceAllMapped(RegExp(r'(["\\])'), (m) => '\\${m[1]}')}"'
    : v;

const Map<String, String> _opShort = {
  'A': '-A',
  'I': '-I',
  'D': '-D',
  'P': '-P',
  'N': '-N',
  'F': '-F',
  'X': '-X',
  'Z': '-Z',
};

String _buildBody(RuleConfig c) {
  if (c.op == 'P') {
    return '${c.chain} ${c.target.trim().toUpperCase()}';
  }
  if (const ['N', 'X', 'Z', 'F'].contains(c.op)) return c.chain;
  if (c.op == 'D' && _hasPositionOnly(c)) {
    return '${c.chain} ${c.position.trim()}';
  }
  final body = <String>[];
  final multi = _hasMultiPort(c);
  final proto = c.protocol.trim().isNotEmpty
      ? c.protocol.trim()
      : (multi ? 'tcp' : '');
  body.add(c.chain.trim());
  if (c.op == 'I' && c.position.trim().isNotEmpty) {
    body.add(c.position.trim());
  }
  if (c.inIface.trim().isNotEmpty) body.addAll(['-i', c.inIface.trim()]);
  if (c.outIface.trim().isNotEmpty) body.addAll(['-o', c.outIface.trim()]);
  if (proto.isNotEmpty) body.addAll(['-p', proto]);
  if (c.source.trim().isNotEmpty) body.addAll(['-s', c.source.trim()]);
  if (c.destination.trim().isNotEmpty) {
    body.addAll(['-d', c.destination.trim()]);
  }
  if (c.icmpType.trim().isNotEmpty) {
    body.addAll(['--icmp-type', c.icmpType.trim()]);
  }
  if (multi) {
    body.addAll(['-m', 'multiport']);
    if (c.sport.trim().isNotEmpty) {
      body.addAll(['--sports', c.sport.trim()]);
    }
    if (c.dport.trim().isNotEmpty) {
      body.addAll(['--dports', c.dport.trim()]);
    }
  } else {
    if (c.sport.trim().isNotEmpty) {
      body.addAll(['--sport', c.sport.trim()]);
    }
    if (c.dport.trim().isNotEmpty) {
      body.addAll(['--dport', c.dport.trim()]);
    }
  }
  if (c.states.isNotEmpty) {
    body.addAll(['-m', 'state', '--state', c.states.join(',')]);
  }
  if (c.limit.trim().isNotEmpty) {
    body.addAll(['-m', 'limit', '--limit', c.limit.trim()]);
    if (c.limitBurst.trim().isNotEmpty) {
      body.addAll(['--limit-burst', c.limitBurst.trim()]);
    }
  }
  if (c.extra.trim().isNotEmpty) body.add(c.extra.trim());
  if (c.comment.trim().isNotEmpty) {
    body.addAll(['-m', 'comment', '--comment', _quote(c.comment.trim())]);
  }
  if (c.op != 'D' || !_hasPositionOnly(c)) {
    body.addAll(['-j', c.target.trim()]);
    final spec = kTargetArgOrder[c.target.trim()];
    if (spec != null) {
      for (final key in spec) {
        final raw = c.args[key] ?? '';
        final v = key == 'logPrefix' ? raw : raw.trim();
        if (v.isEmpty) continue;
        body.addAll([kTargetArgFlags[key]!, _quote(v)]);
      }
    }
  }
  return body.join(' ');
}

/// 生成完整 iptables 命令。
String buildIptablesCommand(RuleConfig c) {
  final table = c.table.trim().isEmpty ? 'filter' : c.table.trim();
  final head = 'iptables -t $table ${_opShort[c.op]} ${_buildBody(c)}';
  return head.trim();
}

/// 生成 iptables-save / restore 风格的一行（仅追加/插入/删除可用）。
String buildIptablesRestoreLine(RuleConfig c) {
  if (!const ['A', 'I', 'D'].contains(c.op)) return '';
  if (c.op == 'D' && !_hasPositionOnly(c) && c.target.trim().isEmpty) {
    return '';
  }
  if (c.op == 'I') {
    return '-A ${_buildBody(c)}';
  }
  return '-${c.op} ${_buildBody(c)}';
}

/// 规则生成计划。
class RulePlan {
  RulePlan({
    required this.errors,
    required this.warnings,
    required this.command,
    required this.restoreLine,
    required this.view,
    required this.remove,
    required this.persist,
  });

  final List<String> errors;
  final List<String> warnings;
  final String command;
  final String restoreLine;
  final List<String> view;
  final List<String> remove;
  final List<String> persist;
}

/// 生成规则方案（校验失败时 command 为空）。
RulePlan buildRulePlan(RuleConfig c) {
  final errors = validateIptablesRule(c);
  final warnings = <String>[];
  final table = c.table.trim().isEmpty ? 'filter' : c.table.trim();
  final chain = c.chain.trim().isEmpty ? 'INPUT' : c.chain.trim();
  if (errors.isNotEmpty) {
    return RulePlan(
      errors: errors,
      warnings: warnings,
      command: '',
      restoreLine: '',
      view: const [],
      remove: const [],
      persist: const [],
    );
  }
  final command = buildIptablesCommand(c);
  final restoreLine = buildIptablesRestoreLine(c);
  if (c.op == 'I' && c.position.trim().isEmpty) {
    warnings.add('insert-first');
  }
  if (c.op == 'A') warnings.add('append-last');
  if (const ['DNAT', 'SNAT', 'MASQUERADE'].contains(c.target.trim()) &&
      table == 'nat') {
    warnings.add('forward');
  }
  if (table != 'filter' && const ['F', 'X'].contains(c.op)) {
    warnings.add('custom-chain-table');
  }
  final view = [
    'iptables -t $table -nL $chain --line-numbers',
    'iptables -t $table -S $chain',
    'iptables -t $table -nL -v',
  ];
  final remove = <String>[];
  if (const ['A', 'I'].contains(c.op) && c.target.trim().isNotEmpty) {
    remove.add(
      buildIptablesCommand(
        RuleConfig(
          table: c.table,
          op: 'D',
          chain: c.chain,
          position: '',
          protocol: c.protocol,
          source: c.source,
          destination: c.destination,
          inIface: c.inIface,
          outIface: c.outIface,
          sport: c.sport,
          dport: c.dport,
          states: c.states,
          target: c.target,
          args: c.args,
          limit: c.limit,
          limitBurst: c.limitBurst,
          icmpType: c.icmpType,
          comment: c.comment,
          extra: c.extra,
        ),
      ),
    );
  }
  remove.add('iptables -t $table -D $chain 1    # 1 换成上面查到的规则行号');
  if (c.op == 'N') remove.add('iptables -t $table -X $chain');
  if (const ['A', 'I', 'D'].contains(c.op)) {
    remove.add('iptables -t $table -F $chain    # 清空整条链 (慎用)');
  }
  final persist = [
    'iptables-save > /etc/iptables/rules.v4    # Debian/Ubuntu (需 iptables-persistent)',
    'netfilter-persistent save',
    'service iptables save    # CentOS 6 / RHEL 7 之前',
    'iptables-save | tee /tmp/rules.v4',
  ];
  return RulePlan(
    errors: errors,
    warnings: warnings,
    command: command,
    restoreLine: restoreLine,
    view: view,
    remove: remove,
    persist: persist,
  );
}

/// 生成可直接执行的 shell 脚本。
String buildIptablesScript(RulePlan plan) {
  if (plan.command.isEmpty) return '';
  return <String>[
    '#!/bin/bash',
    '# iptables 规则脚本 (由网工助手「iptables 规则」生成, 请用 root 执行)',
    'set -e',
    '',
    plan.command,
    '',
    '# ---- 查看 ----',
    ...plan.view,
    '',
    '# ---- 删除 ----',
    ...plan.remove,
    '',
    '# ---- 保存 ----',
    ...plan.persist,
    '',
  ].join('\n');
}

// ---------------------------- 简单配置 ----------------------------

/// 简单配置场景。
class SimpleConfig {
  SimpleConfig({
    this.scene = 'open',
    this.protocol = 'tcp',
    this.port = '80',
    this.sourceIp = '',
    this.sourceNet = '',
    this.targetIp = '',
    this.targetPort = '',
    this.outIface = 'eth0',
    this.comment = '',
  });

  final String scene;
  final String protocol;
  final String port;
  final String sourceIp;
  final String sourceNet;
  final String targetIp;
  final String targetPort;
  final String outIface;
  final String comment;
}

class SimplePlan {
  SimplePlan({
    required this.errors,
    required this.warnings,
    required this.commands,
    required this.extra,
    required this.restore,
    required this.view,
    required this.remove,
    required this.persist,
    required this.fileName,
  });

  final List<String> errors;
  final List<String> warnings;
  final List<String> commands;
  final List<String> extra;
  final List<String> restore;
  final List<String> view;
  final List<String> remove;
  final List<String> persist;
  final String fileName;
}

bool _isIpLiteral(String v) => _isIpv4(v) || _isIpv6(v);

bool _isCidr(String v) {
  final i = v.lastIndexOf('/');
  if (i <= 0) return false;
  final addr = v.substring(0, i);
  final mask = v.substring(i + 1);
  if (!RegExp(r'^\d{1,3}$').hasMatch(mask)) return false;
  final n = int.parse(mask);
  if (_isIpv4(addr)) return n <= 32;
  if (_isIpv6(addr)) return n <= 128;
  return false;
}

bool _isSinglePort(String v) {
  if (!RegExp(r'^\d{1,5}$').hasMatch(v)) return false;
  final n = int.parse(v);
  return n >= 1 && n <= 65535;
}

String _fileNameOf(String scene) => 'iptables-$scene.sh';

List<String> _dedupe(List<String> arr) {
  final seen = <String>{};
  final out = <String>[];
  for (final s in arr) {
    if (seen.add(s)) out.add(s);
  }
  return out;
}

/// 生成简单配置方案（校验失败时 commands 为空）。
SimplePlan buildSimplePlan(SimpleConfig c) {
  final errors = <String>[];
  final warnings = <String>[];
  final extra = <String>[];
  final rules = <RuleConfig>[];
  final proto = c.protocol.trim() == 'udp' ? 'udp' : 'tcp';
  final comment = c.comment.trim();
  final port = c.port.trim();

  if (c.scene == 'open' || c.scene == 'forward') {
    if (port.isEmpty) {
      errors.add('simple-port-required');
    } else if (!isValidIptablesPort(port)) {
      errors.add('simple-port-format');
    }
  }
  if (c.scene == 'blockIp') {
    final ip = c.sourceIp.trim();
    if (ip.isEmpty) {
      errors.add('simple-ip-required');
    } else if (!_isIpLiteral(ip)) {
      errors.add('simple-ip-format');
    }
  }
  if (c.scene == 'blockNet') {
    final net = c.sourceNet.trim();
    if (net.isEmpty) {
      errors.add('simple-net-required');
    } else if (!_isCidr(net)) {
      errors.add('simple-net-format');
    }
  }
  final targetIp = c.targetIp.trim();
  final targetPort = c.targetPort.trim();
  if (c.scene == 'forward') {
    if (targetIp.isEmpty) {
      errors.add('simple-target-ip-required');
    } else if (!_isIpLiteral(targetIp)) {
      errors.add('simple-target-ip-format');
    }
    if (targetPort.isEmpty) {
      errors.add('simple-target-port-required');
    } else if (!_isSinglePort(targetPort)) {
      errors.add('simple-target-port-format');
    }
  }
  if (errors.isNotEmpty) {
    return SimplePlan(
      errors: _dedupe(errors),
      warnings: const [],
      commands: const [],
      extra: const [],
      restore: const [],
      view: const [],
      remove: const [],
      persist: const [],
      fileName: _fileNameOf(c.scene),
    );
  }
  if (c.scene == 'open') {
    rules.add(
      RuleConfig(
        table: 'filter',
        op: 'A',
        chain: 'INPUT',
        protocol: proto,
        dport: port,
        target: 'ACCEPT',
        comment: comment,
      ),
    );
    warnings.add('simple-open-established');
    if (port.split(RegExp(r'[:,]')).contains('22')) {
      warnings.add('simple-open-ssh');
    }
  } else if (c.scene == 'blockIp') {
    rules.add(
      RuleConfig(
        table: 'filter',
        op: 'A',
        chain: 'INPUT',
        source: c.sourceIp.trim(),
        target: 'DROP',
        comment: comment,
      ),
    );
    warnings.addAll(['simple-block-existing', 'simple-block-inbound']);
  } else if (c.scene == 'blockNet') {
    rules.add(
      RuleConfig(
        table: 'filter',
        op: 'A',
        chain: 'INPUT',
        source: c.sourceNet.trim(),
        target: 'DROP',
        comment: comment,
      ),
    );
    warnings.addAll(['simple-block-existing', 'simple-block-inbound']);
  } else {
    final outIface = c.outIface.trim();
    final dest = _isIpv6(targetIp)
        ? '[$targetIp]:$targetPort'
        : '$targetIp:$targetPort';
    rules.add(
      RuleConfig(
        table: 'nat',
        op: 'A',
        chain: 'PREROUTING',
        protocol: proto,
        dport: port,
        target: 'DNAT',
        args: {'toDestination': dest},
        comment: comment,
      ),
    );
    rules.add(
      RuleConfig(
        table: 'filter',
        op: 'A',
        chain: 'FORWARD',
        protocol: proto,
        destination: targetIp,
        dport: targetPort,
        target: 'ACCEPT',
        comment: comment,
      ),
    );
    rules.add(
      RuleConfig(
        table: 'nat',
        op: 'A',
        chain: 'POSTROUTING',
        outIface: outIface,
        target: 'MASQUERADE',
      ),
    );
    if (outIface.isEmpty) warnings.add('simple-forward-iface');
    extra.addAll([
      'sysctl -w net.ipv4.ip_forward=1    # 开启内核转发',
      'echo "net.ipv4.ip_forward = 1" > /etc/sysctl.d/99-ip-forward.conf    # 开机自动生效',
      'sysctl -p /etc/sysctl.d/99-ip-forward.conf',
    ]);
  }
  final plans = rules.map(buildRulePlan).toList();
  final first = rules.first;
  return SimplePlan(
    errors: const [],
    warnings: _dedupe([...warnings, ...plans.expand((p) => p.warnings)]),
    commands: plans.map((p) => p.command).where((x) => x.isNotEmpty).toList(),
    extra: extra,
    restore: plans
        .map((p) => p.restoreLine)
        .where((x) => x.isNotEmpty)
        .toList(),
    view: _dedupe([
      for (final r in rules)
        'iptables -t ${r.table} -nL ${r.chain} --line-numbers',
      'iptables -t ${first.table} -nL -v',
    ]),
    remove: [
      for (final r in rules)
        'iptables -t ${r.table} -D ${r.chain} 1    # 规则顺序可能变化, -D 后请用 -nL --line-numbers 确认',
    ],
    persist: plans.first.persist,
    fileName: _fileNameOf(c.scene),
  );
}

/// 生成简单配置的可执行 shell 脚本。
String buildSimpleScript(SimplePlan plan) {
  if (plan.commands.isEmpty) return '';
  final lines = <String>[
    '#!/bin/bash',
    '# iptables 简单配置脚本 (由网工助手「iptables 规则 - 简单配置」生成, 请用 root 执行)',
    'set -e',
    '',
    ...plan.commands,
  ];
  if (plan.extra.isNotEmpty) {
    lines.addAll(['', '# ---- 附加系统指令 (内核转发) ----', ...plan.extra]);
  }
  lines.addAll([
    '',
    '# ---- 查看 ----',
    ...plan.view,
    '',
    '# ---- 删除 ----',
    ...plan.remove,
    '',
    '# ---- 保存 ----',
    ...plan.persist,
    '',
  ]);
  return lines.join('\n');
}
