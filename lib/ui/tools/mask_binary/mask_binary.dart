/// 掩码二进制可视化的计算部分（纯 Dart）。
library;

import '../../../core/ipv4.dart';

/// 32 位里的一位。
class BinaryBit {
  const BinaryBit({
    required this.index,
    required this.position,
    required this.maskBit,
    required this.ipBit,
    required this.netBit,
    required this.isNetwork,
  });

  final int index;
  final int position;
  final String maskBit;
  final String ipBit;
  final String netBit;
  final bool isNetwork;
}

/// 一次展开结果。
class MaskBinaryResult {
  const MaskBinaryResult({
    required this.ip,
    required this.prefix,
    required this.network,
    required this.broadcast,
    required this.mask,
    required this.wildcard,
    required this.ipBinary,
    required this.maskBinaryValues,
    required this.maskBinary,
    required this.networkBinary,
    required this.bits,
  });

  final String ip;
  final int prefix;
  final String network;
  final String broadcast;
  final String mask;
  final String wildcard;
  final String ipBinary;

  /// 掩码的 32 个二进制字符。
  final List<String> maskBinaryValues;

  /// 点分二进制写法，如 `11111111.11111111.11111111.00000000`。
  final String maskBinary;
  final String networkBinary;
  final List<BinaryBit> bits;
}

/// 把 CIDR 展开成 32 位逐位信息；无法解析返回 null。
MaskBinaryResult? buildMaskBinary(String cidr) {
  final parsed = parseCidr(cidr);
  if (parsed == null) return null;
  final network = networkOf(parsed.address, parsed.prefix);
  final maskValue = maskForPrefix(parsed.prefix);
  final ipBin = ipv4Binary(parsed.address);
  final maskBin = ipv4Binary(maskValue);
  final netBin = ipv4Binary(network);
  final ipDigits = ipBin.replaceAll('.', '').split('');
  final maskDigits = maskBin.replaceAll('.', '').split('');
  final netDigits = netBin.replaceAll('.', '').split('');
  final bits = <BinaryBit>[
    for (var i = 0; i < 32; i++)
      BinaryBit(
        index: i,
        position: 32 - i,
        maskBit: maskDigits[i],
        ipBit: ipDigits[i],
        netBit: netDigits[i],
        isNetwork: i < parsed.prefix,
      ),
  ];
  return MaskBinaryResult(
    ip: formatIpv4(parsed.address),
    prefix: parsed.prefix,
    network: formatIpv4(network),
    broadcast: formatIpv4(broadcastOf(parsed.address, parsed.prefix)),
    mask: formatIpv4(maskValue),
    wildcard: formatIpv4(wildcardForMask(maskValue)),
    ipBinary: ipBin,
    maskBinaryValues: maskDigits,
    maskBinary: maskBin,
    networkBinary: netBin,
    bits: bits,
  );
}

/// 点击第 index 位（0 起，从左到右）对应的新前缀。
int prefixForBit(int index) => (index + 1).clamp(0, 32);
