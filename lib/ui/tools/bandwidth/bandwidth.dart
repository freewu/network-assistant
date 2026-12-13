/// 「带宽换算」的两个 tab：带宽换算 / 传输耗时。
const int kBandwidthTabCount = 2;

/// 带宽 / 速率单位，[bitsPerSecond] 是换算到 bit/s 的系数。
enum SpeedUnit {
  bps('bps', 1),
  kbps('Kbps', 1e3),
  mbps('Mbps', 1e6),
  gbps('Gbps', 1e9),
  tbps('Tbps', 1e12),
  bytePerSecond('B/s', 8),
  kbPerSecond('KB/s', 8e3),
  mbPerSecond('MB/s', 8e6),
  gbPerSecond('GB/s', 8e9);

  const SpeedUnit(this.label, this.bitsPerSecond);

  final String label;
  final double bitsPerSecond;

  bool get isByteUnit => label.contains('/s') && !label.contains('bps');
}

/// 文件大小单位，[bytes] 是换算到字节的系数。
enum SizeUnit {
  kb('KB', 1e3),
  mb('MB', 1e6),
  gb('GB', 1e9),
  tb('TB', 1e12),
  kib('KiB', 1024),
  mib('MiB', 1024 * 1024),
  gib('GiB', 1024 * 1024 * 1024),
  tib('TiB', 1024 * 1024 * 1024 * 1024);

  const SizeUnit(this.label, this.bytes);

  final String label;
  final double bytes;
}

/// 一个速率换算到所有单位的结果。
Map<SpeedUnit, double> convertSpeed(double value, SpeedUnit unit) {
  final bps = value * unit.bitsPerSecond;
  return {
    for (final target in SpeedUnit.values) target: bps / target.bitsPerSecond,
  };
}

/// 传输一个文件需要的秒数。
///
/// [efficiency] 是链路有效利用率（0 ~ 1，通常按 70% 估算）；[sizeUnit] 与
/// [speedUnit] 决定输入单位。
double transferSeconds({
  required double size,
  required SizeUnit sizeUnit,
  required double speed,
  required SpeedUnit speedUnit,
  double efficiency = 1,
}) {
  final bits = size * sizeUnit.bytes * 8;
  final bps = speed * speedUnit.bitsPerSecond * efficiency;
  if (bits <= 0 || bps <= 0) return 0;
  return bits / bps;
}

/// 把秒数拆成天 / 时 / 分 / 秒（整数），便于按语言拼文案。
({int days, int hours, int minutes, int seconds}) splitDuration(
  double seconds,
) {
  final total = seconds.isFinite && seconds > 0 ? seconds.round() : 0;
  return (
    days: total ~/ 86400,
    hours: (total % 86400) ~/ 3600,
    minutes: (total % 3600) ~/ 60,
    seconds: total % 60,
  );
}
