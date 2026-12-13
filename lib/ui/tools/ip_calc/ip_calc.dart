import '../../../core/ipv4.dart';

/// 「IP 子网计算器」的输出：把输入解析成一组可直接展示的数值。
class SubnetSummary {
  SubnetSummary._({
    required this.address,
    required this.prefix,
    required this.mask,
    required this.wildcard,
    required this.network,
    required this.broadcast,
    required this.firstHost,
    required this.lastHost,
    required this.total,
    required this.usable,
    required this.addressClass,
  });

  /// 按「地址 + 前缀」生成汇总。
  factory SubnetSummary.of(int address, int prefix) {
    final network = networkOf(address, prefix);
    final broadcast = broadcastOf(address, prefix);
    final total = totalAddresses(prefix);
    final usable = usableHosts(prefix);
    final (first, last) = switch (prefix) {
      >= 32 => (address, address),
      31 => (network, broadcast),
      _ => (network + 1, broadcast - 1),
    };
    return SubnetSummary._(
      address: address,
      prefix: prefix,
      mask: maskForPrefix(prefix),
      wildcard: wildcardForMask(maskForPrefix(prefix)),
      network: network,
      broadcast: broadcast,
      firstHost: first,
      lastHost: prefix >= 32 ? last : last,
      total: total,
      usable: usable,
      addressClass: ipv4Class(address),
    );
  }

  /// 解析 `192.168.1.10/24`、`192.168.1.10 255.255.255.0` 等写法。
  static SubnetSummary? fromText(String address, String mask) {
    final ip = parseIpv4(address);
    if (ip == null) return null;
    final prefix = parseMask(mask);
    if (prefix == null) return null;
    return SubnetSummary.of(ip, prefix);
  }

  final int address;
  final int prefix;
  final int mask;
  final int wildcard;
  final int network;
  final int broadcast;

  /// 首个可用地址；/32 时等于地址本身。
  final int firstHost;

  /// 最后一个可用地址；/32 时等于地址本身。
  final int lastHost;

  final int total;
  final int usable;
  final String addressClass;

  String get addressText => formatIpv4(address);
  String get maskText => formatIpv4(mask);
  String get wildcardText => formatIpv4(wildcard);
  String get networkText => formatIpv4(network);
  String get broadcastText => formatIpv4(broadcast);
  String get firstHostText => formatIpv4(firstHost);
  String get lastHostText => formatIpv4(lastHost);
  String get cidrText => '$addressText/$prefix';
  String get networkCidr => '$networkText/$prefix';

  /// 可用范围，/32 时只有一个地址。
  String get hostRange =>
      firstHost == lastHost ? firstHostText : '$firstHostText - $lastHostText';

  String get binaryText => ipv4BinaryGrouped(address);
  String get maskBinaryText => ipv4BinaryGrouped(mask);
  String get hexText => ipv4Hex(address);

  /// 地址是否落在网络地址或广播地址上。
  bool get isNetworkAddress => address == network;
  bool get isBroadcastAddress => address == broadcast;
}
