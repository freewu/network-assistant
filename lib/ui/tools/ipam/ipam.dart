/// IPAM 地址规划器的计算部分（纯 Dart）。
library;

import '../../../core/ipv4.dart';

/// 一条分配记录。
class IpamAllocationRow {
  const IpamAllocationRow({
    required this.name,
    required this.input,
    required this.cidr,
    required this.prefix,
    required this.start,
    required this.end,
    required this.size,
    required this.valid,
    required this.insideBase,
    required this.overlap,
    required this.note,
  });

  final String name;
  final String input;
  final String cidr;
  final int prefix;
  final int start;
  final int end;
  final int size;
  final bool valid;
  final bool insideBase;
  final bool overlap;
  final String note;
}

/// 一段空闲地址范围。
class IpamFreeRange {
  const IpamFreeRange({
    required this.start,
    required this.end,
    required this.size,
  });

  final String start;
  final String end;
  final int size;
}

/// 基础网段信息。
class IpamBaseInfo {
  const IpamBaseInfo({
    required this.cidr,
    required this.prefix,
    required this.start,
    required this.end,
    required this.size,
  });

  final String cidr;
  final int prefix;
  final int start;
  final int end;
  final int size;
}

/// 重叠的一对网段。
class IpamOverlap {
  const IpamOverlap(this.a, this.b);

  final String a;
  final String b;
}

/// IPAM 规划结果。
class IpamPlanResult {
  const IpamPlanResult({
    required this.base,
    required this.allocations,
    required this.freeRanges,
    required this.allocatedSize,
    required this.freeSize,
    required this.utilizationPercent,
    required this.overlaps,
    required this.nextFree,
    required this.nextPrefix,
    required this.invalidLines,
    this.error,
  });

  final IpamBaseInfo? base;
  final List<IpamAllocationRow> allocations;
  final List<IpamFreeRange> freeRanges;
  final int allocatedSize;
  final int freeSize;
  final double utilizationPercent;
  final List<IpamOverlap> overlaps;
  final String? nextFree;
  final int nextPrefix;
  final List<String> invalidLines;
  final String? error;
}

/// 示例输入。
const String kIpamSampleBase = '10.0.0.0/16';
const String kIpamSampleAllocations = '''web 10.0.0.0/24
web-dr 10.0.0.128/25
db 10.0.1.0/24
office 10.0.2.0/25
outside 192.168.1.0/24''';
const int kIpamSampleNextPrefix = 24;

/// 常用前缀预设。
const List<int> kIpamPrefixes = <int>[16, 20, 22, 24, 25, 26, 28];

/// 解析单行 `名称 CIDR` 或 `CIDR`。
({String name, String cidr})? parseAllocationLine(String line) {
  final parts = line.trim().split(RegExp(r'\s+'))
    ..removeWhere((part) => part.isEmpty);
  if (parts.isEmpty) return null;
  if (parts.length == 1) {
    return (name: parts[0], cidr: parts[0]);
  }
  return (name: parts[0], cidr: parts.sublist(1).join(' '));
}

/// 计算 IPAM 分配情况、空闲范围与下一个可用子网。
IpamPlanResult planIpam(String baseCidr, String allocText, int nextPrefix) {
  final nextPrefixSafe = nextPrefix < 0
      ? 0
      : nextPrefix > 32
      ? 32
      : nextPrefix;
  final bp = parseCidr(baseCidr);
  IpamPlanResult empty() => IpamPlanResult(
    base: null,
    allocations: const <IpamAllocationRow>[],
    freeRanges: const <IpamFreeRange>[],
    allocatedSize: 0,
    freeSize: 0,
    utilizationPercent: 0,
    overlaps: const <IpamOverlap>[],
    nextFree: null,
    nextPrefix: nextPrefixSafe,
    invalidLines: const <String>[],
    error: 'invalidBase',
  );
  if (bp == null) return empty();
  final baseStart = bp.network;
  final baseEnd = bp.broadcast;
  final bpTotal = totalAddresses(bp.prefix);
  final base = IpamBaseInfo(
    cidr: bp.label,
    prefix: bp.prefix,
    start: baseStart,
    end: baseEnd,
    size: bpTotal,
  );
  final allocations = <IpamAllocationRow>[];
  final invalidLines = <String>[];
  final overlaps = <IpamOverlap>[];
  final validRanges = <IpamAllocationRow>[];
  for (final raw in allocText.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final parsed = parseAllocationLine(line);
    if (parsed == null) {
      invalidLines.add(line);
      continue;
    }
    final parsedCidr = parseCidr(parsed.cidr);
    if (parsedCidr == null) {
      invalidLines.add(line);
      allocations.add(
        IpamAllocationRow(
          name: parsed.name,
          input: line,
          cidr: '',
          prefix: 0,
          start: 0,
          end: 0,
          size: 0,
          valid: false,
          insideBase: false,
          overlap: false,
          note: 'invalid',
        ),
      );
      continue;
    }
    final start = parsedCidr.network;
    final end = parsedCidr.broadcast;
    final insideBase = start >= baseStart && end <= baseEnd;
    final row = IpamAllocationRow(
      name: parsed.name,
      input: line,
      cidr: parsedCidr.label,
      prefix: parsedCidr.prefix,
      start: start,
      end: end,
      size: end - start + 1,
      valid: true,
      insideBase: insideBase,
      overlap: false,
      note: insideBase ? 'ok' : 'outside',
    );
    if (insideBase) {
      var overlap = false;
      for (final other in validRanges) {
        if (start <= other.end && other.start <= end) {
          overlap = true;
          overlaps.add(IpamOverlap(other.cidr, parsedCidr.label));
        }
      }
      final effective = IpamAllocationRow(
        name: row.name,
        input: row.input,
        cidr: row.cidr,
        prefix: row.prefix,
        start: row.start,
        end: row.end,
        size: row.size,
        valid: row.valid,
        insideBase: row.insideBase,
        overlap: overlap,
        note: row.note,
      );
      validRanges.add(effective);
      allocations.add(effective);
    } else {
      allocations.add(row);
    }
  }
  // 合并已分配范围以计算空闲区间
  final sorted = [...validRanges]..sort((a, b) => a.start.compareTo(b.start));
  final merged = <({int start, int end})>[];
  for (final row in sorted) {
    if (merged.isNotEmpty && row.start <= merged.last.end + 1) {
      final last = merged.removeLast();
      merged.add((
        start: last.start,
        end: row.end > last.end ? row.end : last.end,
      ));
    } else {
      merged.add((start: row.start, end: row.end));
    }
  }
  var allocatedSize = 0;
  for (final range in merged) {
    allocatedSize += range.end - range.start + 1;
  }
  final freeRanges = <IpamFreeRange>[];
  var cursor = baseStart;
  for (final range in merged) {
    if (range.start > cursor) {
      final end = range.start - 1;
      freeRanges.add(
        IpamFreeRange(
          start: formatIpv4(cursor),
          end: formatIpv4(end),
          size: end - cursor + 1,
        ),
      );
    }
    if (range.end + 1 > cursor) cursor = range.end + 1;
  }
  if (cursor <= baseEnd) {
    freeRanges.add(
      IpamFreeRange(
        start: formatIpv4(cursor),
        end: formatIpv4(baseEnd),
        size: baseEnd - cursor + 1,
      ),
    );
  }
  final freeSize = bpTotal - allocatedSize;
  String? nextFree;
  if (nextPrefixSafe >= bp.prefix) {
    final blockSize = totalAddresses(nextPrefixSafe);
    for (final range in freeRanges) {
      final rs = parseIpv4(range.start);
      final re = parseIpv4(range.end);
      if (rs == null || re == null) continue;
      final aligned = ((rs + blockSize - 1) ~/ blockSize) * blockSize;
      if (aligned + blockSize - 1 <= re) {
        nextFree = '${formatIpv4(aligned)}/$nextPrefixSafe';
        break;
      }
    }
  }
  return IpamPlanResult(
    base: base,
    allocations: allocations,
    freeRanges: freeRanges,
    allocatedSize: allocatedSize,
    freeSize: freeSize,
    utilizationPercent: bpTotal == 0 ? 0 : allocatedSize / bpTotal * 100,
    overlaps: overlaps,
    nextFree: nextFree,
    nextPrefix: nextPrefixSafe,
    invalidLines: invalidLines,
  );
}
