/// 磁盘水位预估的计算部分（纯 Dart）。
library;

/// 已用容量的输入方式。
enum UsedMode { percent, capacity }

/// 增长速率单位。
const List<String> kDiskRateUnits = <String>[
  'GB/day',
  'GB/month',
  '%/day',
  '%/month',
];

/// 水位阈值预设。
const List<int> kDiskThresholds = <int>[70, 80, 85, 90];

/// 示例默认值。
const double kDiskDefaultTotalGB = 2048;
const double kDiskDefaultUsedValue = 62;
const double kDiskDefaultRateValue = 5;
const int kDiskDefaultThresholdPercent = 85;
const int kDiskDefaultSustainDays = 180;

/// 磁盘输入。
class DiskInput {
  const DiskInput({
    required this.totalGB,
    required this.usedMode,
    required this.usedValue,
    required this.rateUnit,
    required this.rateValue,
    required this.thresholdPercent,
    required this.sustainDays,
    this.baseDate = '',
  });

  final double totalGB;
  final UsedMode usedMode;
  final double usedValue;
  final String rateUnit;
  final double rateValue;
  final int thresholdPercent;
  final int sustainDays;
  final String baseDate;
}

/// 磁盘预测结果。
class DiskResult {
  const DiskResult({
    required this.totalGB,
    required this.usedGB,
    required this.usedPercent,
    required this.dailyGB,
    required this.monthlyGB,
    required this.yearlyGB,
    required this.remainingGB,
    required this.thresholdGB,
    required this.daysToThreshold,
    required this.daysToFull,
    required this.thresholdDate,
    required this.fullDate,
    required this.maxDailyToSustain,
    required this.overBudget,
    required this.suggestedTotalGB,
    required this.extraGB,
  });

  final double totalGB;
  final double usedGB;
  final double usedPercent;
  final double dailyGB;
  final double monthlyGB;
  final double yearlyGB;
  final double remainingGB;
  final double thresholdGB;
  final double? daysToThreshold;
  final double? daysToFull;
  final String thresholdDate;
  final String fullDate;
  final double maxDailyToSustain;
  final bool overBudget;
  final double suggestedTotalGB;
  final double extraGB;
}

/// 解析 yyyy-mm-dd；非法返回 null。
DateTime? parseDiskDate(String? text) {
  if (text == null) return null;
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(text.trim());
  if (match == null) return null;
  final year = int.parse(match[1]!);
  final month = int.parse(match[2]!);
  final day = int.parse(match[3]!);
  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) {
    return null;
  }
  return date;
}

/// 日期加天数，返回 yyyy-mm-dd；无基准日期返回空串。
String diskAddDays(DateTime? base, double days) {
  if (base == null || !days.isFinite) return '';
  final date = base.add(Duration(days: days.floor()));
  String pad(int n) => n.toString().padLeft(2, '0');
  return '${date.year}-${pad(date.month)}-${pad(date.day)}';
}

/// 核心计算。
DiskResult computeDiskWatermark(DiskInput input) {
  final totalGB = input.totalGB < 0 ? 0.0 : input.totalGB;
  final usedValue = input.usedValue < 0 ? 0.0 : input.usedValue;
  final usedGB = input.usedMode == UsedMode.percent
      ? totalGB * usedValue / 100
      : usedValue;
  final usedPercent = totalGB > 0 ? usedGB / totalGB * 100 : 0.0;

  final rateValue = input.rateValue < 0 ? 0.0 : input.rateValue;
  final double dailyGB;
  switch (input.rateUnit) {
    case 'GB/day':
      dailyGB = rateValue;
    case 'GB/month':
      dailyGB = rateValue / 30;
    case '%/day':
      dailyGB = totalGB * rateValue / 100;
    default:
      dailyGB = totalGB * rateValue / 100 / 30;
  }

  final thresholdPercent = input.thresholdPercent.clamp(0, 100);
  final thresholdGB = totalGB * thresholdPercent / 100;
  final remainingGB = totalGB - usedGB > 0 ? totalGB - usedGB : 0.0;
  final double? daysToThreshold;
  final double? daysToFull;
  if (dailyGB > 0 && totalGB > 0) {
    final a = (thresholdGB - usedGB) / dailyGB;
    final b = (totalGB - usedGB) / dailyGB;
    daysToThreshold = a < 0 ? 0.0 : a;
    daysToFull = b < 0 ? 0.0 : b;
  } else {
    daysToThreshold = null;
    daysToFull = null;
  }
  final sustainDays = input.sustainDays < 1 ? 1 : input.sustainDays;
  final maxDailyToSustain = (thresholdGB - usedGB) / sustainDays;
  final suggestedTotalGB = thresholdPercent > 0
      ? (usedGB + dailyGB * sustainDays) / (thresholdPercent / 100)
      : totalGB;
  final base = parseDiskDate(input.baseDate);

  return DiskResult(
    totalGB: totalGB,
    usedGB: usedGB,
    usedPercent: usedPercent,
    dailyGB: dailyGB,
    monthlyGB: dailyGB * 30,
    yearlyGB: dailyGB * 365,
    remainingGB: remainingGB,
    thresholdGB: thresholdGB,
    daysToThreshold: daysToThreshold,
    daysToFull: daysToFull,
    thresholdDate: daysToThreshold == null
        ? ''
        : diskAddDays(base, daysToThreshold),
    fullDate: daysToFull == null ? '' : diskAddDays(base, daysToFull),
    maxDailyToSustain: maxDailyToSustain,
    overBudget: dailyGB > maxDailyToSustain,
    suggestedTotalGB: suggestedTotalGB,
    extraGB: suggestedTotalGB - totalGB > 0 ? suggestedTotalGB - totalGB : 0,
  );
}

/// 以 1024 进位格式化容量。
String formatCapacity(double gb) {
  if (!gb.isFinite) return '—';
  if (gb.abs() >= 1024) return '${(gb / 1024).toStringAsFixed(2)} TB';
  return '${gb.toStringAsFixed(2)} GB';
}

/// 天数 → 月 / 天描述。
({String months, int days}) splitDiskDuration(double days) {
  final d = days < 0 ? 0 : days.floor();
  if (d >= 30) return (months: (d / 30).toStringAsFixed(1), days: d);
  return (months: '', days: d);
}

/// 采集与排查命令。
const String kDiskCommands = '''# 1. 记录当前用量（建议每天定时执行，方便算真实增速）
df -hT /data
du -sh /data 2>/dev/null

# 2. 两次差值算日均增长：
#    例如 7 天增加 35G → 日均 5G
echo "\$(( (当前已用KB - 上次已用KB) / 1024 / 1024 / 天数 )) GB/天"

# 3. 只统计大目录，定位增长来源
du -h -d 1 /data | sort -hr | head -20
du -sh /data/* | sort -hr | head -20

# 4. 清理前的安全检查：先看被删除但仍被占用的文件
lsof +L1 | sort -k7 -nr | head -20

# 5. 长期监控：写进定时任务，超阈值告警
df -P /data | awk 'NR==2 && \$5+0 >= 85 {print "水位告警: "\$5}'
''';
