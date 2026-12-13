import '../../../core/ipv4.dart';

/// 列表最多展示多少个子网（再多就让用户去复制文本）。
const int kSubnetSplitMaxRows = 512;

/// 等分成子网的结果。
class SubnetSplit {
  const SubnetSplit({
    required this.base,
    required this.newPrefix,
    required this.count,
    required this.subnets,
    required this.truncated,
  });

  /// 输入的原始网段（已按前缀对齐）。
  final Cidr base;

  /// 划分后的前缀长度。
  final int newPrefix;

  /// 子网总数。
  final int count;

  /// 前若干个（最多 [kSubnetSplitMaxRows] 个）子网。
  final List<Cidr> subnets;

  /// 是否因为数量太多被截断。
  final bool truncated;

  int get hostsPerSubnet => usableHosts(newPrefix);
}

/// 把 [cidrText] 等分成 `newPrefix` 长度的子网。
///
/// 新前缀必须比原前缀长；子网数量超过 2^20 时返回 null（再细分没有意义）。
SubnetSplit? splitSubnet(String cidrText, String newPrefixText) {
  final base = parseCidr(cidrText);
  if (base == null) return null;
  final newPrefix = parseMask(newPrefixText);
  if (newPrefix == null || newPrefix <= base.prefix) return null;
  final bits = newPrefix - base.prefix;
  if (bits > 20) return null;
  final count = 1 << bits;
  final step = 1 << (32 - newPrefix);
  final start = base.network;
  final rows = <Cidr>[];
  for (var i = 0; i < count && i < kSubnetSplitMaxRows; i++) {
    rows.add(Cidr(start + i * step, newPrefix));
  }
  return SubnetSplit(
    base: Cidr(start, base.prefix),
    newPrefix: newPrefix,
    count: count,
    subnets: rows,
    truncated: count > rows.length,
  );
}

/// 导出文本：每行 `序号<TAB>网段<TAB>可用范围<TAB>主机数`。
String subnetSplitAsText(SubnetSplit split) {
  final buffer = StringBuffer();
  for (final (index, subnet) in split.subnets.indexed) {
    final first = subnet.prefix >= 31 ? subnet.network : subnet.network + 1;
    final last = subnet.prefix >= 31 ? subnet.broadcast : subnet.broadcast - 1;
    buffer.writeln(
      '${index + 1}\t${subnet.label}\t'
      '${formatIpv4(first)}-${formatIpv4(last)}\t'
      '${usableHosts(subnet.prefix)}',
    );
  }
  return buffer.toString().trimRight();
}
