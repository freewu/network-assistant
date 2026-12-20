/// AS 号校验的计算部分（纯 Dart）。
library;

/// AS 号类型。
enum AsKind { public, private, reserved, documentation, invalid }

/// 一条校验记录。
class AsRow {
  const AsRow({
    required this.raw,
    required this.valid,
    required this.asn,
    required this.kind,
    required this.asplain,
    required this.asdot,
    required this.noteKey,
  });

  final String raw;
  final bool valid;
  final int? asn;
  final AsKind kind;
  final String asplain;
  final String asdot;

  /// 说明文案在文案表里的键。
  final String noteKey;
}

/// 批量校验结果。
class AsBatchResult {
  const AsBatchResult({
    required this.rows,
    required this.valid,
    required this.invalid,
    required this.privateCount,
  });

  final List<AsRow> rows;
  final int valid;
  final int invalid;
  final int privateCount;
}

/// 示例输入。
const String kAsSample =
    '65001\nAS64512\n23456\n4200000000\n1.10\n4294967295\n99999999999';

const int _asMax = 0xFFFFFFFF;

/// 解析 AS 号：支持 1234 / AS1234 / asdot (1.10)。
int? parseAsn(String raw) {
  var text = raw.trim().toUpperCase();
  if (text.isEmpty) return null;
  if (text.startsWith('AS') &&
      !text.startsWith('AS.') &&
      !text.startsWith('AS-')) {
    text = text.substring(2);
  }
  if (RegExp(r'^\d+$').hasMatch(text)) {
    final value = int.tryParse(text);
    if (value == null || value < 0 || value > _asMax) return null;
    return value;
  }
  final dot = RegExp(r'^(\d+)\.(\d+)$').firstMatch(text);
  if (dot != null) {
    final hi = int.parse(dot.group(1)!);
    final lo = int.parse(dot.group(2)!);
    if (hi < 0 || hi > 65535 || lo < 0 || lo > 65535) return null;
    return hi * 65536 + lo;
  }
  return null;
}

/// asn 转 asdot（high.low）。
String toAsdot(int asn) => '${asn ~/ 65536}.${asn % 65536}';

/// 校验单个 AS 号。
AsRow checkAsn(String raw) {
  final trimmed = raw.trim();
  final asn = parseAsn(trimmed);
  AsRow build(AsKind kind, String noteKey, {bool valid = false}) => AsRow(
    raw: trimmed,
    valid: valid,
    asn: asn,
    kind: kind,
    asplain: asn == null ? '' : '$asn',
    asdot: asn == null ? '' : toAsdot(asn),
    noteKey: noteKey,
  );
  if (asn == null) return build(AsKind.invalid, 'noteInvalid');
  if (asn == 0) return build(AsKind.reserved, 'noteAs0');
  if (asn == 23456) return build(AsKind.reserved, 'noteAs23456');
  if (asn == _asMax) return build(AsKind.reserved, 'noteAsMax');
  if (asn >= 64512 && asn <= 65534) {
    return build(AsKind.private, 'notePrivate16', valid: true);
  }
  if (asn >= 64496 && asn <= 64511) {
    return build(AsKind.documentation, 'noteDoc16', valid: true);
  }
  if (asn == 65535) return build(AsKind.reserved, 'noteReserved');
  if (asn >= 65536 && asn <= 65551) {
    return build(AsKind.documentation, 'noteDoc32', valid: true);
  }
  if (asn >= 4200000000 && asn <= 4294967294) {
    return build(AsKind.private, 'notePrivate32', valid: true);
  }
  if (asn >= 65536) return build(AsKind.public, 'notePublic32', valid: true);
  return build(AsKind.public, 'notePublic16', valid: true);
}

/// 批量校验。
AsBatchResult checkAsBatch(String text) {
  final tokens = text
      .split(RegExp(r'[\s,;]+'))
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty);
  final rows = tokens.map(checkAsn).toList();
  return AsBatchResult(
    rows: rows,
    valid: rows.where((row) => row.valid).length,
    invalid: rows
        .where(
          (row) => row.kind == AsKind.invalid || row.kind == AsKind.reserved,
        )
        .length,
    privateCount: rows.where((row) => row.kind == AsKind.private).length,
  );
}

/// 生成 BGP 配置参考（Cisco / 华为）。
String buildBgpConfig(int asn, String peerIp, String vendor) {
  if (vendor == 'cisco') {
    return [
      'router bgp $asn',
      ' bgp router-id $peerIp',
      ' neighbor $peerIp remote-as $asn',
      ' network 203.0.113.0 mask 255.255.255.0',
    ].join('\n');
  }
  return [
    'bgp $asn',
    ' router-id $peerIp',
    ' peer $peerIp as-number $asn',
    ' network 203.0.113.0 255.255.255.0',
  ].join('\n');
}
