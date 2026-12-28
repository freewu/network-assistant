/// 备份窗口与 RPO/RTO 计算：按数据量、备份策略、压缩去重与带宽，
/// 估算备份窗口、实际 RPO/RTO、恢复链与保留容量。
library;

enum BackupMode { full, incremental, differential }

class BackupModeInfo {
  const BackupModeInfo({
    required this.labelKey,
    required this.chainKey,
    required this.featureKey,
    required this.sceneKey,
  });

  final String labelKey;
  final String chainKey;
  final String featureKey;
  final String sceneKey;
}

const Map<BackupMode, BackupModeInfo> kBackupModeInfo = {
  BackupMode.full: BackupModeInfo(
    labelKey: 'modeFull',
    chainKey: 'modeFullChain',
    featureKey: 'modeFullFeature',
    sceneKey: 'modeFullScene',
  ),
  BackupMode.incremental: BackupModeInfo(
    labelKey: 'modeIncremental',
    chainKey: 'modeIncrementalChain',
    featureKey: 'modeIncrementalFeature',
    sceneKey: 'modeIncrementalScene',
  ),
  BackupMode.differential: BackupModeInfo(
    labelKey: 'modeDifferential',
    chainKey: 'modeDifferentialChain',
    featureKey: 'modeDifferentialFeature',
    sceneKey: 'modeDifferentialScene',
  ),
};

/// 备份计算输入（字段含义见注释）。
class BackupInput {
  const BackupInput({
    this.dataTb = 1,
    this.compressRatio = 2,
    this.dedupPct = 20,
    this.mode = BackupMode.incremental,
    this.freqPerDay = 1,
    this.fullCycleDays = 7,
    this.dailyChangePct = 5,
    this.retentionDays = 30,
    this.windowHours = 8,
    this.backupBandwidthMbps = 200,
    this.fixedOverheadMin = 15,
    this.restoreSpeedMbps = 300,
    this.restoreOverheadMin = 30,
    this.targetRpoHours = 24,
    this.targetRtoHours = 4,
  });

  /// 数据集大小（TB，十进制）。
  final double dataTb;

  /// 压缩比（原始 : 压缩后）。
  final double compressRatio;

  /// 去重率（%）。
  final double dedupPct;

  /// 备份策略。
  final BackupMode mode;

  /// 备份频率（次/天）。
  final double freqPerDay;

  /// 全量周期（天）。
  final double fullCycleDays;

  /// 日均变化率（%）。
  final double dailyChangePct;

  /// 保留天数。
  final double retentionDays;

  /// 可用备份窗口（小时）。
  final double windowHours;

  /// 备份带宽（MB/s）。
  final double backupBandwidthMbps;

  /// 单次固定开销（分钟）。
  final double fixedOverheadMin;

  /// 恢复速度（MB/s）。
  final double restoreSpeedMbps;

  /// 恢复验证与切换开销（分钟）。
  final double restoreOverheadMin;

  /// 目标 RPO（小时）。
  final double targetRpoHours;

  /// 目标 RTO（小时）。
  final double targetRtoHours;

  BackupInput copyWith({
    double? dataTb,
    double? compressRatio,
    double? dedupPct,
    BackupMode? mode,
    double? freqPerDay,
    double? fullCycleDays,
    double? dailyChangePct,
    double? retentionDays,
    double? windowHours,
    double? backupBandwidthMbps,
    double? fixedOverheadMin,
    double? restoreSpeedMbps,
    double? restoreOverheadMin,
    double? targetRpoHours,
    double? targetRtoHours,
  }) => BackupInput(
    dataTb: dataTb ?? this.dataTb,
    compressRatio: compressRatio ?? this.compressRatio,
    dedupPct: dedupPct ?? this.dedupPct,
    mode: mode ?? this.mode,
    freqPerDay: freqPerDay ?? this.freqPerDay,
    fullCycleDays: fullCycleDays ?? this.fullCycleDays,
    dailyChangePct: dailyChangePct ?? this.dailyChangePct,
    retentionDays: retentionDays ?? this.retentionDays,
    windowHours: windowHours ?? this.windowHours,
    backupBandwidthMbps: backupBandwidthMbps ?? this.backupBandwidthMbps,
    fixedOverheadMin: fixedOverheadMin ?? this.fixedOverheadMin,
    restoreSpeedMbps: restoreSpeedMbps ?? this.restoreSpeedMbps,
    restoreOverheadMin: restoreOverheadMin ?? this.restoreOverheadMin,
    targetRpoHours: targetRpoHours ?? this.targetRpoHours,
    targetRtoHours: targetRtoHours ?? this.targetRtoHours,
  );
}

const BackupInput kDefaultBackupInput = BackupInput();

class BackupPreset {
  const BackupPreset({
    required this.key,
    required this.labelKey,
    required this.descKey,
    required this.input,
  });

  final String key;
  final String labelKey;
  final String descKey;
  final BackupInput input;
}

final List<BackupPreset> kBackupPresets = [
  BackupPreset(
    key: 'core-db',
    labelKey: 'presetCoreDb',
    descKey: 'presetCoreDbDesc',
    input: kDefaultBackupInput.copyWith(
      dataTb: 1,
      compressRatio: 2,
      dedupPct: 20,
      mode: BackupMode.incremental,
      freqPerDay: 1,
      fullCycleDays: 7,
      dailyChangePct: 5,
      retentionDays: 30,
      windowHours: 8,
      backupBandwidthMbps: 200,
      fixedOverheadMin: 15,
      restoreSpeedMbps: 300,
      restoreOverheadMin: 30,
      targetRpoHours: 24,
      targetRtoHours: 4,
    ),
  ),
  BackupPreset(
    key: 'vm',
    labelKey: 'presetVm',
    descKey: 'presetVmDesc',
    input: kDefaultBackupInput.copyWith(
      dataTb: 10,
      compressRatio: 2.5,
      dedupPct: 35,
      mode: BackupMode.incremental,
      freqPerDay: 1,
      fullCycleDays: 7,
      dailyChangePct: 8,
      retentionDays: 14,
      windowHours: 6,
      backupBandwidthMbps: 500,
      fixedOverheadMin: 20,
      restoreSpeedMbps: 400,
      restoreOverheadMin: 45,
      targetRpoHours: 24,
      targetRtoHours: 8,
    ),
  ),
  BackupPreset(
    key: 'files',
    labelKey: 'presetFiles',
    descKey: 'presetFilesDesc',
    input: kDefaultBackupInput.copyWith(
      dataTb: 20,
      compressRatio: 1.6,
      dedupPct: 10,
      mode: BackupMode.differential,
      freqPerDay: 1,
      fullCycleDays: 7,
      dailyChangePct: 4,
      retentionDays: 30,
      windowHours: 8,
      backupBandwidthMbps: 400,
      fixedOverheadMin: 20,
      restoreSpeedMbps: 250,
      restoreOverheadMin: 60,
      targetRpoHours: 24,
      targetRtoHours: 12,
    ),
  ),
  BackupPreset(
    key: 'hot',
    labelKey: 'presetHot',
    descKey: 'presetHotDesc',
    input: kDefaultBackupInput.copyWith(
      dataTb: 0.5,
      compressRatio: 2,
      dedupPct: 15,
      mode: BackupMode.incremental,
      freqPerDay: 6,
      fullCycleDays: 1,
      dailyChangePct: 12,
      retentionDays: 7,
      windowHours: 2,
      backupBandwidthMbps: 100,
      fixedOverheadMin: 5,
      restoreSpeedMbps: 200,
      restoreOverheadMin: 15,
      targetRpoHours: 4,
      targetRtoHours: 1,
    ),
  ),
];

class BackupResult {
  const BackupResult({
    required this.effectiveRatioPct,
    required this.fullDataGb,
    required this.fullDurationMin,
    required this.incDataGb,
    required this.incDurationMin,
    required this.backupIntervalHours,
    required this.actualRpoHours,
    required this.maxDataLossGb,
    required this.rpoOk,
    required this.restoreChainGb,
    required this.restoreChainFull,
    required this.restoreChainInc,
    required this.estimatedRtoMin,
    required this.rtoOk,
    required this.windowUsagePct,
    required this.windowOk,
    required this.minBandwidthMbps,
    required this.retentionFullCount,
    required this.retentionIncCount,
    required this.retentionTotalGb,
    required this.retentionWithBufferGb,
    required this.maxSingleBackupGb,
    required this.fullBackupCountPerCycle,
  });

  final double effectiveRatioPct;
  final double fullDataGb;
  final double fullDurationMin;
  final double incDataGb;
  final double incDurationMin;
  final double backupIntervalHours;
  final double actualRpoHours;
  final double maxDataLossGb;
  final bool rpoOk;
  final double restoreChainGb;
  final int restoreChainFull;
  final int restoreChainInc;
  final double estimatedRtoMin;
  final bool rtoOk;
  final double windowUsagePct;
  final bool windowOk;
  final double minBandwidthMbps;
  final int retentionFullCount;
  final int retentionIncCount;
  final double retentionTotalGb;
  final double retentionWithBufferGb;
  final double maxSingleBackupGb;
  final int fullBackupCountPerCycle;
}

/// 校验输入，返回错误文案键列表（空列表 = 合法）。
List<String> validateBackup(BackupInput inp) {
  final errors = <String>[];
  if (!(inp.dataTb > 0)) errors.add('errData');
  if (!(inp.compressRatio >= 1)) errors.add('errCompress');
  if (inp.dedupPct < 0 || inp.dedupPct > 99) errors.add('errDedup');
  if (!(inp.freqPerDay > 0)) errors.add('errFreq');
  if (!(inp.fullCycleDays > 0)) errors.add('errCycle');
  if (inp.dailyChangePct < 0 || inp.dailyChangePct > 100) {
    errors.add('errChange');
  }
  if (!(inp.retentionDays > 0)) errors.add('errRetention');
  if (!(inp.windowHours > 0)) errors.add('errWindow');
  if (!(inp.backupBandwidthMbps > 0)) errors.add('errBandwidth');
  if (inp.fixedOverheadMin < 0) errors.add('errOverhead');
  if (!(inp.restoreSpeedMbps > 0)) errors.add('errRestoreSpeed');
  if (inp.restoreOverheadMin < 0) errors.add('errRestoreOverhead');
  if (!(inp.targetRpoHours > 0)) errors.add('errRpo');
  if (!(inp.targetRtoHours > 0)) errors.add('errRto');
  return errors;
}

double _minutesFromGb(double gb, double mbps) => (gb * 1000) / mbps / 60;

/// 计算备份窗口、RPO/RTO、恢复链与保留容量。
BackupResult calcBackup(BackupInput inp) {
  final dataGb = (inp.dataTb < 0 ? 0.0 : inp.dataTb) * 1000;
  final compress = inp.compressRatio < 1 ? 1.0 : inp.compressRatio;
  final dedupFactor = 1 - inp.dedupPct.clamp(0, 99).toDouble() / 100;
  final effFactor = dedupFactor / compress;

  final fullDataGb = dataGb * effFactor;
  final backupBw = inp.backupBandwidthMbps < 1 ? 1.0 : inp.backupBandwidthMbps;
  final fixedMin = inp.fixedOverheadMin < 0 ? 0.0 : inp.fixedOverheadMin;
  final fullDurationMin = _minutesFromGb(fullDataGb, backupBw) + fixedMin;

  final freq = inp.freqPerDay < 1 ? 1.0 : inp.freqPerDay;
  final fullCycle = inp.fullCycleDays < 1 ? 1.0 : inp.fullCycleDays;
  final intervalHours = 24 / freq;
  final backupsPerCycle = ((freq * fullCycle).round()) < 1
      ? 1
      : (freq * fullCycle).round();

  double incDataGb;
  int restoreChainFull;
  int restoreChainInc;
  if (inp.mode == BackupMode.full) {
    incDataGb = fullDataGb;
    restoreChainFull = 1;
    restoreChainInc = 0;
  } else if (inp.mode == BackupMode.incremental) {
    final changesPerBackup = (inp.dailyChangePct / 100) / freq;
    incDataGb =
        (dataGb < dataGb * changesPerBackup
            ? dataGb
            : dataGb * changesPerBackup) *
        effFactor;
    restoreChainFull = 1;
    restoreChainInc = backupsPerCycle - 1 < 0 ? 0 : backupsPerCycle - 1;
  } else {
    final changesPerCycle = (inp.dailyChangePct / 100) * fullCycle;
    incDataGb =
        (dataGb < dataGb * changesPerCycle
            ? dataGb
            : dataGb * changesPerCycle) *
        effFactor;
    restoreChainFull = 1;
    restoreChainInc = 1;
  }

  final incDurationMin = _minutesFromGb(incDataGb, backupBw) + fixedMin;
  final longestBackupMin = fullDurationMin > incDurationMin
      ? fullDurationMin
      : incDurationMin;

  // 实际 RPO = max(备份间隔, 单次计划备份耗时)
  final actualRpoHours = intervalHours > longestBackupMin / 60
      ? intervalHours
      : longestBackupMin / 60;
  final maxDataLossGb = () {
    final v = dataGb * (inp.dailyChangePct / 100) * (actualRpoHours / 24);
    return v < dataGb ? v : dataGb;
  }();
  final rpoOk = actualRpoHours <= inp.targetRpoHours + 1e-9;

  final restoreChainGb =
      fullDataGb * restoreChainFull + incDataGb * restoreChainInc;
  final restoreBw = inp.restoreSpeedMbps < 1 ? 1.0 : inp.restoreSpeedMbps;
  final restoreOv = inp.restoreOverheadMin < 0 ? 0.0 : inp.restoreOverheadMin;
  final estimatedRtoMin = _minutesFromGb(restoreChainGb, restoreBw) + restoreOv;
  final rtoOk = estimatedRtoMin <= inp.targetRtoHours * 60 + 1e-9;

  // 备份窗口按最长的一次备份（全量）评估
  final windowMinutes = inp.windowHours * 60 < 1 ? 1.0 : inp.windowHours * 60;
  final windowUsagePct = (fullDurationMin / windowMinutes) * 100;
  final windowOk = fullDurationMin <= windowMinutes + 1e-9;
  final windowSecRaw =
      windowMinutes * 60 -
      (inp.fixedOverheadMin < 0 ? 0 : inp.fixedOverheadMin) * 60;
  final windowSec = windowSecRaw < 1 ? 1.0 : windowSecRaw;
  final minBandwidthMbps = (fullDataGb * 1000) / windowSec;

  // 保留容量
  int retentionFullCount;
  int retentionIncCount;
  if (inp.mode == BackupMode.full) {
    final count = (inp.retentionDays * freq).ceil();
    retentionFullCount = count < 1 ? 1 : count;
    retentionIncCount = 0;
  } else {
    final count = (inp.retentionDays / fullCycle).ceil();
    retentionFullCount = count < 1 ? 1 : count;
    final total = (inp.retentionDays * freq).ceil();
    final totalBackups = total < 1 ? 1 : total;
    final inc = totalBackups - retentionFullCount;
    retentionIncCount = inc < 0 ? 0 : inc;
  }
  final retentionTotalGb =
      retentionFullCount * fullDataGb + retentionIncCount * incDataGb;

  return BackupResult(
    effectiveRatioPct: effFactor * 100,
    fullDataGb: fullDataGb,
    fullDurationMin: fullDurationMin,
    incDataGb: incDataGb,
    incDurationMin: incDurationMin,
    backupIntervalHours: intervalHours,
    actualRpoHours: actualRpoHours,
    maxDataLossGb: maxDataLossGb,
    rpoOk: rpoOk,
    restoreChainGb: restoreChainGb,
    restoreChainFull: restoreChainFull,
    restoreChainInc: restoreChainInc,
    estimatedRtoMin: estimatedRtoMin,
    rtoOk: rtoOk,
    windowUsagePct: windowUsagePct,
    windowOk: windowOk,
    minBandwidthMbps: minBandwidthMbps,
    retentionFullCount: retentionFullCount,
    retentionIncCount: retentionIncCount,
    retentionTotalGb: retentionTotalGb,
    retentionWithBufferGb: retentionTotalGb * 1.2,
    maxSingleBackupGb: fullDataGb > incDataGb ? fullDataGb : incDataGb,
    fullBackupCountPerCycle: inp.mode == BackupMode.full ? 1 : 0,
  );
}

/// 把输入转成恢复链与保留策略的说明文案。
String describeChain(BackupInput inp, BackupResult r) {
  final chainParts = <String>[];
  if (r.restoreChainFull > 0) chainParts.add('${r.restoreChainFull} 份全量');
  if (r.restoreChainInc > 0) {
    chainParts.add(
      '${r.restoreChainInc} 份${inp.mode == BackupMode.differential ? '差异' : '增量'}',
    );
  }
  return '恢复链：${chainParts.join(' + ')}（最坏情况），共 ${formatGb(r.restoreChainGb)}';
}

String formatGb(double gb) {
  if (!gb.isFinite) return '—';
  if (gb >= 1000) return '${(gb / 1000).toStringAsFixed(2)} TB';
  return '${gb.toStringAsFixed(1)} GB';
}

String formatMinutes(
  double min, {
  String hourUnit = '小时',
  String minuteUnit = '分钟',
}) {
  if (!min.isFinite) return '—';
  if (min >= 60) {
    final h = min ~/ 60;
    final m = (min % 60).round();
    return m > 0 ? '$h $hourUnit $m $minuteUnit' : '$h $hourUnit';
  }
  return '${min.round()} $minuteUnit';
}

String formatHours(double h, {String hourUnit = '小时', String dayUnit = '天'}) {
  if (!h.isFinite) return '—';
  if (h >= 24 && h % 24 == 0) return '${(h / 24).round()} $dayUnit';
  final text = h % 1 == 0 ? h.round().toString() : h.toStringAsFixed(1);
  return '$text $hourUnit';
}
