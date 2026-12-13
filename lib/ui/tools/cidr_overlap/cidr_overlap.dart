import '../../../core/ipv4.dart';

/// 两个网段的重叠关系。
String overlapRelation(Cidr a, Cidr b) {
  if (a.network == b.network && a.prefix == b.prefix) return 'equal';
  if (a.network <= b.network && b.broadcast <= a.broadcast) return 'contains';
  if (b.network <= a.network && a.broadcast <= b.broadcast) return 'contained';
  return 'partial';
}

/// 网段重叠检测的结果。
class OverlapReport {
  const OverlapReport({
    required this.entries,
    required this.invalid,
    required this.groups,
    required this.pairs,
  });

  /// 解析成功的网段（按网段地址排序）。
  final List<Cidr> entries;

  /// 无法解析的行。
  final List<String> invalid;

  /// 互相重叠的网段分组（每组至少两个成员，组间互不重叠）。
  final List<List<Cidr>> groups;

  /// 所有重叠的组合。
  final List<({Cidr a, Cidr b})> pairs;

  bool get hasOverlap => groups.isNotEmpty;
}

/// 检测一批 CIDR 之间的重叠，并按「互相连通的冲突」分组。
OverlapReport buildOverlapReport(String text) {
  final entries = <Cidr>[];
  final invalid = <String>[];
  final seen = <String>{};
  for (final raw in text.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final cidr = parseCidr(line);
    if (cidr == null) {
      invalid.add(line);
      continue;
    }
    final normalized = Cidr(cidr.network, cidr.prefix);
    if (seen.add(normalized.label)) entries.add(normalized);
  }
  entries.sort((a, b) {
    final byNetwork = a.network.compareTo(b.network);
    return byNetwork != 0 ? byNetwork : a.prefix.compareTo(b.prefix);
  });

  final pairs = <({Cidr a, Cidr b})>[];
  final parent = List<int>.generate(entries.length, (index) => index);

  int find(int index) {
    var root = index;
    while (parent[root] != root) {
      root = parent[root];
    }
    var current = index;
    while (parent[current] != root) {
      final next = parent[current];
      parent[current] = root;
      current = next;
    }
    return root;
  }

  void union(int a, int b) {
    final rootA = find(a);
    final rootB = find(b);
    if (rootA != rootB) parent[rootB] = rootA;
  }

  for (var i = 0; i < entries.length; i++) {
    for (var j = i + 1; j < entries.length; j++) {
      if (entries[i].overlaps(entries[j])) {
        pairs.add((a: entries[i], b: entries[j]));
        union(i, j);
      }
    }
  }

  final grouped = <int, List<Cidr>>{};
  for (var i = 0; i < entries.length; i++) {
    final root = find(i);
    grouped.putIfAbsent(root, () => <Cidr>[]).add(entries[i]);
  }
  final groups = grouped.values.where((group) => group.length > 1).toList()
    ..sort((a, b) => b.length.compareTo(a.length));

  return OverlapReport(
    entries: entries,
    invalid: invalid,
    groups: groups,
    pairs: pairs,
  );
}

/// 导出报告（纯文本，方便贴进工单）。
String overlapReportAsText(OverlapReport report) {
  final buffer = StringBuffer()
    ..writeln('CIDR overlap report')
    ..writeln('entries: ${report.entries.length}')
    ..writeln('conflict groups: ${report.groups.length}')
    ..writeln();
  for (final (index, group) in report.groups.indexed) {
    buffer.writeln('Group ${index + 1}');
    for (final cidr in group) {
      buffer.writeln('  ${cidr.label}');
    }
  }
  if (report.pairs.isNotEmpty) {
    buffer
      ..writeln()
      ..writeln('Pairs');
    for (final pair in report.pairs) {
      buffer.writeln(
        '  ${pair.a.label} <-> ${pair.b.label} (${overlapRelation(pair.a, pair.b)})',
      );
    }
  }
  if (report.invalid.isNotEmpty) {
    buffer
      ..writeln()
      ..writeln('Invalid');
    for (final line in report.invalid) {
      buffer.writeln('  $line');
    }
  }
  return buffer.toString().trimRight();
}
