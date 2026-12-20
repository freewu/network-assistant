/// 报文头部可视化的计算部分（纯 Dart）。
library;

import 'dart:convert';

import '../../../core/ipv4.dart';

/// 首部字段（名称 / 说明存文案键，由页面翻译）。
class HeaderField {
  const HeaderField({
    required this.nameKey,
    required this.bits,
    required this.value,
    required this.descKey,
  });

  final String nameKey;
  final int bits;
  final String value;
  final String descKey;
}

/// 首部构造错误类型。
enum HeaderError { invalidIp, invalidPort, tooLong }

/// 首部构造结果。
class HeaderBuildResult {
  const HeaderBuildResult({
    required this.bytes,
    required this.fields,
    required this.checksum,
    required this.checksumHex,
    required this.hex,
    required this.totalLength,
    this.error,
  });

  final List<int> bytes;
  final List<HeaderField> fields;
  final int checksum;
  final String checksumHex;
  final String hex;
  final int totalLength;
  final HeaderError? error;
}

/// TCP 标志位与数值映射。
const Map<String, int> kTcpFlagValues = <String, int>{
  'FIN': 0x01,
  'SYN': 0x02,
  'RST': 0x04,
  'PSH': 0x08,
  'ACK': 0x10,
  'URG': 0x20,
  'ECE': 0x40,
  'CWR': 0x80,
};

/// 示例报文参数。
const String kPacketSampleSrcIp = '192.168.1.10';
const String kPacketSampleDstIp = '93.184.216.34';
const int kPacketSampleSrcPort = 50000;
const int kPacketSampleDstPort = 80;
const String kPacketSamplePayload = 'hello';

/// 16 位反码校验和（输入中的校验和字段须为 0）。
int onesComplementChecksum(List<int> bytes) {
  var sum = 0;
  for (var i = 0; i < bytes.length; i += 2) {
    final hi = bytes[i] & 0xFF;
    final lo = (i + 1 < bytes.length ? bytes[i + 1] : 0) & 0xFF;
    sum += (hi << 8) | lo;
  }
  while (sum > 0xFFFF) {
    sum = (sum & 0xFFFF) + (sum >> 16);
  }
  return (~sum) & 0xFFFF;
}

/// 字节数组转十六进制文本。
String toHex(List<int> bytes) => bytes
    .map((b) => (b & 0xFF).toRadixString(16).padLeft(2, '0').toUpperCase())
    .join(' ');

List<int> _intToBytes(int value, int length) => <int>[
  for (var i = length - 1; i >= 0; i--) (value >> (i * 8)) & 0xFF,
];

void _push16(List<int> out, int value) {
  out
    ..add((value >> 8) & 0xFF)
    ..add(value & 0xFF);
}

void _push32(List<int> out, int value) {
  out
    ..add((value >> 24) & 0xFF)
    ..add((value >> 16) & 0xFF)
    ..add((value >> 8) & 0xFF)
    ..add(value & 0xFF);
}

bool _portOk(int port) => port >= 0 && port <= 65535;

HeaderBuildResult _empty({HeaderError? error}) => HeaderBuildResult(
  bytes: const <int>[],
  fields: const <HeaderField>[],
  checksum: 0,
  checksumHex: '',
  hex: '',
  totalLength: 0,
  error: error,
);

/// 构造 20 字节 IPv4 首部并计算首部校验和。
HeaderBuildResult buildIpv4Header({
  required String src,
  required String dst,
  required int protocol,
  required int payloadLength,
  int ttl = 64,
  int id = 1,
}) {
  final srcInt = parseIpv4(src.trim());
  final dstInt = parseIpv4(dst.trim());
  if (srcInt == null || dstInt == null) {
    return _empty(error: HeaderError.invalidIp);
  }
  if (payloadLength < 0 || 20 + payloadLength > 65535) {
    return _empty(error: HeaderError.tooLong);
  }
  final totalLength = 20 + payloadLength;
  final bytes = <int>[0x45, 0x00];
  _push16(bytes, totalLength);
  _push16(bytes, id);
  _push16(bytes, 0x4000);
  bytes.addAll([ttl & 0xFF, protocol & 0xFF, 0x00, 0x00]);
  _push32(bytes, srcInt);
  _push32(bytes, dstInt);
  final checksum = onesComplementChecksum(bytes);
  bytes[10] = (checksum >> 8) & 0xFF;
  bytes[11] = checksum & 0xFF;
  final checksumHex =
      '0x${checksum.toRadixString(16).padLeft(4, '0').toUpperCase()}';
  final fields = <HeaderField>[
    const HeaderField(
      nameKey: 'fVersion',
      bits: 4,
      value: '4',
      descKey: 'fVersionDesc',
    ),
    const HeaderField(
      nameKey: 'fIhl',
      bits: 4,
      value: '5 (20 B)',
      descKey: 'fIhlDesc',
    ),
    const HeaderField(
      nameKey: 'fTos',
      bits: 8,
      value: '0x00',
      descKey: 'fTosDesc',
    ),
    HeaderField(
      nameKey: 'fTotalLen',
      bits: 16,
      value: '$totalLength',
      descKey: 'fTotalLenDesc',
    ),
    HeaderField(
      nameKey: 'fId',
      bits: 16,
      value: '0x${id.toRadixString(16).padLeft(4, '0')}',
      descKey: 'fIdDesc',
    ),
    const HeaderField(
      nameKey: 'fFlags',
      bits: 16,
      value: '0x4000 (DF)',
      descKey: 'fFlagsDesc',
    ),
    HeaderField(nameKey: 'fTtl', bits: 8, value: '$ttl', descKey: 'fTtlDesc'),
    HeaderField(
      nameKey: 'fProto',
      bits: 8,
      value: '$protocol',
      descKey: 'fProtoDesc',
    ),
    HeaderField(
      nameKey: 'fChecksum',
      bits: 16,
      value: checksumHex,
      descKey: 'fChecksumDesc',
    ),
    HeaderField(
      nameKey: 'fSrc',
      bits: 32,
      value: src.trim(),
      descKey: 'fSrcDesc',
    ),
    HeaderField(
      nameKey: 'fDst',
      bits: 32,
      value: dst.trim(),
      descKey: 'fDstDesc',
    ),
  ];
  return HeaderBuildResult(
    bytes: bytes,
    fields: fields,
    checksum: checksum,
    checksumHex: checksumHex,
    hex: toHex(bytes),
    totalLength: totalLength,
  );
}

/// 构造 20 字节 TCP 首部并计算含伪首部的校验和。
HeaderBuildResult buildTcpHeader({
  required String srcIp,
  required String dstIp,
  required int srcPort,
  required int dstPort,
  int seq = 1,
  int ack = 0,
  List<String> flags = const <String>['ACK'],
  int window = 65535,
  List<int> payload = const <int>[],
}) {
  final src = parseIpv4(srcIp.trim());
  final dst = parseIpv4(dstIp.trim());
  if (src == null || dst == null) {
    return _empty(error: HeaderError.invalidIp);
  }
  if (!_portOk(srcPort) || !_portOk(dstPort)) {
    return _empty(error: HeaderError.invalidPort);
  }
  final seqValue = seq & 0xFFFFFFFF;
  final ackValue = ack & 0xFFFFFFFF;
  final flagValue = flags.fold<int>(
    0,
    (acc, flag) => acc | (kTcpFlagValues[flag] ?? 0),
  );
  final bytes = <int>[];
  _push16(bytes, srcPort);
  _push16(bytes, dstPort);
  _push32(bytes, seqValue);
  _push32(bytes, ackValue);
  bytes.addAll([0x50, flagValue]);
  _push16(bytes, window);
  _push16(bytes, 0x0000);
  _push16(bytes, 0);
  final segmentLength = bytes.length + payload.length;
  final pseudo = <int>[..._intToBytes(src, 4), ..._intToBytes(dst, 4), 0, 6];
  _push16(pseudo, segmentLength);
  final checksum = onesComplementChecksum(<int>[
    ...pseudo,
    ...bytes,
    ...payload,
  ]);
  bytes[16] = (checksum >> 8) & 0xFF;
  bytes[17] = checksum & 0xFF;
  final checksumHex =
      '0x${checksum.toRadixString(16).padLeft(4, '0').toUpperCase()}';
  final fields = <HeaderField>[
    HeaderField(
      nameKey: 'tSrcPort',
      bits: 16,
      value: '$srcPort',
      descKey: 'tSrcPortDesc',
    ),
    HeaderField(
      nameKey: 'tDstPort',
      bits: 16,
      value: '$dstPort',
      descKey: 'tDstPortDesc',
    ),
    HeaderField(
      nameKey: 'tSeq',
      bits: 32,
      value: '$seqValue',
      descKey: 'tSeqDesc',
    ),
    HeaderField(
      nameKey: 'tAck',
      bits: 32,
      value: '$ackValue',
      descKey: 'tAckDesc',
    ),
    const HeaderField(
      nameKey: 'tOffset',
      bits: 4,
      value: '5 (20 B)',
      descKey: 'tOffsetDesc',
    ),
    const HeaderField(
      nameKey: 'tReserved',
      bits: 3,
      value: '0',
      descKey: 'tReservedDesc',
    ),
    HeaderField(
      nameKey: 'tFlags',
      bits: 9,
      value: flags.isEmpty ? 'none' : flags.join(', '),
      descKey: 'tFlagsDesc',
    ),
    HeaderField(
      nameKey: 'tWindow',
      bits: 16,
      value: '$window',
      descKey: 'tWindowDesc',
    ),
    HeaderField(
      nameKey: 'tChecksum',
      bits: 16,
      value: checksumHex,
      descKey: 'tChecksumDesc',
    ),
    const HeaderField(
      nameKey: 'tUrgent',
      bits: 16,
      value: '0',
      descKey: 'tUrgentDesc',
    ),
  ];
  return HeaderBuildResult(
    bytes: bytes,
    fields: fields,
    checksum: checksum,
    checksumHex: checksumHex,
    hex: toHex(bytes),
    totalLength: segmentLength,
  );
}

/// 构造 8 字节 UDP 首部并计算含伪首部的校验和。
HeaderBuildResult buildUdpHeader({
  required String srcIp,
  required String dstIp,
  required int srcPort,
  required int dstPort,
  List<int> payload = const <int>[],
}) {
  final src = parseIpv4(srcIp.trim());
  final dst = parseIpv4(dstIp.trim());
  if (src == null || dst == null) {
    return _empty(error: HeaderError.invalidIp);
  }
  if (!_portOk(srcPort) || !_portOk(dstPort)) {
    return _empty(error: HeaderError.invalidPort);
  }
  final length = 8 + payload.length;
  final bytes = <int>[];
  _push16(bytes, srcPort);
  _push16(bytes, dstPort);
  _push16(bytes, length);
  _push16(bytes, 0x0000);
  final pseudo = <int>[..._intToBytes(src, 4), ..._intToBytes(dst, 4), 0, 17];
  _push16(pseudo, length);
  var checksum = onesComplementChecksum(<int>[...pseudo, ...bytes, ...payload]);
  if (checksum == 0) checksum = 0xFFFF;
  bytes[6] = (checksum >> 8) & 0xFF;
  bytes[7] = checksum & 0xFF;
  final checksumHex =
      '0x${checksum.toRadixString(16).padLeft(4, '0').toUpperCase()}';
  final fields = <HeaderField>[
    HeaderField(
      nameKey: 'tSrcPort',
      bits: 16,
      value: '$srcPort',
      descKey: 'tSrcPortDesc',
    ),
    HeaderField(
      nameKey: 'tDstPort',
      bits: 16,
      value: '$dstPort',
      descKey: 'tDstPortDesc',
    ),
    HeaderField(
      nameKey: 'uLength',
      bits: 16,
      value: '$length',
      descKey: 'uLengthDesc',
    ),
    HeaderField(
      nameKey: 'tChecksum',
      bits: 16,
      value: checksumHex,
      descKey: 'uChecksumDesc',
    ),
  ];
  return HeaderBuildResult(
    bytes: bytes,
    fields: fields,
    checksum: checksum,
    checksumHex: checksumHex,
    hex: toHex(bytes),
    totalLength: length,
  );
}

/// 文本按 UTF-8 转为字节数组。
List<int> textToBytes(String text) => utf8.encode(text);
