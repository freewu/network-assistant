import '../../../core/ipv4.dart';

/// 「掩码互转」的两个 tab：单个转换 / 批量转换。
const int kMaskToolTabCount = 2;

/// 一种掩码写法的解析结果。
class MaskInfo {
  const MaskInfo({required this.prefix, required this.inputKind});

  /// 前缀长度 0 ~ 32。
  final int prefix;

  /// 输入被识别成了哪种写法（`prefix` / `mask` / `wildcard` / `cidr`）。
  final String inputKind;

  int get mask => maskForPrefix(prefix);
  int get wildcard => wildcardForMask(mask);
  String get maskText => formatIpv4(mask);
  String get wildcardText => formatIpv4(wildcard);
  String get cidrText => '/$prefix';
  String get maskBinary => ipv4BinaryGrouped(mask);
}

/// 解析一行掩码输入，支持：
///
/// - 前缀：`24`、`/24`
/// - 点分掩码：`255.255.255.0`
/// - 反掩码：`0.0.0.255`
/// - 带地址的 CIDR：`192.168.1.0/26`
///
/// 点分写法优先按掩码理解，不是连续 1 时再按反掩码理解；都不合法返回 null。
MaskInfo? parseMaskInput(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return null;

  if (trimmed.contains('/')) {
    final cidr = parseCidr(trimmed);
    if (cidr != null) return MaskInfo(prefix: cidr.prefix, inputKind: 'cidr');
    // `255.255.255.0/24` 这类不常见写法也接受
    final slash = trimmed.indexOf('/');
    final left = trimmed.substring(0, slash);
    final right = trimmed.substring(slash + 1);
    final prefix = parseMask(right);
    if (prefix == null) return null;
    final asMask = parseIpv4(left);
    if (asMask != null) {
      final fromMask = prefixForMaskValue(asMask);
      if (fromMask != null) {
        return MaskInfo(prefix: fromMask, inputKind: 'mask');
      }
    }
    return MaskInfo(prefix: prefix, inputKind: 'prefix');
  }

  final numeric = int.tryParse(trimmed);
  if (numeric != null && !trimmed.contains('.')) {
    if (!isValidPrefix(numeric)) return null;
    return MaskInfo(prefix: numeric, inputKind: 'prefix');
  }

  final value = parseIpv4(trimmed);
  if (value == null) return null;
  final fromMask = prefixForMaskValue(value);
  if (fromMask != null) return MaskInfo(prefix: fromMask, inputKind: 'mask');
  final fromWildcard = prefixForMaskValue(~value & 0xFFFFFFFF);
  if (fromWildcard != null) {
    return MaskInfo(prefix: fromWildcard, inputKind: 'wildcard');
  }
  return null;
}

/// 批量转换的一行结果。
class MaskBatchRow {
  const MaskBatchRow({
    required this.input,
    required this.info,
    required this.error,
  });

  final String input;

  /// 解析成功时的掩码信息，失败时为 null。
  final MaskInfo? info;

  /// 失败原因（`address` / `wildcard` / `mask` / `empty`，由页面翻译）。
  final String? error;

  bool get ok => info != null;
}

/// 批量转换：逐行解析，空行与 `#` 注释跳过，重复项保留但标记。
List<MaskBatchRow> parseMaskBatch(String text) {
  final rows = <MaskBatchRow>[];
  for (final raw in text.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final info = parseMaskInput(line);
    rows.add(
      MaskBatchRow(
        input: line,
        info: info,
        error: info == null ? 'invalid' : null,
      ),
    );
  }
  return rows;
}

/// 批量结果的导出文本（每行 `输入<TAB>掩码<TAB>反掩码<TAB>CIDR`）。
String maskBatchAsText(List<MaskBatchRow> rows) => [
  for (final row in rows)
    if (row.info != null)
      '${row.input}\t${row.info!.maskText}\t${row.info!.wildcardText}'
          '\t/${row.info!.prefix}'
    else
      '${row.input}\t-\t-\t-',
].join('\n');
