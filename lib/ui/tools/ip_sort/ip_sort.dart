import '../../../core/ipv4.dart';
import '../../../core/ipv6.dart';

/// 排序用的一条地址（IPv4 或 IPv6，可带前缀）。
class IpEntry {
  const IpEntry({required this.label, required this.prefix, this.v4, this.v6});

  final String label;
  final int prefix;

  /// IPv4 的 32 位值。
  final int? v4;

  /// IPv6 的 8 组 16 位值。
  final List<int>? v6;

  bool get isV6 => v6 != null;
}

/// 排序去重的结果。
class IpSortResult {
  const IpSortResult({
    required this.sorted,
    required this.invalid,
    required this.duplicates,
  });

  /// 排序去重后的地址（IPv4 在前，IPv6 在后）。
  final List<IpEntry> sorted;

  /// 无法识别的行。
  final List<String> invalid;

  /// 重复出现的条目数（去重前的数量减唯一数量）。
  final int duplicates;
}

/// 解析一行地址：`10.0.0.1`、`10.0.0.0/24`、`2001:db8::1`、`2001:db8::/32`。
IpEntry? parseIpEntry(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return null;
  if (trimmed.contains(':')) {
    final groups = parseIpv6(
      trimmed.contains('/') ? trimmed.split('/').first : trimmed,
    );
    if (groups == null) return null;
    final slash = trimmed.indexOf('/');
    final prefix = slash < 0 ? 128 : int.tryParse(trimmed.substring(slash + 1));
    if (prefix == null || prefix < 0 || prefix > 128) return null;
    return IpEntry(
      label: '${formatIpv6(groups)}/$prefix',
      prefix: prefix,
      v6: groups,
    );
  }
  final cidr = parseCidr(trimmed);
  if (cidr == null) return null;
  return IpEntry(
    label: '${formatIpv4(cidr.network)}/${cidr.prefix}',
    prefix: cidr.prefix,
    v4: cidr.network,
  );
}

int _compareV6(List<int> a, List<int> b) {
  for (var i = 0; i < 8; i++) {
    final byGroup = a[i].compareTo(b[i]);
    if (byGroup != 0) return byGroup;
  }
  return 0;
}

/// 逐行解析、排序、去重。
IpSortResult sortIpLines(String text) {
  final invalid = <String>[];
  final entries = <String, IpEntry>{};
  var total = 0;
  for (final raw in text.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final entry = parseIpEntry(line);
    if (entry == null) {
      invalid.add(line);
      continue;
    }
    total++;
    entries[entry.label] = entry;
  }
  final sorted = entries.values.toList()
    ..sort((a, b) {
      if (a.isV6 != b.isV6) return a.isV6 ? 1 : -1;
      if (!a.isV6) {
        final byAddress = a.v4!.compareTo(b.v4!);
        return byAddress != 0 ? byAddress : a.prefix.compareTo(b.prefix);
      }
      final byAddress = _compareV6(a.v6!, b.v6!);
      return byAddress != 0 ? byAddress : a.prefix.compareTo(b.prefix);
    });
  return IpSortResult(
    sorted: sorted,
    invalid: invalid,
    duplicates: total - sorted.length,
  );
}

/// 导出文本：一行一个地址。
String ipSortAsText(IpSortResult result) =>
    result.sorted.map((entry) => entry.label).join('\n');
