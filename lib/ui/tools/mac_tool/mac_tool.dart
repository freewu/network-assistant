import '../../../core/ipv6.dart';

/// MAC 地址的解析结果与各种写法。
class MacInfo {
  const MacInfo(this.bytes);

  /// 6 个字节。
  final List<int> bytes;

  /// `aa:bb:cc:dd:ee:ff`
  String get colon => _join(':');

  /// `aa-bb-cc-dd-ee-ff`
  String get hyphen => _join('-');

  /// `aabb.ccdd.eeff`（Cisco 写法）
  String get cisco => [
    for (var i = 0; i < 6; i += 2)
      bytes[i].toRadixString(16).padLeft(2, '0') +
          bytes[i + 1].toRadixString(16).padLeft(2, '0'),
  ].join('.');

  /// `aabbccddeeff`
  String get plain => _join('');

  /// 48 位二进制，每 8 位一组。
  String get binary => [
    for (final byte in bytes) byte.toRadixString(2).padLeft(8, '0'),
  ].join(' ');

  /// OUI（前三字节，厂商编号）。
  String get oui => bytes
      .take(3)
      .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
      .join(':')
      .toUpperCase();

  /// 第二位是「本地管理」标志（1 表示本地管理，0 表示全球唯一）。
  bool get isLocallyAdministered => (bytes[0] & 0x02) != 0;

  /// 组播 / 广播标志（第一字节最低位）。
  bool get isMulticast => (bytes[0] & 0x01) != 0;

  bool get isBroadcast => bytes.every((byte) => byte == 0xFF);

  /// 由 MAC 推出的 EUI-64 接口标识（插入 FFFE 并翻转 U/L 位）。
  String get eui64InterfaceId {
    final first = bytes[0] ^ 0x02;
    final groups = <int>[
      (first << 8) | bytes[1],
      (bytes[2] << 8) | 0xFF,
      (0xFE << 8) | bytes[3],
      (bytes[4] << 8) | bytes[5],
    ];
    return groups
        .map((group) => group.toRadixString(16).padLeft(4, '0'))
        .join(':');
  }

  /// 链路本地地址 `fe80::<EUI-64>`。
  String get eui64LinkLocal {
    final first = bytes[0] ^ 0x02;
    final groups = <int>[
      0xFE80,
      0,
      0,
      0,
      (first << 8) | bytes[1],
      (bytes[2] << 8) | 0xFF,
      (0xFE << 8) | bytes[3],
      (bytes[4] << 8) | bytes[5],
    ];
    return formatIpv6(groups);
  }

  String _join(String separator) => bytes
      .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
      .join(separator);
}

/// 解析 MAC 地址，支持冒号 / 横线 / 点 / 无分隔四种写法。
MacInfo? parseMac(String text) {
  final trimmed = text.trim().toLowerCase();
  if (trimmed.isEmpty) return null;
  final hex = trimmed.replaceAll(RegExp(r'[^0-9a-f]'), '');
  if (hex.length != 12) return null;
  final bytes = <int>[];
  for (var i = 0; i < 12; i += 2) {
    final byte = int.tryParse(hex.substring(i, i + 2), radix: 16);
    if (byte == null) return null;
    bytes.add(byte);
  }
  return MacInfo(bytes);
}
