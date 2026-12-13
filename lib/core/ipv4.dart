/// IPv4 相关的纯计算工具（不依赖 Flutter，可单独单元测试）。
///
/// 地址一律用无符号 32 位整数（[int]）表示，前缀长度用 0 ~ 32 的整数表示。
library;

/// 解析点分十进制 IPv4，非法返回 null。
int? parseIpv4(String text) {
  final parts = text.trim().split('.');
  if (parts.length != 4) return null;
  var value = 0;
  for (final part in parts) {
    if (part.isEmpty || part.length > 3) return null;
    for (final unit in part.codeUnits) {
      if (unit < 0x30 || unit > 0x39) return null;
    }
    final byte = int.parse(part);
    if (byte > 255) return null;
    value = (value << 8) | byte;
  }
  return value;
}

/// 是否为合法的 IPv4 地址。
bool isValidIpv4(String text) => parseIpv4(text) != null;

/// 把 32 位整数还原成点分十进制。
String formatIpv4(int value) {
  final v = value & 0xFFFFFFFF;
  return '${(v >> 24) & 0xFF}.${(v >> 16) & 0xFF}.${(v >> 8) & 0xFF}.${v & 0xFF}';
}

/// 前缀长度是否合法。
bool isValidPrefix(int prefix) => prefix >= 0 && prefix <= 32;

/// 前缀对应的子网掩码。
int maskForPrefix(int prefix) {
  final p = prefix.clamp(0, 32);
  if (p == 0) return 0;
  return (0xFFFFFFFF << (32 - p)) & 0xFFFFFFFF;
}

/// 掩码里是否只有连续的一段 1（合法子网掩码）。
bool isContiguousMask(int mask) {
  final m = mask & 0xFFFFFFFF;
  final wildcard = ~m & 0xFFFFFFFF;
  // x & (x + 1) == 0 表示 x 低位是连续的 1
  return (wildcard & (wildcard + 1)) == 0;
}

/// 掩码对应的前缀长度；掩码不连续时返回 null。
int? prefixForMaskValue(int mask) {
  if (!isContiguousMask(mask)) return null;
  var count = 0;
  for (var bit = 31; bit >= 0; bit--) {
    if ((mask >> bit) & 1 == 1) {
      count++;
    } else {
      break;
    }
  }
  return count;
}

/// 掩码对应的反掩码（通配符掩码）。
int wildcardForMask(int mask) => ~mask & 0xFFFFFFFF;

/// 解析掩码写法：`255.255.255.0` 或 `/24` 或 `24`，非法 / 不连续返回 null。
int? parseMask(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return null;
  final numeric = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;
  if (!numeric.contains('.')) {
    final prefix = int.tryParse(numeric);
    if (prefix == null || !isValidPrefix(prefix)) return null;
    return prefix;
  }
  final mask = parseIpv4(numeric);
  if (mask == null) return null;
  return prefixForMaskValue(mask);
}

/// 网段地址（主机位清零）。
int networkOf(int address, int prefix) => address & maskForPrefix(prefix);

/// 广播地址（主机位全 1）。
int broadcastOf(int address, int prefix) =>
    networkOf(address, prefix) | wildcardForMask(maskForPrefix(prefix));

/// 某个前缀下的地址总数。
int totalAddresses(int prefix) =>
    prefix >= 32 ? 1 : (1 << (32 - prefix.clamp(0, 32)));

/// 某个前缀下的可用主机数（/31 点对点按 2 个算，/32 只有 1 个）。
int usableHosts(int prefix) {
  if (prefix >= 32) return 1;
  if (prefix == 31) return 2;
  return totalAddresses(prefix) - 2;
}

/// 一批 CIDR：`192.168.1.10/24`、`192.168.1.0 255.255.255.0`、
/// `192.168.1.0/255.255.255.0`、纯 `192.168.1.1`（按 /32）都认。
class Cidr {
  const Cidr(this.address, this.prefix);

  /// 输入里的原始地址（保留主机位）。
  final int address;

  /// 前缀长度 0 ~ 32。
  final int prefix;

  int get network => networkOf(address, prefix);
  int get broadcast => broadcastOf(address, prefix);
  int get mask => maskForPrefix(prefix);
  String get networkText => formatIpv4(network);

  /// `192.168.1.0/24` 形式的规范写法。
  String get label => '$networkText/$prefix';

  /// 与另一个网段是否有重叠（含包含关系）。
  bool overlaps(Cidr other) =>
      network <= other.broadcast && other.network <= broadcast;

  @override
  bool operator ==(Object other) =>
      other is Cidr && other.network == network && other.prefix == prefix;

  @override
  int get hashCode => Object.hash(network, prefix);

  @override
  String toString() => label;
}

/// 解析一行 CIDR 文本（不校验网段对齐），失败返回 null。
Cidr? parseCidr(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return null;
  if (trimmed.contains(':')) return null; // IPv6 交给 ipv6.dart
  final slash = trimmed.indexOf('/');
  if (slash < 0) {
    // 可能用空格分隔地址与掩码
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      final address = parseIpv4(parts.first);
      return address == null ? null : Cidr(address, 32);
    }
    if (parts.length != 2) return null;
    final address = parseIpv4(parts[0]);
    final prefix = parseMask(parts[1]);
    if (address == null || prefix == null) return null;
    return Cidr(address, prefix);
  }
  final address = parseIpv4(trimmed.substring(0, slash));
  final prefix = parseMask(trimmed.substring(slash + 1));
  if (address == null || prefix == null) return null;
  return Cidr(address, prefix);
}

/// 32 位二进制，按字节用点分隔。
String ipv4Binary(int value) {
  final v = value & 0xFFFFFFFF;
  final buffer = StringBuffer();
  for (var byte = 3; byte >= 1; byte--) {
    buffer.write(_byteBinary((v >> (byte * 8)) & 0xFF));
    buffer.write('.');
  }
  buffer.write(_byteBinary(v & 0xFF));
  return buffer.toString();
}

String _byteBinary(int byte) => byte.toRadixString(2).padLeft(8, '0');

/// 每 8 位一组、组内 4 位加一个空格的二进制展示。
String ipv4BinaryGrouped(int value) => ipv4Binary(value).replaceAll('.', ' ');

/// 32 位十六进制（`0xC0A80101` 形式）。
String ipv4Hex(int value) =>
    '0x${(value & 0xFFFFFFFF).toRadixString(16).toUpperCase().padLeft(8, '0')}';

/// IP 地址所属的类别（A / B / C / D / E）。
String ipv4Class(int value) {
  final first = (value >> 24) & 0xFF;
  if (first < 128) return 'A';
  if (first < 192) return 'B';
  if (first < 224) return 'C';
  if (first < 240) return 'D';
  return 'E';
}
