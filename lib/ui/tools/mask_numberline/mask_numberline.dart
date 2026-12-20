/// 掩码数轴可视化的计算部分（纯 Dart）。
library;

import '../../../core/ipv4.dart';

/// 数轴上的一个子网段。
class NumberlineSegment {
  const NumberlineSegment({
    required this.index,
    required this.start,
    required this.end,
    required this.isCurrent,
  });

  final int index;
  final String start;
  final String end;
  final bool isCurrent;
}

/// 一次数轴计算结果。
class MaskNumberlineResult {
  const MaskNumberlineResult({
    required this.ip,
    required this.prefix,
    required this.mask,
    required this.blockSize,
    required this.network,
    required this.broadcast,
    required this.parentPrefix,
    required this.parentStart,
    required this.parentEnd,
    required this.parentSize,
    required this.segments,
    required this.ipPositionPercent,
    required this.cutBitPosition,
  });

  final String ip;
  final int prefix;
  final String mask;
  final int blockSize;
  final String network;
  final String broadcast;
  final int parentPrefix;
  final String parentStart;
  final String parentEnd;
  final int parentSize;
  final List<NumberlineSegment> segments;
  final double ipPositionPercent;
  final int? cutBitPosition;
}

int _pow2(int exponent) => 1 << exponent;

/// 计算数轴信息：父网段（/prefix-1）被当前掩码对半切成 2 个子网。
MaskNumberlineResult? calcNumberline(String ipText, int? prefix) {
  final ip = parseIpv4(ipText.trim());
  if (ip == null) return null;
  if (prefix == null || !isValidPrefix(prefix)) return null;
  final network = networkOf(ip, prefix);
  final parentPrefix = prefix == 0 ? 0 : prefix - 1;
  final parentMask = maskForPrefix(parentPrefix);
  final parentStart = ip & parentMask;
  final parentSize = _pow2(32 - parentPrefix);
  final parentEnd = parentStart + parentSize - 1;
  final segments = <NumberlineSegment>[];
  if (prefix == 0) {
    segments.add(
      NumberlineSegment(
        index: 0,
        start: formatIpv4(parentStart),
        end: formatIpv4(parentEnd),
        isCurrent: true,
      ),
    );
  } else {
    final half = parentSize ~/ 2;
    for (var i = 0; i < 2; i++) {
      final start = parentStart + i * half;
      final end = start + half - 1;
      segments.add(
        NumberlineSegment(
          index: i,
          start: formatIpv4(start),
          end: formatIpv4(end),
          isCurrent: start == network,
        ),
      );
    }
  }
  return MaskNumberlineResult(
    ip: formatIpv4(ip),
    prefix: prefix,
    mask: formatIpv4(maskForPrefix(prefix)),
    blockSize: _pow2(32 - prefix),
    network: formatIpv4(network),
    broadcast: formatIpv4(broadcastOf(ip, prefix)),
    parentPrefix: parentPrefix,
    parentStart: formatIpv4(parentStart),
    parentEnd: formatIpv4(parentEnd),
    parentSize: parentSize,
    segments: segments,
    ipPositionPercent: (ip - parentStart) / parentSize * 100,
    cutBitPosition: prefix == 0 ? null : 32 - prefix + 1,
  );
}

/// 前缀下每一位的掩码示意（1=网络位，0=主机位）。
String maskBitStrip(int prefix) {
  final ones = prefix.clamp(0, 32);
  return '${List<String>.filled(ones, '1').join()}'
      '${List<String>.filled(32 - ones, '0').join()}';
}

/// 快速前缀按钮。
const List<int> kNumberlinePrefixes = <int>[8, 16, 24, 26, 30];
