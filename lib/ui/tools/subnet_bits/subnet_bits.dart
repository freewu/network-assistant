/// 子网比特可视化的计算部分（纯 Dart，支持 IPv4 / IPv6）。
library;

import '../../../core/ipv4.dart';
import '../../../core/ipv6.dart';

/// 逐位信息。
class BitCell {
  const BitCell({
    required this.index,
    required this.position,
    required this.bit,
    required this.isNetwork,
    required this.group,
  });

  final int index;
  final int position;
  final String bit;
  final bool isNetwork;
  final int group;
}

/// 一次展开结果。
class SubnetBitsResult {
  const SubnetBitsResult({
    required this.family,
    required this.address,
    required this.prefix,
    required this.totalBits,
    required this.networkCidr,
    required this.addressBinary,
    required this.networkBinary,
    required this.bits,
    required this.groups,
    required this.groupSize,
  });

  /// `IPv4` 或 `IPv6`。
  final String family;
  final String address;
  final int prefix;
  final int totalBits;
  final String networkCidr;
  final String addressBinary;
  final String networkBinary;
  final List<BitCell> bits;
  final int groups;
  final int groupSize;

  bool get isV6 => family == 'IPv6';
}

SubnetBitsResult? _parseV4(String input) {
  final cidr = parseCidr(input);
  if (cidr == null) return null;
  final network = cidr.network;
  final addressBinary = ipv4Binary(cidr.address).replaceAll('.', '');
  final networkBinary = ipv4Binary(network).replaceAll('.', '');
  return SubnetBitsResult(
    family: 'IPv4',
    address: formatIpv4(cidr.address),
    prefix: cidr.prefix,
    totalBits: 32,
    networkCidr: '${formatIpv4(network)}/${cidr.prefix}',
    addressBinary: addressBinary,
    networkBinary: networkBinary,
    bits: [
      for (var i = 0; i < 32; i++)
        BitCell(
          index: i,
          position: 32 - i,
          bit: addressBinary[i],
          isNetwork: i < cidr.prefix,
          group: i ~/ 8,
        ),
    ],
    groups: 4,
    groupSize: 8,
  );
}

SubnetBitsResult? _parseV6(String input) {
  final slash = input.indexOf('/');
  final addressText = (slash < 0 ? input : input.substring(0, slash)).trim();
  final prefixText = slash < 0 ? '' : input.substring(slash + 1).trim();
  final prefix = prefixText.isEmpty ? 128 : int.tryParse(prefixText);
  if (prefix == null || prefix < 0 || prefix > 128) return null;
  final groups = parseIpv6(addressText);
  if (groups == null) return null;
  final network = networkOfIpv6(groups, prefix);
  final addressBinary = groups
      .map((group) => group.toRadixString(2).padLeft(16, '0'))
      .join();
  final networkBinary = network
      .map((group) => group.toRadixString(2).padLeft(16, '0'))
      .join();
  return SubnetBitsResult(
    family: 'IPv6',
    address: formatIpv6(groups),
    prefix: prefix,
    totalBits: 128,
    networkCidr: '${formatIpv6(network)}/$prefix',
    addressBinary: addressBinary,
    networkBinary: networkBinary,
    bits: [
      for (var i = 0; i < 128; i++)
        BitCell(
          index: i,
          position: 128 - i,
          bit: addressBinary[i],
          isNetwork: i < prefix,
          group: i ~/ 16,
        ),
    ],
    groups: 8,
    groupSize: 16,
  );
}

/// 自动识别 IPv4 / IPv6 并生成逐位信息。
SubnetBitsResult? buildSubnetBits(String input) {
  final text = input.trim();
  if (text.isEmpty) return null;
  if (text.contains(':')) return _parseV6(text);
  return _parseV4(text);
}

/// 快速示例输入。
const List<String> kBitsSamples = <String>[
  '192.168.1.10/24',
  '10.0.0.1/8',
  '2001:db8::1/64',
  '2001:db8:abcd:12::/48',
];
