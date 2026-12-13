/// IPv6 相关的纯计算工具（不依赖 Flutter，可单独单元测试）。
///
/// 地址一律用 8 组 16 位整数（[List<int>]，长度固定 8）表示。
library;

/// 解析 IPv6 文本，支持 `::` 压缩、内嵌 IPv4（`::ffff:192.168.1.1`）。
///
/// 非法输入返回 null。
List<int>? parseIpv6(String text) {
  var trimmed = text.trim();
  if (trimmed.isEmpty) return null;
  // 去掉可能的方括号与 zone id
  if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
    trimmed = trimmed.substring(1, trimmed.length - 1);
  }
  final percent = trimmed.indexOf('%');
  if (percent >= 0) trimmed = trimmed.substring(0, percent);
  if (!trimmed.contains(':')) return null;

  // 末尾的内嵌 IPv4（`::ffff:192.168.1.1`）先换成两组 16 位
  var head = trimmed;
  final lastColon = trimmed.lastIndexOf(':');
  final lastPart = trimmed.substring(lastColon + 1);
  if (lastPart.contains('.')) {
    final v4 = parseIpv4Text(lastPart);
    if (v4 == null) return null;
    final hi = (v4 >> 16).toRadixString(16);
    final lo = (v4 & 0xFFFF).toRadixString(16);
    head = '${trimmed.substring(0, lastColon + 1)}$hi:$lo';
  }

  final doubleColon = head.indexOf('::');
  if (doubleColon != head.lastIndexOf('::')) return null;

  List<int>? parseGroups(String part) {
    if (part.isEmpty) return <int>[];
    final groups = <int>[];
    for (final group in part.split(':')) {
      if (group.isEmpty || group.length > 4) return null;
      final value = int.tryParse(group, radix: 16);
      if (value == null) return null;
      groups.add(value);
    }
    return groups;
  }

  final List<int> result;
  if (doubleColon < 0) {
    final groups = parseGroups(head);
    if (groups == null || groups.length != 8) return null;
    result = groups;
  } else {
    final left = parseGroups(head.substring(0, doubleColon));
    final right = parseGroups(head.substring(doubleColon + 2));
    if (left == null || right == null) return null;
    final missing = 8 - left.length - right.length;
    if (missing < 1) return null;
    result = <int>[...left, ...List<int>.filled(missing, 0), ...right];
  }
  for (final group in result) {
    if (group < 0 || group > 0xFFFF) return null;
  }
  return result;
}

int? parseIpv4Text(String text) {
  final parts = text.split('.');
  if (parts.length != 4) return null;
  var value = 0;
  for (final part in parts) {
    final byte = int.tryParse(part);
    if (byte == null || byte < 0 || byte > 255) return null;
    value = (value << 8) | byte;
  }
  return value;
}

/// 压缩写法：去掉每组前导零，最长的一段连续 0 压成 `::`。
String formatIpv6(List<int> groups) {
  if (groups.length != 8) return '';
  // 找出最长的连续 0 段（长度必须 >= 2，且取最靠前的一段）
  var bestStart = -1;
  var bestLength = 0;
  var index = 0;
  while (index < 8) {
    if (groups[index] != 0) {
      index++;
      continue;
    }
    final start = index;
    while (index < 8 && groups[index] == 0) {
      index++;
    }
    final length = index - start;
    if (length > bestLength) {
      bestStart = start;
      bestLength = length;
    }
  }
  String part(int from, int to) => groups
      .sublist(from, to)
      .map((group) => group.toRadixString(16))
      .join(':');

  if (bestLength < 2) return part(0, 8);
  final left = part(0, bestStart);
  final right = part(bestStart + bestLength, 8);
  return '$left::$right';
}

/// 完整写法：8 组、每组 4 位补零。
String formatIpv6Full(List<int> groups) =>
    groups.map((group) => group.toRadixString(16).padLeft(4, '0')).join(':');

/// 每 4 位一组的二进制展示。
String formatIpv6Binary(List<int> groups) =>
    groups.map((group) => group.toRadixString(2).padLeft(16, '0')).join(':');

/// 按前缀掩掉主机位，得到网络地址。
List<int> networkOfIpv6(List<int> groups, int prefix) {
  final p = prefix.clamp(0, 128);
  final result = <int>[];
  var remaining = p;
  for (final group in groups) {
    if (remaining >= 16) {
      result.add(group);
      remaining -= 16;
    } else if (remaining > 0) {
      final mask = (0xFFFF << (16 - remaining)) & 0xFFFF;
      result.add(group & mask);
      remaining = 0;
    } else {
      result.add(0);
    }
  }
  return result;
}

/// 掩码（完整写法）。
String ipv6MaskText(int prefix) {
  final p = prefix.clamp(0, 128);
  final groups = <int>[];
  var remaining = p;
  for (var i = 0; i < 8; i++) {
    if (remaining >= 16) {
      groups.add(0xFFFF);
      remaining -= 16;
    } else if (remaining > 0) {
      groups.add((0xFFFF << (16 - remaining)) & 0xFFFF);
      remaining = 0;
    } else {
      groups.add(0);
    }
  }
  return formatIpv6Full(groups);
}

/// 某个前缀下可容纳的子网数量（`2^(128-prefix)`，超过 1e18 时返回 null）。
int? ipv6SubnetCount(int prefix, int newPrefix) {
  if (newPrefix < prefix || newPrefix > 128) return null;
  final bits = newPrefix - prefix;
  if (bits > 62) return null;
  return 1 << bits;
}

/// 地址类型判断用的类别 id。
enum Ipv6Kind {
  loopback('loopback'),
  unspecified('unspecified'),
  linkLocal('linkLocal'),
  uniqueLocal('uniqueLocal'),
  multicast('multicast'),
  documentation('documentation'),
  ipv4Mapped('ipv4Mapped'),
  globalUnicast('globalUnicast');

  const Ipv6Kind(this.id);

  final String id;
}

/// 判断 IPv6 地址类别。
Ipv6Kind ipv6KindOf(List<int> groups) {
  final allZero = groups.every((group) => group == 0);
  if (allZero) return Ipv6Kind.unspecified;
  final leadingZero = groups.sublist(0, 7).every((group) => group == 0);
  if (leadingZero && groups[7] == 1) return Ipv6Kind.loopback;
  // ::ffff:a.b.c.d
  if (groups.sublist(0, 5).every((group) => group == 0) &&
      groups[5] == 0xFFFF) {
    return Ipv6Kind.ipv4Mapped;
  }
  if (groups[0] == 0xFE80) return Ipv6Kind.linkLocal;
  if (groups[0] == 0x2001 && groups[1] == 0x0DB8) {
    return Ipv6Kind.documentation;
  }
  if ((groups[0] & 0xFE00) == 0xFC00) return Ipv6Kind.uniqueLocal;
  if ((groups[0] & 0xFF00) == 0xFF00) return Ipv6Kind.multicast;
  return Ipv6Kind.globalUnicast;
}
