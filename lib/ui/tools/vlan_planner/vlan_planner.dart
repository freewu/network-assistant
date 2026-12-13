import '../../../core/ipv4.dart';

/// 一个 VLAN 的地址规划结果。
class VlanEntry {
  const VlanEntry({
    required this.vlanId,
    required this.name,
    required this.subnet,
  });

  final int vlanId;
  final String name;
  final Cidr subnet;

  /// 网关一般取网段第一个可用地址。
  int get gateway => subnet.prefix >= 31 ? subnet.network : subnet.network + 1;

  String get gatewayText => formatIpv4(gateway);

  String get rangeText {
    final first = subnet.prefix >= 31 ? subnet.network : subnet.network + 1;
    final last = subnet.prefix >= 31 ? subnet.broadcast : subnet.broadcast - 1;
    return '${formatIpv4(first)} - ${formatIpv4(last)}';
  }

  int get usable => usableHosts(subnet.prefix);

  /// 导出成一行 CSV（VLAN ID、名称、网段、掩码、网关、可用范围）。
  String get csv =>
      '$vlanId,$name,${subnet.networkText}/${subnet.prefix},'
      '${formatIpv4(subnet.mask)},$gatewayText,$rangeText';
}

/// VLAN 地址规划的结果。
class VlanPlan {
  const VlanPlan({
    required this.base,
    required this.requiredPrefix,
    required this.entries,
    required this.overflow,
  });

  final Cidr base;

  /// 每个 VLAN 需要的子网前缀长度。
  final int requiredPrefix;

  final List<VlanEntry> entries;

  /// 起始网段装不下这么多 VLAN。
  final bool overflow;

  int get perVlanHosts => usableHosts(requiredPrefix);
}

/// 需要多少个主机地址时，前缀应取多长（至少 /30，保证两个可用地址）。
int prefixForHosts(int hosts) {
  for (var prefix = 30; prefix >= 1; prefix--) {
    if (usableHosts(prefix) >= hosts) return prefix;
  }
  return 1;
}

/// 按「每 VLAN 主机数」把基础网段顺序切成 VLAN 子网。
///
/// [namePrefix] 后面接 VLAN ID 作为名称（如 `VLAN10`）。
VlanPlan? planVlans({
  required String baseText,
  required int startVlan,
  required int vlanCount,
  required int hostsPerVlan,
  String namePrefix = 'VLAN',
}) {
  final base = parseCidr(baseText);
  if (base == null) return null;
  if (vlanCount < 1 || vlanCount > 4094) return null;
  if (hostsPerVlan < 1) return null;
  final prefix = prefixForHosts(hostsPerVlan);
  if (prefix <= base.prefix) return null;
  final blockSize = 1 << (32 - prefix);
  final capacity = totalAddresses(base.prefix) ~/ blockSize;
  final count = vlanCount.clamp(1, 4094);
  final entries = <VlanEntry>[];
  for (var i = 0; i < count; i++) {
    final id = startVlan + i;
    if (id > 4094) break;
    if (i >= capacity) break;
    entries.add(
      VlanEntry(
        vlanId: id,
        name: '$namePrefix$id',
        subnet: Cidr(base.network + i * blockSize, prefix),
      ),
    );
  }
  return VlanPlan(
    base: Cidr(base.network, base.prefix),
    requiredPrefix: prefix,
    entries: entries,
    overflow: entries.length < vlanCount,
  );
}

/// 规划结果的导出文本（首行表头）。
String vlanPlanAsText(VlanPlan plan) => [
  'VLAN,Name,Subnet,Mask,Gateway,Range',
  for (final entry in plan.entries) entry.csv,
].join('\n');
