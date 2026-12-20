/// NVR 监控录像存储计算（纯 Dart）。
library;

/// NVR 输入参数。
class NvrInput {
  const NvrInput({
    required this.cameras,
    required this.bitrateMbps,
    required this.hoursPerDay,
    required this.days,
    required this.overheadPct,
  });

  final double cameras;
  final double bitrateMbps;
  final double hoursPerDay;
  final double days;
  final double overheadPct;
}

/// NVR 计算结果。
class NvrResult {
  const NvrResult({
    required this.gbPerCamPerHour,
    required this.gbPerCamPerDay,
    required this.gbPerDayTotal,
    required this.gbRaw,
    required this.gbTotal,
    required this.tbTotal,
  });

  final double gbPerCamPerHour;
  final double gbPerCamPerDay;
  final double gbPerDayTotal;
  final double gbRaw;
  final double gbTotal;
  final double tbTotal;
}

/// 每秒秒数。
const int kNvrSecondsPerHour = 3600;

/// 十进制换算：1 TB = 1000 GB（硬盘厂商口径）。
const int kNvrGbPerTb = 1000;

/// 估算存储容量，参数非法返回 null。
NvrResult? calcNvr(NvrInput input) {
  final c = input.cameras;
  final b = input.bitrateMbps;
  final h = input.hoursPerDay;
  final d = input.days;
  final o = input.overheadPct;
  if (!c.isFinite || c <= 0) return null;
  if (!b.isFinite || b <= 0) return null;
  if (!h.isFinite || h <= 0 || h > 24) return null;
  if (!d.isFinite || d <= 0) return null;
  if (!o.isFinite || o < 0 || o > 100) return null;
  final perHour = b / 8 * kNvrSecondsPerHour / 1000;
  final perDay = perHour * h;
  final dayTotal = perDay * c;
  final raw = dayTotal * d;
  final total = raw * (1 + o / 100);
  if (![perHour, raw, total].every((n) => n.isFinite && n > 0)) return null;
  return NvrResult(
    gbPerCamPerHour: perHour,
    gbPerCamPerDay: perDay,
    gbPerDayTotal: dayTotal,
    gbRaw: raw,
    gbTotal: total,
    tbTotal: total / kNvrGbPerTb,
  );
}

/// 可选硬盘容量（TB）。
const List<int> kNvrDiskSizesTb = <int>[
  1,
  2,
  3,
  4,
  6,
  8,
  10,
  12,
  14,
  16,
  18,
  20,
];

/// 需要的硬盘数量（向上取整）。
int nvrDiskCount(double gbNeeded, double diskTb) {
  if (!gbNeeded.isFinite || gbNeeded <= 0) return 0;
  final perDisk = diskTb * kNvrGbPerTb;
  if (!perDisk.isFinite || perDisk <= 0) return 0;
  return (gbNeeded / perDisk).ceil();
}

/// 千分位整数。
String nvrFormatInt(num n) {
  if (!n.isFinite) return '0';
  final neg = n < 0;
  final s = n.abs().round().toString();
  final grouped = s.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return neg ? '-$grouped' : grouped;
}

String _trimNum(num n, int digits) {
  final s = n.toStringAsFixed(digits);
  return s
      .replaceFirst(RegExp(r'\.0+$'), '')
      .replaceFirst(RegExp(r'(\.\d*?)0+$'), r'$1');
}

/// 容量显示：≥ 1000 GB 换算为 TB（十进制）。
String formatNvrCapacity(double gb) {
  if (!gb.isFinite || gb <= 0) return '0 GB';
  if (gb >= kNvrGbPerTb) return '${_trimNum(gb / kNvrGbPerTb, 2)} TB';
  if (gb >= 100) return '${_trimNum(gb, 1)} GB';
  return '${_trimNum(gb, 2)} GB';
}

/// 码率参考表行。
class BitrateRow {
  const BitrateRow({
    required this.name,
    required this.pixels,
    required this.h264,
    required this.h265,
  });

  final String name;
  final String pixels;
  final int h264;
  final int h265;
}

/// 常见分辨率典型码率。
const List<BitrateRow> kNvrBitrateReference = <BitrateRow>[
  BitrateRow(name: '720P', pixels: '1 MP', h264: 2, h265: 1),
  BitrateRow(name: '1080P', pixels: '2 MP', h264: 4, h265: 2),
  BitrateRow(name: '3MP', pixels: '3 MP', h264: 6, h265: 3),
  BitrateRow(name: '4MP', pixels: '4 MP', h264: 8, h265: 4),
  BitrateRow(name: '5MP', pixels: '5 MP', h264: 10, h265: 5),
  BitrateRow(name: '4K (8MP)', pixels: '8 MP', h264: 16, h265: 8),
];

/// 快速示例参数。
class NvrPreset {
  const NvrPreset({required this.labelKey, required this.input});

  final String labelKey;
  final NvrInput input;
}

/// 快速示例。
const List<NvrPreset> kNvrPresets = <NvrPreset>[
  NvrPreset(
    labelKey: 'preset1',
    input: NvrInput(
      cameras: 4,
      bitrateMbps: 4,
      hoursPerDay: 24,
      days: 30,
      overheadPct: 10,
    ),
  ),
  NvrPreset(
    labelKey: 'preset2',
    input: NvrInput(
      cameras: 8,
      bitrateMbps: 6,
      hoursPerDay: 24,
      days: 30,
      overheadPct: 10,
    ),
  ),
  NvrPreset(
    labelKey: 'preset3',
    input: NvrInput(
      cameras: 16,
      bitrateMbps: 4,
      hoursPerDay: 6,
      days: 30,
      overheadPct: 10,
    ),
  ),
  NvrPreset(
    labelKey: 'preset4',
    input: NvrInput(
      cameras: 4,
      bitrateMbps: 12,
      hoursPerDay: 24,
      days: 7,
      overheadPct: 10,
    ),
  ),
];
