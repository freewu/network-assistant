/// VLAN 隔离可视化的计算部分（纯 Dart）。
library;

/// 端口模式。
enum VlanPortMode { access, trunk }

/// 一个端口的 VLAN 配置。
class VlanPortConfig {
  const VlanPortConfig({
    required this.port,
    required this.mode,
    required this.vlan,
    required this.allowed,
  });

  final String port;
  final VlanPortMode mode;
  final int? vlan;
  final List<int> allowed;

  bool get isTrunk => mode == VlanPortMode.trunk;
}

/// 一个广播域（VLAN）。
class BroadcastDomain {
  const BroadcastDomain({
    required this.vlan,
    required this.accessPorts,
    required this.trunkPorts,
  });

  final int vlan;
  final List<String> accessPorts;
  final List<String> trunkPorts;
}

/// 一次可视化结果。
class VlanVisualizeResult {
  const VlanVisualizeResult({
    required this.ports,
    required this.domains,
    required this.trunkPorts,
    required this.trunkVlans,
    required this.broadcastDomainCount,
    required this.invalid,
    required this.errors,
  });

  final List<VlanPortConfig> ports;
  final List<BroadcastDomain> domains;
  final List<String> trunkPorts;
  final List<int> trunkVlans;
  final int broadcastDomainCount;
  final List<String> invalid;
  final List<String> errors;
}

/// 示例输入。
const String kVlanVisSample =
    'Gi0/1 access 10\n'
    'Gi0/2 access 10\n'
    'Gi0/3 access 20\n'
    'Gi0/4 access 20\n'
    'Gi0/5 access 30\n'
    'Gi0/24 trunk 10,20,30';

final RegExp _digits = RegExp(r'^\d+$');

/// 解析单行「端口 access VLAN」或「端口 trunk VLAN 列表」。
VlanPortConfig? parseVlanPortLine(String line) {
  final parts = line.trim().split(RegExp(r'\s+'))
    ..removeWhere((part) => part.isEmpty);
  if (parts.length < 3) return null;
  final port = parts[0];
  final mode = parts[1].toLowerCase();
  final vlanRaw = parts[2];
  if (mode != 'access' && mode != 'trunk') return null;
  if (mode == 'access') {
    if (!_digits.hasMatch(vlanRaw)) return null;
    final vlan = int.parse(vlanRaw);
    if (vlan < 1 || vlan > 4094) return null;
    return VlanPortConfig(
      port: port,
      mode: VlanPortMode.access,
      vlan: vlan,
      allowed: [vlan],
    );
  }
  final list = vlanRaw
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty);
  if (list.isEmpty) return null;
  final allowed = <int>[];
  for (final item in list) {
    if (!_digits.hasMatch(item)) return null;
    final value = int.parse(item);
    if (value < 1 || value > 4094) return null;
    if (!allowed.contains(value)) allowed.add(value);
  }
  allowed.sort();
  return VlanPortConfig(
    port: port,
    mode: VlanPortMode.trunk,
    vlan: null,
    allowed: allowed,
  );
}

/// 解析端口编排并计算广播域。
VlanVisualizeResult visualizeVlans(String text) {
  final ports = <VlanPortConfig>[];
  final invalid = <String>[];
  final errors = <String>[];
  final seen = <String>{};
  for (final raw in text.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final parsed = parseVlanPortLine(line);
    if (parsed == null) {
      invalid.add(line);
      continue;
    }
    if (seen.contains(parsed.port)) {
      errors.add(parsed.port);
      continue;
    }
    seen.add(parsed.port);
    ports.add(parsed);
  }
  final vlanSet = <int>{};
  for (final port in ports) {
    if (port.vlan != null) vlanSet.add(port.vlan!);
    vlanSet.addAll(port.allowed);
  }
  final sortedVlans = vlanSet.toList()..sort();
  final domains = <BroadcastDomain>[
    for (final vlan in sortedVlans)
      BroadcastDomain(
        vlan: vlan,
        accessPorts: [
          for (final port in ports)
            if (!port.isTrunk && port.vlan == vlan) port.port,
        ],
        trunkPorts: [
          for (final port in ports)
            if (port.isTrunk && port.allowed.contains(vlan)) port.port,
        ],
      ),
  ];
  final trunkPorts = [
    for (final port in ports)
      if (port.isTrunk) port.port,
  ];
  final trunkSet = <int>{
    for (final port in ports)
      if (port.isTrunk) ...port.allowed,
  };
  final trunkVlans = trunkSet.toList()..sort();
  return VlanVisualizeResult(
    ports: ports,
    domains: domains,
    trunkPorts: trunkPorts,
    trunkVlans: trunkVlans,
    broadcastDomainCount: domains
        .where((domain) => domain.accessPorts.isNotEmpty)
        .length,
    invalid: invalid,
    errors: errors,
  );
}

/// 广播域配色（循环使用）。
const List<int> kVlanDomainColors = <int>[
  0xFF1677FF,
  0xFF13C2C2,
  0xFF52C41A,
  0xFFFAAD14,
  0xFFEB2F96,
  0xFF722ED1,
  0xFFFA541C,
  0xFF2F54EB,
];
