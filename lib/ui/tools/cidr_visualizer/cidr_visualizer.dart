/// CIDR 地址空间可视化的计算部分（纯 Dart）。
library;

import 'dart:ui';

import '../../../core/ipv4.dart';

/// 色块与网段的配色（固定顺序循环）。
const List<Color> kCidrColors = <Color>[
  Color(0xFF1677FF),
  Color(0xFF13C2C2),
  Color(0xFF52C41A),
  Color(0xFFFAAD14),
  Color(0xFFEB2F96),
  Color(0xFF722ED1),
  Color(0xFFFA541C),
  Color(0xFF2F54EB),
];

/// 地址空间里的一个色块。
class CidrBar {
  const CidrBar({
    required this.index,
    required this.cidr,
    required this.prefix,
    required this.start,
    required this.end,
    required this.size,
    required this.leftPercent,
    required this.widthPercent,
    required this.overlapWith,
    required this.colorIndex,
  });

  final int index;
  final String cidr;
  final int prefix;
  final int start;
  final int end;
  final int size;
  final double leftPercent;
  final double widthPercent;

  /// 与之重叠的其它色块下标。
  final List<int> overlapWith;
  final int colorIndex;
}

/// 一对重叠网段。
class OverlapPair {
  const OverlapPair({
    required this.a,
    required this.b,
    required this.overlapStart,
    required this.overlapEnd,
    required this.overlapSize,
  });

  final String a;
  final String b;
  final String overlapStart;
  final String overlapEnd;
  final int overlapSize;
}

/// 一次可视化结果。
class CidrVisualizeResult {
  const CidrVisualizeResult({
    required this.bars,
    required this.invalid,
    required this.spanStart,
    required this.spanEnd,
    required this.spanSize,
    required this.totalAssigned,
    required this.unionSize,
    required this.overlapSize,
    required this.overlapPairs,
    required this.utilizationPercent,
    required this.overlapPercent,
  });

  final List<CidrBar> bars;
  final List<String> invalid;
  final String spanStart;
  final String spanEnd;
  final int spanSize;
  final int totalAssigned;
  final int unionSize;
  final int overlapSize;
  final List<OverlapPair> overlapPairs;
  final double utilizationPercent;
  final double overlapPercent;
}

/// 示例输入。
const String kCidrVisSample =
    '192.168.0.0/24\n'
    '192.168.0.128/25\n'
    '192.168.1.0/24\n'
    '192.168.1.128/25\n'
    '192.168.2.0/24';

class _Parsed {
  const _Parsed(this.cidr, this.start, this.end, this.size);

  final String cidr;
  final int start;
  final int end;
  final int size;
}

/// 计算各 CIDR 色块位置与重叠统计。
CidrVisualizeResult visualizeCidrs(String text) {
  final tokens = text
      .split(RegExp(r'[\s,;]+'))
      .map((token) => token.trim())
      .where((token) => token.isNotEmpty);
  final invalid = <String>[];
  final parsed = <_Parsed>[];
  for (final token in tokens) {
    final cidr = parseCidr(token);
    if (cidr == null) {
      invalid.add(token);
      continue;
    }
    final start = cidr.network;
    final end = cidr.broadcast;
    parsed.add(_Parsed(cidr.label, start, end, end - start + 1));
  }
  if (parsed.isEmpty) {
    return CidrVisualizeResult(
      bars: const <CidrBar>[],
      invalid: invalid,
      spanStart: '',
      spanEnd: '',
      spanSize: 0,
      totalAssigned: 0,
      unionSize: 0,
      overlapSize: 0,
      overlapPairs: const <OverlapPair>[],
      utilizationPercent: 0,
      overlapPercent: 0,
    );
  }
  var minStart = parsed.first.start;
  var maxEnd = parsed.first.end;
  for (final item in parsed) {
    if (item.start < minStart) minStart = item.start;
    if (item.end > maxEnd) maxEnd = item.end;
  }
  final spanSize = maxEnd - minStart + 1;
  final sorted = <_Parsed>[...parsed]
    ..sort((a, b) {
      final byStart = a.start.compareTo(b.start);
      return byStart != 0 ? byStart : b.size.compareTo(a.size);
    });
  final bars = <CidrBar>[
    for (final (index, item) in sorted.indexed)
      CidrBar(
        index: index,
        cidr: item.cidr,
        prefix: parseCidr(item.cidr)!.prefix,
        start: item.start,
        end: item.end,
        size: item.size,
        leftPercent: (item.start - minStart) / spanSize * 100,
        widthPercent: item.size / spanSize * 100,
        overlapWith: <int>[
          for (final (otherIndex, other) in sorted.indexed)
            if (otherIndex != index &&
                item.start <= other.end &&
                other.start <= item.end)
              otherIndex,
        ],
        colorIndex: index % kCidrColors.length,
      ),
  ];
  final pairs = <OverlapPair>[];
  for (var i = 0; i < sorted.length; i++) {
    for (var j = i + 1; j < sorted.length; j++) {
      final a = sorted[i];
      final b = sorted[j];
      final start = a.start > b.start ? a.start : b.start;
      final end = a.end < b.end ? a.end : b.end;
      if (start <= end) {
        pairs.add(
          OverlapPair(
            a: a.cidr,
            b: b.cidr,
            overlapStart: formatIpv4(start),
            overlapEnd: formatIpv4(end),
            overlapSize: end - start + 1,
          ),
        );
      }
    }
  }
  // 合并区间算去重覆盖
  final merged = <List<int>>[];
  for (final item in sorted) {
    if (merged.isNotEmpty && item.start <= merged.last[1] + 1) {
      if (item.end > merged.last[1]) merged.last[1] = item.end;
    } else {
      merged.add(<int>[item.start, item.end]);
    }
  }
  final unionSize = merged.fold<int>(
    0,
    (sum, range) => sum + (range[1] - range[0] + 1),
  );
  final totalAssigned = parsed.fold<int>(0, (sum, item) => sum + item.size);
  final overlapSize = totalAssigned - unionSize;
  return CidrVisualizeResult(
    bars: bars,
    invalid: invalid,
    spanStart: formatIpv4(minStart),
    spanEnd: formatIpv4(maxEnd),
    spanSize: spanSize,
    totalAssigned: totalAssigned,
    unionSize: unionSize,
    overlapSize: overlapSize,
    overlapPairs: pairs,
    utilizationPercent: unionSize / spanSize * 100,
    overlapPercent: totalAssigned == 0 ? 0 : overlapSize / totalAssigned * 100,
  );
}
