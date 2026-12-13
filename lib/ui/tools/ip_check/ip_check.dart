import '../../../core/ipv4.dart';

/// IPv4 特殊地址段。
class IpRange {
  const IpRange(this.id, this.network, this.prefix);

  /// 稳定 id，页面按它取多语言名称。
  final String id;

  final int network;
  final int prefix;

  int get mask => maskForPrefix(prefix);
  int get broadcast => network | wildcardForMask(mask);

  bool contains(int address) => (address & mask) == (network & mask);
}

/// 判断时用到的全部地址段，顺序即页面展示顺序。
final List<IpRange> kIpv4Ranges = <IpRange>[
  IpRange('private10', parseIpv4('10.0.0.0')!, 8),
  IpRange('private172', parseIpv4('172.16.0.0')!, 12),
  IpRange('private192', parseIpv4('192.168.0.0')!, 16),
  IpRange('cgnat', parseIpv4('100.64.0.0')!, 10),
  IpRange('loopback', parseIpv4('127.0.0.0')!, 8),
  IpRange('linkLocal', parseIpv4('169.254.0.0')!, 16),
  IpRange('multicast', parseIpv4('224.0.0.0')!, 4),
  IpRange('thisNetwork', parseIpv4('0.0.0.0')!, 8),
  IpRange('documentation', parseIpv4('192.0.2.0')!, 24),
  IpRange('documentation2', parseIpv4('198.51.100.0')!, 24),
  IpRange('documentation3', parseIpv4('203.0.113.0')!, 24),
  IpRange('benchmark', parseIpv4('198.18.0.0')!, 15),
  IpRange('limitedBroadcast', parseIpv4('255.255.255.255')!, 32),
  IpRange('reserved', parseIpv4('240.0.0.0')!, 4),
];

/// 命中哪些地址段。
List<String> ipv4RangeIdsOf(int address) => [
  for (final range in kIpv4Ranges)
    if (range.contains(address)) range.id,
];

/// 是否公网可路由地址（没有命中任何特殊段）。
bool isPublicIpv4(int address) => ipv4RangeIdsOf(address).isEmpty;

/// 地址对应的段标签，用于一句话说明。
String ipv4RangeText(IpRange range) =>
    '${formatIpv4(range.network)}/${range.prefix}';
