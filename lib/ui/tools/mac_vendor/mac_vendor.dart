/// MAC 地址厂商查询的纯 Dart 逻辑与数据模型。
///
/// 数据来自 IEEE OUI 标准库（https://standards-oui.ieee.org/），
/// 把 MA-L（24 位）、MA-M（28 位）、MA-S（36 位）与 IAB 四份注册表
/// 合并成一份按前缀排序的 TSV，由 `tool/export_oui.py` 生成并内置。
library;

/// 工具页的快速示例：点一下把 [mac] 填进输入框并立即查询厂商。
class MacVendorSample {
  const MacVendorSample({required this.labelKey, required this.mac});

  /// 对应 `kMacVendorStrings` 里的示例标签文案键。
  final String labelKey;

  /// 点击后填入输入框的 MAC 地址。
  final String mac;
}

/// 快速示例列表：覆盖 MA-L / MA-M / MA-S 与本地管理地址提示。
const List<MacVendorSample> kMacVendorSamples = <MacVendorSample>[
  MacVendorSample(labelKey: 'sampleApple', mac: '00:1B:63:84:45:E6'),
  MacVendorSample(labelKey: 'sampleHuawei', mac: '00:E0:FC:12:34:56'),
  MacVendorSample(labelKey: 'sampleCisco', mac: '00:1A:2F:3C:4D:5E'),
  MacVendorSample(labelKey: 'sampleNokia', mac: '0C:45:C6:40:00:01'),
  MacVendorSample(labelKey: 'sampleSiemens', mac: '00:1B:C5:07:00:01'),
  MacVendorSample(labelKey: 'sampleLocal', mac: '02:00:00:00:00:01'),
];

/// 一条 IEEE 注册记录。
class MacVendorEntry {
  const MacVendorEntry({
    required this.registry,
    required this.assignment,
    required this.organization,
    required this.address,
  });

  /// 注册表类型：MA-L / MA-M / MA-S / IAB。
  final String registry;

  /// 分配的十六进制前缀（6 / 7 / 9 位，大写）。
  final String assignment;

  /// 厂商名称。
  final String organization;

  /// 厂商地址（可能为空）。
  final String address;

  /// 前缀对应的位数：6 位十六进制是 24 位，以此类推。
  int get assignmentBits => assignment.length * 4;
}

/// 输入 MAC 地址的解析状态。
enum MacVendorInputStatus {
  /// 尚未输入。
  empty,

  /// 位数不够（可能还在输入中）。
  incomplete,

  /// 含非法字符或超过 12 位十六进制。
  invalid,

  /// 合法的 48 位 MAC 地址。
  valid,
}

/// MAC 地址输入的解析结果。
class MacVendorInput {
  const MacVendorInput._({
    required this.status,
    this.hex,
    this.normalized,
    this.isLocallyAdministered = false,
    this.isMulticast = false,
  });

  const MacVendorInput.empty() : this._(status: MacVendorInputStatus.empty);

  const MacVendorInput.incomplete()
    : this._(status: MacVendorInputStatus.incomplete);

  const MacVendorInput.invalid() : this._(status: MacVendorInputStatus.invalid);

  final MacVendorInputStatus status;

  /// 12 位大写十六进制（无分隔）。
  final String? hex;

  /// 标准冒号写法：`aa:bb:cc:dd:ee:ff`（小写）。
  final String? normalized;

  /// 第二位为 1：本地管理地址（常见于虚拟化 / 随机 MAC）。
  final bool isLocallyAdministered;

  /// 第一位为 1：组播 / 广播地址。
  final bool isMulticast;

  bool get isValid => status == MacVendorInputStatus.valid;

  /// 前三字节的 OUI，大写加冒号，如 `00:1A:2B`。
  String get ouiDisplay {
    final value = hex ?? '';
    if (value.length < 6) return '';
    return [
      value.substring(0, 2),
      value.substring(2, 4),
      value.substring(4, 6),
    ].join(':');
  }
}

/// 解析用户输入：支持冒号、横线、Cisco 点分、空格与连续 12 位十六进制。
MacVendorInput parseMacVendorInput(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return const MacVendorInput.empty();

  final hex = trimmed.replaceAll(RegExp(r'[:\-.\s]'), '').toUpperCase();
  if (hex.isEmpty) return const MacVendorInput.incomplete();
  if (!RegExp(r'^[0-9A-F]+$').hasMatch(hex)) {
    return const MacVendorInput.invalid();
  }
  if (hex.length < 12) return const MacVendorInput.incomplete();
  if (hex.length > 12) return const MacVendorInput.invalid();

  final firstByte = int.parse(hex.substring(0, 2), radix: 16);
  final octets = <String>[
    for (var i = 0; i < 12; i += 2) hex.substring(i, i + 2).toLowerCase(),
  ];
  return MacVendorInput._(
    status: MacVendorInputStatus.valid,
    hex: hex,
    normalized: octets.join(':'),
    isLocallyAdministered: (firstByte & 0x02) != 0,
    isMulticast: (firstByte & 0x01) != 0,
  );
}

/// IEEE OUI 注册表：按前缀查厂商，优先匹配更长（更具体）的前缀。
class MacVendorDatabase {
  MacVendorDatabase._(this._byPrefix, this.entryCount);

  /// 解析导出的 TSV：`assignment\tregistry\torganization\taddress`。
  factory MacVendorDatabase.fromTsv(String tsv) {
    final byPrefix = <String, List<MacVendorEntry>>{};
    var count = 0;
    for (final rawLine in tsv.split('\n')) {
      final line = rawLine.endsWith('\r')
          ? rawLine.substring(0, rawLine.length - 1)
          : rawLine;
      if (line.isEmpty) continue;
      final parts = line.split('\t');
      if (parts.length != 4) {
        throw FormatException('OUI 数据格式不正确：$line');
      }
      final assignment = parts[0].trim().toUpperCase();
      final registry = parts[1].trim();
      final organization = parts[2].trim();
      final address = parts[3].trim();
      if (assignment.isEmpty || organization.isEmpty) {
        throw FormatException('OUI 数据缺少前缀或厂商名：$line');
      }
      byPrefix
          .putIfAbsent(assignment, () => <MacVendorEntry>[])
          .add(
            MacVendorEntry(
              registry: registry,
              assignment: assignment,
              organization: organization,
              address: address,
            ),
          );
      count++;
    }
    return MacVendorDatabase._(byPrefix, count);
  }

  final Map<String, List<MacVendorEntry>> _byPrefix;

  /// 全部注册记录数。
  final int entryCount;

  /// 按 36 位 → 28 位 → 24 位顺序查找，命中更具体的前缀就停止。
  List<MacVendorEntry> lookup(String hex) {
    final key = hex.toUpperCase();
    if (key.length < 12) return const <MacVendorEntry>[];
    for (final length in const <int>[9, 7, 6]) {
      final matches = _byPrefix[key.substring(0, length)];
      if (matches != null && matches.isNotEmpty) return matches;
    }
    return const <MacVendorEntry>[];
  }
}
