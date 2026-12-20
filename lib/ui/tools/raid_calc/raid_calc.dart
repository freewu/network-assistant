/// RAID 容量计算（纯 Dart）。
///
/// 容量按厂商标称的十进制 GB 计算（1 TB = 1000 GB）。
library;

/// RAID 级别。
enum RaidLevel { raid0, raid1, raid5, raid6, raid10, raid50, raid60, jbod }

/// 单盘容量单位。
enum RaidCapUnit { tb, gb }

/// 级别元信息。
class RaidLevelInfo {
  const RaidLevelInfo({
    required this.level,
    required this.minDisks,
    required this.formula,
    required this.toleranceKey,
    required this.scenarioKey,
    this.evenOnly = false,
    this.groupMin,
  });

  final RaidLevel level;
  final int minDisks;
  final String formula;
  final String toleranceKey;
  final String scenarioKey;
  final bool evenOnly;
  final int? groupMin;
}

/// 所有 RAID 级别元信息。
const Map<RaidLevel, RaidLevelInfo> kRaidLevelInfo = <RaidLevel, RaidLevelInfo>{
  RaidLevel.raid0: RaidLevelInfo(
    level: RaidLevel.raid0,
    minDisks: 2,
    formula: 'n × 单盘容量',
    toleranceKey: 'tolNone0',
    scenarioKey: 'scene0',
  ),
  RaidLevel.raid1: RaidLevelInfo(
    level: RaidLevel.raid1,
    minDisks: 2,
    formula: '⌊n ÷ 2⌋ × 单盘容量',
    toleranceKey: 'tolMirror',
    scenarioKey: 'scene1',
  ),
  RaidLevel.raid5: RaidLevelInfo(
    level: RaidLevel.raid5,
    minDisks: 3,
    formula: '(n − 1) × 单盘容量',
    toleranceKey: 'tol1',
    scenarioKey: 'scene5',
  ),
  RaidLevel.raid6: RaidLevelInfo(
    level: RaidLevel.raid6,
    minDisks: 4,
    formula: '(n − 2) × 单盘容量',
    toleranceKey: 'tol2',
    scenarioKey: 'scene6',
  ),
  RaidLevel.raid10: RaidLevelInfo(
    level: RaidLevel.raid10,
    minDisks: 4,
    evenOnly: true,
    formula: '(n ÷ 2) × 单盘容量',
    toleranceKey: 'tolMirror',
    scenarioKey: 'scene10',
  ),
  RaidLevel.raid50: RaidLevelInfo(
    level: RaidLevel.raid50,
    minDisks: 6,
    groupMin: 3,
    formula: '组数 × (每组盘数 − 1) × 单盘容量',
    toleranceKey: 'tolGroup1',
    scenarioKey: 'scene50',
  ),
  RaidLevel.raid60: RaidLevelInfo(
    level: RaidLevel.raid60,
    minDisks: 8,
    groupMin: 4,
    formula: '组数 × (每组盘数 − 2) × 单盘容量',
    toleranceKey: 'tolGroup2',
    scenarioKey: 'scene60',
  ),
  RaidLevel.jbod: RaidLevelInfo(
    level: RaidLevel.jbod,
    minDisks: 1,
    formula: 'n × 单盘容量',
    toleranceKey: 'tolNoneJbod',
    scenarioKey: 'sceneJbod',
  ),
};

/// 1 TB（十进制）= 1000 GB。
const int kRaidGbPerTb = 1000;

/// GB 折算为 TiB 的系数。
const double kRaidGbToTib = 1e9 / (1024 * 1024 * 1024 * 1024);

/// RAID 输入。
class RaidInput {
  const RaidInput({
    required this.level,
    required this.disks,
    required this.capGb,
    required this.spare,
    required this.groupSize,
  });

  final RaidLevel level;
  final int disks;
  final double capGb;
  final int spare;
  final int groupSize;
}

/// RAID 计算结果。
class RaidResult {
  const RaidResult({
    required this.level,
    required this.arrayDisks,
    required this.spare,
    required this.groupSize,
    required this.groups,
    required this.usedDisks,
    required this.leftoverDisks,
    required this.dataDisks,
    required this.parityDisks,
    required this.capGb,
    required this.rawGb,
    required this.usableGb,
    required this.overheadGb,
    required this.usableTib,
    required this.utilizationPct,
    required this.tolerance,
  });

  final RaidLevel level;
  final int arrayDisks;
  final int spare;
  final int groupSize;
  final int groups;
  final int usedDisks;
  final int leftoverDisks;
  final int dataDisks;
  final int parityDisks;
  final double capGb;
  final double rawGb;
  final double usableGb;
  final double overheadGb;
  final double usableTib;
  final double utilizationPct;
  final int tolerance;
}

/// RAID 计算结果或错误。
class RaidOutcome {
  const RaidOutcome.ok(this.result) : error = null, args = const <Object>[];

  const RaidOutcome.err(this.error, [this.args = const <Object>[]])
    : result = null;

  final RaidResult? result;
  final String? error;
  final List<Object> args;

  bool get ok => result != null;
}

/// RAID50/60 默认每组盘数。
int autoRaidGroupSize(RaidLevel level, int disks) {
  final info = kRaidLevelInfo[level]!;
  if (info.groupMin == null) return 0;
  final half = disks ~/ 2;
  return half < info.groupMin! ? info.groupMin! : half;
}

/// 计算 RAID 容量。
RaidOutcome calcRaid(RaidInput input) {
  final info = kRaidLevelInfo[input.level];
  if (info == null) return const RaidOutcome.err('errUnknown');
  if (input.disks <= 0) return const RaidOutcome.err('errDisks');
  if (!(input.capGb > 0)) return const RaidOutcome.err('errCap');
  if (input.spare < 0) return const RaidOutcome.err('errSpareNegative');
  if (input.spare >= input.disks) {
    return const RaidOutcome.err('errSpareTooMany');
  }
  final arrayDisks = input.disks - input.spare;
  if (arrayDisks < info.minDisks) {
    return RaidOutcome.err('errMinDisks', [info.minDisks]);
  }
  if (info.evenOnly && arrayDisks.isOdd) {
    return const RaidOutcome.err('errEvenDisks');
  }
  var usedDisks = arrayDisks;
  var groups = 0;
  var groupSizeUsed = 0;
  if (info.groupMin != null) {
    groupSizeUsed = input.groupSize;
    if (groupSizeUsed < info.groupMin!) {
      return RaidOutcome.err('errGroupMin', [
        input.level.name.toUpperCase(),
        info.groupMin!,
      ]);
    }
    if (groupSizeUsed > arrayDisks) {
      return const RaidOutcome.err('errGroupTooBig');
    }
    groups = arrayDisks ~/ groupSizeUsed;
    if (groups < 2) {
      return RaidOutcome.err('errNeedGroups', [input.level.name.toUpperCase()]);
    }
    usedDisks = groups * groupSizeUsed;
  }
  final leftoverDisks = arrayDisks - usedDisks;
  var dataDisks = 0;
  var parityDisks = 0;
  switch (input.level) {
    case RaidLevel.raid0:
    case RaidLevel.jbod:
      dataDisks = usedDisks;
    case RaidLevel.raid1:
      dataDisks = usedDisks ~/ 2;
      parityDisks = usedDisks - dataDisks;
    case RaidLevel.raid5:
      dataDisks = usedDisks - 1;
      parityDisks = 1;
    case RaidLevel.raid6:
      dataDisks = usedDisks - 2;
      parityDisks = 2;
    case RaidLevel.raid10:
      dataDisks = usedDisks ~/ 2;
      parityDisks = usedDisks ~/ 2;
    case RaidLevel.raid50:
      dataDisks = groups * (groupSizeUsed - 1);
      parityDisks = groups;
    case RaidLevel.raid60:
      dataDisks = groups * (groupSizeUsed - 2);
      parityDisks = groups * 2;
  }
  if (dataDisks <= 0) return const RaidOutcome.err('errNoDataDisks');
  final rawGb = input.disks * input.capGb;
  final usableGb = dataDisks * input.capGb;
  final overheadGb = rawGb - usableGb;
  final tolerance = switch (input.level) {
    RaidLevel.raid0 || RaidLevel.jbod => 0,
    RaidLevel.raid1 || RaidLevel.raid10 => dataDisks,
    RaidLevel.raid5 => 1,
    RaidLevel.raid6 => 2,
    RaidLevel.raid50 => groups,
    RaidLevel.raid60 => groups * 2,
  };
  return RaidOutcome.ok(
    RaidResult(
      level: input.level,
      arrayDisks: arrayDisks,
      spare: input.spare,
      groupSize: groupSizeUsed,
      groups: groups,
      usedDisks: usedDisks,
      leftoverDisks: leftoverDisks,
      dataDisks: dataDisks,
      parityDisks: parityDisks,
      capGb: input.capGb,
      rawGb: rawGb,
      usableGb: usableGb,
      overheadGb: overheadGb,
      usableTib: usableGb * kRaidGbToTib,
      utilizationPct: rawGb > 0 ? usableGb / rawGb * 100 : 0,
      tolerance: tolerance,
    ),
  );
}

/// 千分位整数。
String formatRaidInt(num n) {
  if (!n.isFinite) return '0';
  final neg = n < 0;
  final s = n.abs().round().toString();
  final grouped = s.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return neg ? '-$grouped' : grouped;
}

String _trim(num n, int digits) {
  final s = n.toStringAsFixed(digits);
  return s
      .replaceFirst(RegExp(r'\.0+$'), '')
      .replaceFirst(RegExp(r'(\.\d*?)0+$'), r'$1');
}

/// 容量显示。
String formatRaidCapacity(double gb) {
  if (!gb.isFinite || gb <= 0) return '0 GB';
  if (gb >= kRaidGbPerTb) return '${_trim(gb / kRaidGbPerTb, 2)} TB';
  if (gb >= 100) return '${_trim(gb, 1)} GB';
  return '${_trim(gb, 2)} GB';
}

/// 百分比显示。
String formatRaidPercent(double pct) => '${_trim(pct, 1)}%';

/// 快速示例。
class RaidPreset {
  const RaidPreset({
    required this.labelKey,
    required this.level,
    required this.disks,
    required this.capGb,
    required this.spare,
    required this.groupSize,
  });

  final String labelKey;
  final RaidLevel level;
  final int disks;
  final double capGb;
  final int spare;
  final int groupSize;
}

/// 示例参数。
const List<RaidPreset> kRaidPresets = <RaidPreset>[
  RaidPreset(
    labelKey: 'preset1',
    level: RaidLevel.raid5,
    disks: 4,
    capGb: 4000,
    spare: 0,
    groupSize: 4,
  ),
  RaidPreset(
    labelKey: 'preset2',
    level: RaidLevel.raid6,
    disks: 8,
    capGb: 8000,
    spare: 0,
    groupSize: 4,
  ),
  RaidPreset(
    labelKey: 'preset3',
    level: RaidLevel.raid10,
    disks: 12,
    capGb: 1200,
    spare: 0,
    groupSize: 4,
  ),
  RaidPreset(
    labelKey: 'preset4',
    level: RaidLevel.raid60,
    disks: 24,
    capGb: 16000,
    spare: 2,
    groupSize: 6,
  ),
];
