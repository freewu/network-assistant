/// tc 流量控制规则生成（纯 Dart）。
library;

const List<String> kTcModes = ['htb', 'tbf', 'netem'];
const List<String> kTcModeKeys = ['modeHtb', 'modeTbf', 'modeNetem'];
const List<String> kTcRateUnits = ['kbit', 'mbit', 'gbit'];
const List<String> kTcDirections = ['egress', 'ingress'];
const List<String> kTcDirectionKeys = ['dirEgress', 'dirIngress'];
const List<String> kTcFilterKinds = ['none', 'port', 'ip', 'proto'];
const List<String> kTcFilterKindKeys = [
  'filterNone',
  'filterPort',
  'filterIp',
  'filterProto',
];
const List<String> kTcPortProtos = ['tcp', 'udp', 'ip'];
const List<String> kTcProtoProtos = ['tcp', 'udp', 'icmp'];

class TcConfig {
  TcConfig({
    this.dev = 'eth0',
    this.mode = 'htb',
    this.direction = 'egress',
    this.ifbDev = 'ifb0',
    this.rate = '10',
    this.rateUnit = 'mbit',
    this.total = '100',
    this.totalUnit = 'mbit',
    this.ceil = '10',
    this.ceilUnit = 'mbit',
    this.burstKb = '',
    this.latencyMs = '',
    this.delayMs = '',
    this.jitterMs = '',
    this.lossPct = '',
    this.duplicate = '',
    this.corrupt = '',
    this.reorder = '',
    this.gap = '',
    this.netemLimit = '',
    this.filterKind = 'none',
    this.filterPort = '80',
    this.filterIp = '',
    this.filterProto = 'tcp',
    this.classId = '10',
    this.defaultClass = '30',
    this.prio = '1',
    this.handle = '1',
    this.sfq = true,
  });

  String dev;
  String mode;
  String direction;
  String ifbDev;
  String rate;
  String rateUnit;
  String total;
  String totalUnit;
  String ceil;
  String ceilUnit;
  String burstKb;
  String latencyMs;
  String delayMs;
  String jitterMs;
  String lossPct;
  String duplicate;
  String corrupt;
  String reorder;
  String gap;
  String netemLimit;
  String filterKind;
  String filterPort;
  String filterIp;
  String filterProto;
  String classId;
  String defaultClass;
  String prio;
  String handle;
  bool sfq;
}

const Map<String, String> kDefaultTcValues = {
  'dev': 'eth0',
  'mode': 'htb',
  'direction': 'egress',
  'ifbDev': 'ifb0',
  'rate': '10',
  'rateUnit': 'mbit',
  'total': '100',
  'totalUnit': 'mbit',
  'ceil': '10',
  'ceilUnit': 'mbit',
  'burstKb': '',
  'latencyMs': '',
  'delayMs': '',
  'jitterMs': '',
  'lossPct': '',
  'duplicate': '',
  'corrupt': '',
  'reorder': '',
  'gap': '',
  'netemLimit': '',
  'filterKind': 'none',
  'filterPort': '80',
  'filterIp': '',
  'filterProto': 'tcp',
  'classId': '10',
  'defaultClass': '30',
  'prio': '1',
  'handle': '1',
};

class TcPreset {
  const TcPreset(this.nameKey, this.descKey, this.config);

  final String nameKey;
  final String descKey;
  final Map<String, String> config;
}

const List<TcPreset> kTcPresets = [
  TcPreset('presetEgress10', 'presetEgress10Desc', {
    'dev': 'eth0',
    'mode': 'htb',
    'direction': 'egress',
    'rate': '10',
    'rateUnit': 'mbit',
    'ceil': '10',
    'ceilUnit': 'mbit',
    'total': '10',
    'totalUnit': 'mbit',
    'filterKind': 'none',
    'classId': '10',
    'defaultClass': '30',
  }),
  TcPreset('presetPorts', 'presetPortsDesc', {
    'dev': 'eth0',
    'mode': 'htb',
    'direction': 'egress',
    'total': '100',
    'totalUnit': 'mbit',
    'rate': '2',
    'rateUnit': 'mbit',
    'ceil': '4',
    'ceilUnit': 'mbit',
    'filterKind': 'port',
    'filterPort': '80',
    'filterProto': 'tcp',
    'classId': '10',
    'defaultClass': '30',
    'prio': '1',
  }),
  TcPreset('presetIngress', 'presetIngressDesc', {
    'dev': 'eth0',
    'mode': 'htb',
    'direction': 'ingress',
    'ifbDev': 'ifb0',
    'total': '5',
    'totalUnit': 'mbit',
    'rate': '5',
    'rateUnit': 'mbit',
    'ceil': '5',
    'ceilUnit': 'mbit',
    'filterKind': 'none',
  }),
  TcPreset('preset4g', 'preset4gDesc', {
    'dev': 'eth0',
    'mode': 'netem',
    'direction': 'egress',
    'delayMs': '100',
    'jitterMs': '20',
    'lossPct': '1',
  }),
  TcPreset('presetWeak', 'presetWeakDesc', {
    'dev': 'eth0',
    'mode': 'netem',
    'direction': 'egress',
    'delayMs': '200',
    'jitterMs': '50',
    'lossPct': '5',
    'duplicate': '1',
    'reorder': '25',
  }),
  TcPreset('presetTbf', 'presetTbfDesc', {
    'dev': 'eth0',
    'mode': 'tbf',
    'direction': 'egress',
    'rate': '1',
    'rateUnit': 'mbit',
    'burstKb': '32',
    'latencyMs': '400',
  }),
];

const Map<String, num> _units = {'kbit': 1, 'mbit': 1000, 'gbit': 1000000};

double toTcKbit(String value, String unit) {
  final n = double.tryParse(value.trim());
  if (n == null) return 0;
  return n * (_units[unit] ?? 1);
}

String formatTcKbit(num kbit, String unit) {
  final v = kbit / (_units[unit] ?? 1);
  final rounded = (v * 1000).round() / 1000;
  var s = rounded.toString();
  if (s.endsWith('.0')) s = s.substring(0, s.length - 2);
  return '$s$unit';
}

bool _isNum(String v) =>
    v.trim().isNotEmpty && RegExp(r'^\d+(\.\d+)?$').hasMatch(v.trim());
double _num(String v) => double.parse(v.trim());
bool _isPct(String v) =>
    v.isEmpty || (_isNum(v) && _num(v) >= 0 && _num(v) <= 100);

bool _isIpv4(String v) {
  final m = RegExp(
    r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})(?:/(\d{1,2}))?$',
  ).firstMatch(v);
  if (m == null) return false;
  for (var i = 1; i <= 4; i++) {
    if (int.parse(m.group(i)!) > 255) return false;
  }
  final prefix = m.group(5);
  return prefix == null || int.parse(prefix) <= 32;
}

bool _isPort(String v) {
  if (!RegExp(r'^\d{1,5}$').hasMatch(v)) return false;
  final p = int.parse(v);
  return p >= 1 && p <= 65535;
}

List<String> validateTc(TcConfig c) {
  final errs = <String>[];
  if (c.dev.trim().isEmpty) {
    errs.add('dev');
  } else if (!RegExp(r'^[A-Za-z0-9_.:@-]+$').hasMatch(c.dev.trim())) {
    errs.add('dev-format');
  }
  if (c.direction == 'ingress' && c.ifbDev.trim().isEmpty) {
    errs.add('ifb');
  }
  if (!kTcModes.contains(c.mode)) errs.add('mode');
  if (c.mode != 'netem') {
    if (!_isNum(c.rate) || _num(c.rate) <= 0) errs.add('rate');
    if (c.ceil.isNotEmpty && (!_isNum(c.ceil) || _num(c.ceil) <= 0)) {
      errs.add('ceil');
    }
    if (c.total.isNotEmpty && (!_isNum(c.total) || _num(c.total) <= 0)) {
      errs.add('total');
    }
    if (c.mode == 'htb' &&
        _isNum(c.rate) &&
        c.total.isNotEmpty &&
        _isNum(c.total) &&
        toTcKbit(c.rate, c.rateUnit) > toTcKbit(c.total, c.totalUnit)) {
      errs.add('rate-total');
    }
  }
  if (c.mode == 'tbf') {
    if (c.burstKb.isNotEmpty && (!_isNum(c.burstKb) || _num(c.burstKb) <= 0)) {
      errs.add('burst');
    }
    if (c.latencyMs.isNotEmpty &&
        (!_isNum(c.latencyMs) || _num(c.latencyMs) <= 0)) {
      errs.add('latency');
    }
  }
  if (c.mode == 'netem') {
    final hasAny = [
      c.delayMs,
      c.lossPct,
      c.duplicate,
      c.corrupt,
      c.reorder,
    ].any((v) => v.isNotEmpty);
    if (!hasAny) errs.add('netem-empty');
    if (c.delayMs.isNotEmpty && (!_isNum(c.delayMs) || _num(c.delayMs) <= 0)) {
      errs.add('delay');
    }
    if (c.jitterMs.isNotEmpty && c.delayMs.isEmpty) {
      errs.add('jitter-needs-delay');
    } else if (c.jitterMs.isNotEmpty && !_isNum(c.jitterMs)) {
      errs.add('jitter');
    }
    if (!_isPct(c.lossPct)) errs.add('loss');
    if (!_isPct(c.duplicate)) errs.add('duplicate');
    if (!_isPct(c.corrupt)) errs.add('corrupt');
    if (!_isPct(c.reorder)) errs.add('reorder');
    if (c.netemLimit.isNotEmpty && !_isNum(c.netemLimit)) {
      errs.add('netem-limit');
    }
    if (c.gap.isNotEmpty && !_isNum(c.gap)) errs.add('gap');
  }
  if (c.mode == 'htb') {
    final cid = int.tryParse(c.classId.trim());
    if (cid == null || cid == 1 || cid > 9999) errs.add('class-id');
    if (c.defaultClass.isNotEmpty) {
      final dc = int.tryParse(c.defaultClass.trim());
      if (dc == null || dc == 1) errs.add('default-class');
    }
    if (c.filterKind != 'none' && c.defaultClass.trim() == c.classId.trim()) {
      errs.add('default-equals-class');
    }
  }
  if (c.mode == 'htb' && c.filterKind == 'port') {
    if (!_isPort(c.filterPort.trim())) errs.add('filter-port');
    if (!kTcPortProtos.contains(c.filterProto)) errs.add('filter-proto');
  }
  if (c.mode == 'htb' && c.filterKind == 'ip' && !_isIpv4(c.filterIp.trim())) {
    errs.add('filter-ip');
  }
  if (c.mode == 'htb' &&
      c.filterKind == 'proto' &&
      !kTcProtoProtos.contains(c.filterProto)) {
    errs.add('filter-proto');
  }
  if (c.prio.isNotEmpty && !RegExp(r'^\d+$').hasMatch(c.prio.trim())) {
    errs.add('prio');
  }
  return errs;
}

String _rateText(String v, String unit) => '${v.trim()}$unit';
int _intOf(String v) {
  final n = double.tryParse(v.trim()) ?? 1;
  return n.round().clamp(1, 1 << 31);
}

class TcPlan {
  const TcPlan({
    required this.errors,
    required this.warnings,
    required this.add,
    required this.view,
    required this.clear,
    required this.script,
  });

  final List<String> errors;
  final List<String> warnings;
  final List<String> add;
  final List<String> view;
  final List<String> clear;
  final String script;
}

TcPlan buildTcPlan(TcConfig c) {
  final errors = validateTc(c);
  final warnings = <String>[];
  if (errors.isNotEmpty) {
    return TcPlan(
      errors: errors,
      warnings: warnings,
      add: const [],
      view: const [],
      clear: const [],
      script: '',
    );
  }
  final dev = c.dev.trim();
  final ifb = c.ifbDev.trim();
  final ingress = c.direction == 'ingress';
  final target = ingress ? ifb : dev;
  final handle = '${c.handle.trim().isEmpty ? '1' : c.handle.trim()}:';
  final add = <String>[];
  final view = <String>[];
  final clear = <String>[];

  warnings.add('need-root');
  if (c.mode != 'htb') warnings.add('whole-dev');
  if (ingress) warnings.add('ifb-note');
  if (c.mode == 'htb' && c.filterKind != 'none') warnings.add('htb-class-only');
  warnings.add('not-persist');

  if (ingress) {
    add.add('ip link show $ifb >/dev/null 2>&1 || modprobe ifb numifbs=1');
    add.add('ip link set dev $ifb up');
    add.add('tc qdisc del dev $dev ingress 2>/dev/null || true');
    add.add('tc qdisc add dev $dev handle ffff: ingress');
    add.add(
      'tc filter add dev $dev parent ffff: protocol ip u32 match u32 0 0 action mirred egress redirect dev $ifb',
    );
    clear.add('tc qdisc del dev $dev ingress 2>/dev/null || true');
  }

  if (c.mode == 'netem') {
    final parts = <String>[];
    if (c.delayMs.isNotEmpty) {
      parts.add('delay');
      parts.add('${_intOf(c.delayMs)}ms');
      if (c.jitterMs.isNotEmpty) parts.add('${_intOf(c.jitterMs)}ms');
    }
    if (c.lossPct.isNotEmpty) parts.addAll(['loss', '${c.lossPct.trim()}%']);
    if (c.duplicate.isNotEmpty) {
      parts.addAll(['duplicate', '${c.duplicate.trim()}%']);
    }
    if (c.corrupt.isNotEmpty) parts.addAll(['corrupt', '${c.corrupt.trim()}%']);
    if (c.reorder.isNotEmpty) {
      parts.addAll(['reorder', '${c.reorder.trim()}%']);
      if (c.gap.isNotEmpty) parts.add('${_intOf(c.gap)}');
    }
    if (c.netemLimit.isNotEmpty) {
      parts.addAll(['limit', '${_intOf(c.netemLimit)}']);
    }
    final spec = parts.join(' ');
    add.add('tc qdisc add dev $target root netem $spec');
    add.add('tc qdisc change dev $target root netem $spec    # 参数微调时用 change');
  } else if (c.mode == 'tbf') {
    final burst = c.burstKb.isNotEmpty
        ? _num(c.burstKb).round()
        : (toTcKbit(c.rate, c.rateUnit) / 100).round().clamp(10, 1 << 31);
    final latency = c.latencyMs.isNotEmpty ? _intOf(c.latencyMs) : 400;
    add.add(
      'tc qdisc add dev $target root tbf rate ${_rateText(c.rate, c.rateUnit)} burst ${burst}kbit latency ${latency}ms',
    );
  } else {
    final rootRate = c.total.isNotEmpty ? c.total : c.rate;
    final rootUnit = c.total.isNotEmpty ? c.totalUnit : c.rateUnit;
    final ceilText = c.ceil.isNotEmpty
        ? _rateText(c.ceil, c.ceilUnit)
        : _rateText(c.rate, c.rateUnit);
    final filtered = c.filterKind != 'none';
    final defaultClass = filtered
        ? (c.defaultClass.trim().isEmpty
              ? c.classId.trim()
              : c.defaultClass.trim())
        : c.classId.trim();
    add.add(
      'tc qdisc add dev $target root handle $handle htb default $defaultClass',
    );
    add.add(
      'tc class add dev $target parent ${handle}1 classid ${handle}1 htb rate ${_rateText(rootRate, rootUnit)} ceil ${_rateText(rootRate, rootUnit)}',
    );
    add.add(
      'tc class add dev $target parent ${handle}1 classid $handle${c.classId.trim()} htb rate ${_rateText(c.rate, c.rateUnit)} ceil $ceilText${c.prio.isNotEmpty ? ' prio ${c.prio.trim()}' : ''}',
    );
    if (c.sfq) {
      add.add(
        'tc qdisc add dev $target parent $handle${c.classId.trim()} handle ${c.classId.trim()}0: sfq perturb 10',
      );
    }
    if (filtered) {
      final limited = toTcKbit(c.rate, c.rateUnit);
      final rest = toTcKbit(rootRate, rootUnit) - limited;
      final restKbit = rest > 0
          ? rest
          : toTcKbit(rootRate, rootUnit).toDouble();
      add.add(
        'tc class add dev $target parent ${handle}1 classid $handle$defaultClass htb rate ${formatTcKbit(restKbit, rootUnit)} ceil ${_rateText(rootRate, rootUnit)}',
      );
      if (c.sfq) {
        add.add(
          'tc qdisc add dev $target parent $handle$defaultClass handle ${defaultClass}0: sfq perturb 10',
        );
      }
      final prio = c.prio.isNotEmpty ? c.prio.trim() : '1';
      if (c.filterKind == 'port') {
        final match = c.filterProto == 'ip'
            ? 'match ip dport ${c.filterPort.trim()} 0xffff'
            : 'match ip protocol ${c.filterProto == 'tcp' ? '6' : '17'} 0xff match ip dport ${c.filterPort.trim()} 0xffff';
        add.add(
          'tc filter add dev $target protocol ip parent ${handle}0 prio $prio u32 $match flowid $handle${c.classId.trim()}',
        );
      } else if (c.filterKind == 'ip') {
        add.add(
          'tc filter add dev $target protocol ip parent ${handle}0 prio $prio u32 match ip dst ${c.filterIp.trim()} flowid $handle${c.classId.trim()}',
        );
      } else {
        final proto = c.filterProto == 'tcp'
            ? '6'
            : c.filterProto == 'udp'
            ? '17'
            : '1';
        add.add(
          'tc filter add dev $target protocol ip parent ${handle}0 prio $prio u32 match ip protocol $proto 0xff flowid $handle${c.classId.trim()}',
        );
      }
    }
    clear.add('tc qdisc del dev $target root 2>/dev/null || true');
    clear.add(
      'tc filter del dev $target parent ${handle}0 2>/dev/null || true    # 也可只删分流规则',
    );
    clear.add(
      'tc class del dev $target parent ${handle}1 classid $handle${c.classId.trim()} 2>/dev/null || true    # 也可只删限速类',
    );
  }

  if (c.mode != 'htb') {
    clear.add('tc qdisc del dev $target root 2>/dev/null || true');
  }
  if (ingress) {
    clear.add('ip link set dev $ifb down');
    clear.add('tc -s qdisc show dev $ifb    # 确认已清空 (无输出即成功)');
  }

  view.add('tc -s qdisc show dev $target');
  view.add('tc -s class show dev $target');
  view.add('tc filter show dev $target');
  if (ingress) view.add('tc -s qdisc show dev $dev');

  final script = [
    '#!/bin/bash',
    '# tc 流量控制脚本 (由网工助手「tc 规则」生成, 请用 root 执行)',
    'set -e',
    '',
    ...add,
    '',
    '# ---- 查看 ----',
    ...view,
    '',
    '# ---- 清除 ----',
    ...clear,
    '',
  ].join('\n');

  return TcPlan(
    errors: errors,
    warnings: warnings,
    add: add,
    view: view,
    clear: clear,
    script: script,
  );
}
