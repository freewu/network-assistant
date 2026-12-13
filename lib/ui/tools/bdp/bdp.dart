import '../../../core/number_format.dart';
import '../bandwidth/bandwidth.dart';

/// BDP 工具里可选的带宽单位：只要比特系（字节系在这里没意义）。
const List<SpeedUnit> kBdpUnits = <SpeedUnit>[
  SpeedUnit.bps,
  SpeedUnit.kbps,
  SpeedUnit.mbps,
  SpeedUnit.gbps,
  SpeedUnit.tbps,
];

/// 标准以太网 MSS：1500 字节 MTU 减去 20 字节 IP 头与 20 字节 TCP 头。
const int kMss = 1460;

/// RFC 1323 的窗口缩放字段最大 14 位（窗口最大 2^14 × 65535）。
const int kMaxWindowScale = 14;

/// 一条链路的带宽时延积（Bandwidth-Delay Product）。
///
/// BDP = 带宽 × RTT ÷ 8，含义是「链路上正在飞行、还没被确认的字节数」。
/// TCP 接收窗口小于 BDP 时，发送端会一直等 ACK，单条连接吃不满带宽。
class BdpResult {
  const BdpResult({required this.bitsPerSecond, required this.rttMs});

  /// 链路带宽（bit/s）。
  final double bitsPerSecond;

  /// 往返时延（毫秒）。
  final double rttMs;

  /// BDP 的比特数。
  double get bits => bitsPerSecond * rttMs / 1000;

  /// BDP 的字节数，也就是吃满带宽所需的 TCP 窗口。
  double get bytes => bits / 8;

  /// BDP 的 KiB。
  double get kib => bytes / 1024;

  /// BDP 的 MiB。
  double get mib => kib / 1024;

  /// 在途数据量相当于多少个 MSS 报文。
  double get segments => bytes / kMss;

  /// 给定窗口下的理论最大吞吐（bit/s）；RTT 为 0 时返回 infinity。
  double throughputWithWindow(double windowBytes) {
    final seconds = rttMs / 1000;
    if (seconds <= 0) return double.infinity;
    return windowBytes * 8 / seconds;
  }

  /// 让窗口能覆盖 [bytes] 所需的窗口缩放位数（RFC 1323，上限 14）。
  int get windowScale => windowScaleBits(bytes);
}

/// 让窗口盖住 [bytes] 字节所需的窗口缩放位数，0 表示不需要缩放。
int windowScaleBits(double bytes) {
  if (!bytes.isFinite || bytes <= 65535) return 0;
  var shift = 0;
  var window = 65535.0;
  while (window < bytes && shift < kMaxWindowScale) {
    window *= 2;
    shift += 1;
  }
  return shift;
}

/// 把 bit/s 显示成带单位的紧凑写法（Gbps / Mbps / Kbps / bps）。
String formatBitRate(double bitsPerSecond) {
  if (bitsPerSecond.isNaN) return 'NaN';
  if (bitsPerSecond.isInfinite) return '∞';
  const steps = <(double, String)>[(1e9, 'Gbps'), (1e6, 'Mbps'), (1e3, 'Kbps')];
  for (final (scale, label) in steps) {
    if (bitsPerSecond.abs() >= scale) {
      return '${formatNumber(bitsPerSecond / scale, significantDigits: 6)} '
          '$label';
    }
  }
  return '${formatNumber(bitsPerSecond, significantDigits: 6)} bps';
}

/// 典型 RTT 参考值：`id` 对应文案键，`text` 是各语言通用的区间写法。
const List<({String id, String text})> kRttReferences =
    <({String id, String text})>[
      (id: 'rttLan', text: '< 1 ms'),
      (id: 'rttMetro', text: '1 ~ 10 ms'),
      (id: 'rttNational', text: '10 ~ 40 ms'),
      (id: 'rttContinent', text: '80 ~ 150 ms'),
      (id: 'rttSatellite', text: '500 ~ 700 ms'),
    ];

/// 典型带宽参考值：`id` 对应文案键。
const List<({String id, String text})> kBandwidthReferences =
    <({String id, String text})>[
      (id: 'bwAdsl', text: '5 ~ 24 Mbps'),
      (id: 'bwVdsl', text: '25 ~ 100 Mbps'),
      (id: 'bwDocsis', text: '100 ~ 1000 Mbps'),
      (id: 'bwFtth', text: '100 Mbps ~ 10 Gbps'),
      (id: 'bwLte', text: '10 ~ 100 Mbps'),
      (id: 'bwNr', text: '100 Mbps ~ 1 Gbps'),
      (id: 'bwGe', text: '1 Gbps'),
      (id: 'bwTenGe', text: '10 Gbps'),
    ];
