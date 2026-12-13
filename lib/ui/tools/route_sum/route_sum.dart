import '../../../core/ipv4.dart';

/// 路由汇总的结果。
class RouteSummaryResult {
  const RouteSummaryResult({
    required this.parsed,
    required this.invalid,
    required this.collapsed,
    required this.summary,
    required this.exact,
    required this.covered,
    required this.unionSize,
  });

  /// 解析成功的原始条目。
  final List<Cidr> parsed;

  /// 无法解析的行。
  final List<String> invalid;

  /// 去掉被其它条目包含的条目后的列表。
  final List<Cidr> collapsed;

  /// 覆盖全部条目的最小网段；条目为空时为 null。
  final Cidr? summary;

  /// 汇总网段是否正好等于所有条目之并（没有多带地址）。
  final bool exact;

  /// 汇总网段包含的地址数。
  final int covered;

  /// 所有条目实际占用的地址数（按并集算）。
  final int unionSize;

  /// 汇总后多带进来的地址数。
  int get extra => covered - unionSize;
}

/// 汇总一组路由（每行一个 CIDR）。
RouteSummaryResult summarizeRoutes(String text) {
  final parsed = <Cidr>[];
  final invalid = <String>[];
  for (final raw in text.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final cidr = parseCidr(line);
    if (cidr == null) {
      invalid.add(line);
    } else {
      parsed.add(Cidr(cidr.network, cidr.prefix));
    }
  }
  // 去重并排序
  final unique = <String, Cidr>{};
  for (final cidr in parsed) {
    unique[cidr.label] = cidr;
  }
  final sorted = unique.values.toList()
    ..sort((a, b) {
      final byNetwork = a.network.compareTo(b.network);
      return byNetwork != 0 ? byNetwork : a.prefix.compareTo(b.prefix);
    });

  // 去掉被包含的条目
  final collapsed = <Cidr>[];
  for (final cidr in sorted) {
    if (collapsed.any(
      (kept) =>
          kept.network <= cidr.network && cidr.broadcast <= kept.broadcast,
    )) {
      continue;
    }
    collapsed.add(cidr);
  }

  if (collapsed.isEmpty) {
    return RouteSummaryResult(
      parsed: parsed,
      invalid: invalid,
      collapsed: collapsed,
      summary: null,
      exact: false,
      covered: 0,
      unionSize: 0,
    );
  }

  // 合并区间算并集大小
  var unionSize = 0;
  var currentStart = collapsed.first.network;
  var currentEnd = collapsed.first.broadcast;
  for (final cidr in collapsed.skip(1)) {
    if (cidr.network <= currentEnd + 1) {
      if (cidr.broadcast > currentEnd) currentEnd = cidr.broadcast;
    } else {
      unionSize += currentEnd - currentStart + 1;
      currentStart = cidr.network;
      currentEnd = cidr.broadcast;
    }
  }
  unionSize += currentEnd - currentStart + 1;

  final minNetwork = collapsed.first.network;
  final maxBroadcast = collapsed
      .map((cidr) => cidr.broadcast)
      .reduce((a, b) => a > b ? a : b);
  var prefix = 0;
  while (prefix < 32 &&
      (minNetwork >> (31 - prefix)) & 1 ==
          (maxBroadcast >> (31 - prefix)) & 1) {
    prefix++;
  }
  final summary = Cidr(minNetwork, prefix);
  return RouteSummaryResult(
    parsed: parsed,
    invalid: invalid,
    collapsed: collapsed,
    summary: summary,
    exact: summary.network == minNetwork && summary.broadcast == maxBroadcast,
    covered: summary.broadcast - summary.network + 1,
    unionSize: unionSize,
  );
}

/// 汇总结果的导出文本：一行一个汇总条目（含被包含的原始条目说明）。
String routeSummaryAsText(RouteSummaryResult result) => [
  if (result.summary != null) result.summary!.label,
  for (final cidr in result.collapsed) cidr.label,
].join('\n');
