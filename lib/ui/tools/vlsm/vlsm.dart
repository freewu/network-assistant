import '../../../core/ipv4.dart';

/// VLSM 规划里的一条需求。
class VlsmEntry {
  const VlsmEntry({
    required this.name,
    required this.hosts,
    required this.subnet,
  });

  final String name;
  final int hosts;
  final Cidr subnet;

  String get rangeText {
    final first = subnet.network + 1;
    final last = subnet.broadcast - 1;
    return '${formatIpv4(first)} - ${formatIpv4(last)}';
  }
}

/// VLSM 规划结果。
class VlsmResult {
  const VlsmResult({
    required this.base,
    required this.entries,
    required this.overflow,
    required this.invalid,
  });

  final Cidr base;

  /// 已排好序（按主机数从大到小）的分配结果。
  final List<VlsmEntry> entries;

  /// 装不下的需求（原样返回文本）。
  final List<String> overflow;

  /// 无法解析的行。
  final List<String> invalid;

  int get usedAddresses => entries.fold(
    0,
    (sum, entry) => sum + totalAddresses(entry.subnet.prefix),
  );

  int get freeAddresses => totalAddresses(base.prefix) - usedAddresses;
}

int _prefixForHosts(int hosts) {
  for (var prefix = 30; prefix >= 1; prefix--) {
    if (usableHosts(prefix) >= hosts) return prefix;
  }
  return 1;
}

/// 按 VLSM 规则（主机数从大到小）把基础网段切给各行需求。
///
/// 每行写法：`50`（默认命名）或 `办公区 50` / `办公区,50`。
VlsmResult? planVlsm({required String baseText, required String requirements}) {
  final base = parseCidr(baseText);
  if (base == null) return null;

  final demands = <({String name, int hosts})>[];
  final invalid = <String>[];
  for (final raw in requirements.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final parts = line
        .split(RegExp(r'[,\s]+'))
        .where((item) => item.isNotEmpty)
        .toList();
    final hosts = parts.isEmpty ? null : int.tryParse(parts.last);
    if (hosts == null || hosts <= 0) {
      invalid.add(line);
      continue;
    }
    final name = parts.length > 1
        ? parts.sublist(0, parts.length - 1).join(' ')
        : 'NET${demands.length + 1}';
    demands.add((name: name, hosts: hosts));
  }

  final sorted = [...demands]..sort((a, b) => b.hosts.compareTo(a.hosts));
  final entries = <VlsmEntry>[];
  final overflow = <String>[];
  var cursor = base.network;
  for (final demand in sorted) {
    final prefix = _prefixForHosts(demand.hosts);
    final size = totalAddresses(prefix);
    if (cursor + size - 1 > base.broadcast) {
      overflow.add('${demand.name} ${demand.hosts}');
      continue;
    }
    entries.add(
      VlsmEntry(
        name: demand.name,
        hosts: demand.hosts,
        subnet: Cidr(cursor, prefix),
      ),
    );
    cursor += size;
  }

  return VlsmResult(
    base: Cidr(base.network, base.prefix),
    entries: entries,
    overflow: overflow,
    invalid: invalid,
  );
}

/// 导出文本：每行 `名称<TAB>网段<TAB>可用范围<TAB>需求主机数`。
String vlsmAsText(VlsmResult result) => [
  for (final entry in result.entries)
    '${entry.name}\t${entry.subnet.label}\t${entry.rangeText}\t${entry.hosts}',
].join('\n');
