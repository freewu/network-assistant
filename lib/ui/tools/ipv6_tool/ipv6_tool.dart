import '../../../core/ipv6.dart';

/// IPv6 地址的计算结果。
class Ipv6Summary {
  Ipv6Summary(this.groups, this.prefix);

  /// 解析 `2001:db8::1 64` 这样的输入。
  static Ipv6Summary? fromText(String address, String prefixText) {
    final groups = parseIpv6(address);
    if (groups == null) return null;
    final trimmed = prefixText.trim();
    final prefix = trimmed.isEmpty ? 64 : int.tryParse(trimmed);
    if (prefix == null || prefix < 0 || prefix > 128) return null;
    return Ipv6Summary(groups, prefix);
  }

  /// 8 组 16 位整数。
  final List<int> groups;

  final int prefix;

  String get compressed => formatIpv6(groups);
  String get full => formatIpv6Full(groups);
  String get binary => formatIpv6Binary(groups);
  String get maskText => ipv6MaskText(prefix);

  List<int> get network => networkOfIpv6(groups, prefix);
  String get networkCompressed => formatIpv6(network);
  String get networkFull => formatIpv6Full(network);

  /// 网段里第一个地址加一（IPv6 没有广播地址概念）。
  String get firstUsable {
    final next = [...network];
    for (var i = 7; i >= 0; i--) {
      if (next[i] != 0xFFFF) {
        next[i] += 1;
        break;
      }
      next[i] = 0;
    }
    return formatIpv6(next);
  }

  /// 网段最后一个地址。
  String get lastUsable {
    final last = [...network];
    var remaining = 128 - prefix;
    for (var i = 7; i >= 0 && remaining > 0; i--) {
      if (remaining >= 16) {
        last[i] = 0xFFFF;
        remaining -= 16;
      } else {
        last[i] |= (1 << remaining) - 1;
        remaining = 0;
      }
    }
    return formatIpv6(last);
  }

  /// 地址总数（2^(128-prefix)）。
  String get totalText => (BigInt.one << (128 - prefix)).toString();

  /// 后 64 位通常作为接口标识。
  String get interfaceId => formatIpv6Full(groups.sublist(4));

  Ipv6Kind get kind => ipv6KindOf(groups);

  /// 地址是否就是网段地址。
  bool get isNetworkAddress =>
      groups.length == network.length &&
      List.generate(8, (i) => groups[i] == network[i]).every((same) => same);

  /// 前缀能再切出多少个子网（切到 [newPrefix]）。
  int? subnetCountFor(int newPrefix) => ipv6SubnetCount(prefix, newPrefix);
}
