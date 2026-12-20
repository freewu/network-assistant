/// 通配符掩码计算器的计算部分（纯 Dart）。
library;

import '../../../core/ipv4.dart';

/// 输入被识别成哪种写法。
enum MaskInputKind { prefix, mask, wildcard }

/// 一次掩码换算的结果。
class MaskConvertResult {
  const MaskConvertResult({
    required this.kind,
    required this.prefix,
    required this.subnetMask,
    required this.wildcard,
    required this.binary,
    required this.wildcardBinary,
  });

  final MaskInputKind kind;
  final int prefix;
  final String subnetMask;
  final String wildcard;
  final String binary;
  final String wildcardBinary;
}

/// 把输入解析成掩码 / 通配符 / 前缀三种写法；非法或非连续返回 null。
MaskConvertResult? convertMaskInput(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return null;
  MaskConvertResult build(MaskInputKind kind, int prefix) {
    final mask = maskForPrefix(prefix);
    final wild = wildcardForMask(mask);
    return MaskConvertResult(
      kind: kind,
      prefix: prefix,
      subnetMask: formatIpv4(mask),
      wildcard: formatIpv4(wild),
      binary: ipv4Binary(mask),
      wildcardBinary: ipv4Binary(wild),
    );
  }

  if (RegExp(r'^/?\d{1,2}$').hasMatch(text)) {
    final numeric = text.startsWith('/') ? text.substring(1) : text;
    final prefix = int.tryParse(numeric);
    if (prefix == null || !isValidPrefix(prefix)) return null;
    return build(MaskInputKind.prefix, prefix);
  }
  final value = parseIpv4(text);
  if (value == null) return null;
  final maskPrefix = prefixForMaskValue(value);
  if (maskPrefix != null) return build(MaskInputKind.mask, maskPrefix);
  final wildPrefix = prefixForMaskValue(wildcardForMask(value));
  if (wildPrefix != null) return build(MaskInputKind.wildcard, wildPrefix);
  return null;
}

/// 快速示例输入。
const List<String> kMaskPresets = <String>[
  '/24',
  '255.255.255.0',
  '0.0.0.255',
  '/30',
  '0.0.0.15',
];
