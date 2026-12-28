/// 磁盘 IOPS / RAID 性能估算：按磁盘类型、RAID 级别与读写比例，
/// 估算随机 IOPS、顺序带宽、写惩罚与阵列重建时间。
library;

import 'dart:math' as math;

enum RaidLevel { raid0, raid1, raid5, raid6, raid10, raid50, raid60 }

extension RaidLevelLabel on RaidLevel {
  String get label => switch (this) {
    RaidLevel.raid0 => 'RAID0',
    RaidLevel.raid1 => 'RAID1',
    RaidLevel.raid5 => 'RAID5',
    RaidLevel.raid6 => 'RAID6',
    RaidLevel.raid10 => 'RAID10',
    RaidLevel.raid50 => 'RAID50',
    RaidLevel.raid60 => 'RAID60',
  };
}

class DiskType {
  const DiskType({
    required this.key,
    required this.label,
    required this.randomIops,
    required this.seqMbps,
    required this.latencyMs,
    required this.sceneKey,
  });

  final String key;
  final String label;
  final double randomIops;
  final double seqMbps;
  final double latencyMs;
  final String sceneKey;
}

class RaidMeta {
  const RaidMeta({
    required this.writePenalty,
    required this.minDisks,
    required this.parityPerGroup,
    required this.sceneKey,
    this.groupMin,
  });

  final double writePenalty;
  final int minDisks;
  final int? groupMin;
  final int parityPerGroup;
  final String sceneKey;
}

const List<DiskType> kDiskTypes = [
  DiskType(
    key: 'hdd7200',
    label: '7200 RPM HDD',
    randomIops: 90,
    seqMbps: 180,
    latencyMs: 8.3,
    sceneKey: 'sceneHdd7200',
  ),
  DiskType(
    key: 'sas10k',
    label: '10K SAS HDD',
    randomIops: 140,
    seqMbps: 220,
    latencyMs: 5.5,
    sceneKey: 'sceneSas10k',
  ),
  DiskType(
    key: 'sas15k',
    label: '15K SAS HDD',
    randomIops: 190,
    seqMbps: 250,
    latencyMs: 3.8,
    sceneKey: 'sceneSas15k',
  ),
  DiskType(
    key: 'sataSsd',
    label: 'SATA SSD',
    randomIops: 20000,
    seqMbps: 550,
    latencyMs: 0.25,
    sceneKey: 'sceneSataSsd',
  ),
  DiskType(
    key: 'sasSsd',
    label: 'SAS SSD',
    randomIops: 60000,
    seqMbps: 1200,
    latencyMs: 0.15,
    sceneKey: 'sceneSasSsd',
  ),
  DiskType(
    key: 'nvme',
    label: 'NVMe SSD (Gen4)',
    randomIops: 200000,
    seqMbps: 6500,
    latencyMs: 0.08,
    sceneKey: 'sceneNvme',
  ),
];

const List<RaidLevel> kRaidLevels = [
  RaidLevel.raid0,
  RaidLevel.raid1,
  RaidLevel.raid5,
  RaidLevel.raid6,
  RaidLevel.raid10,
  RaidLevel.raid50,
  RaidLevel.raid60,
];

const Map<RaidLevel, RaidMeta> kRaidMeta = {
  RaidLevel.raid0: RaidMeta(
    writePenalty: 1,
    minDisks: 2,
    parityPerGroup: 0,
    sceneKey: 'raid0Scene',
  ),
  RaidLevel.raid1: RaidMeta(
    writePenalty: 2,
    minDisks: 2,
    parityPerGroup: 1,
    sceneKey: 'raid1Scene',
  ),
  RaidLevel.raid5: RaidMeta(
    writePenalty: 4,
    minDisks: 3,
    parityPerGroup: 1,
    sceneKey: 'raid5Scene',
  ),
  RaidLevel.raid6: RaidMeta(
    writePenalty: 6,
    minDisks: 4,
    parityPerGroup: 2,
    sceneKey: 'raid6Scene',
  ),
  RaidLevel.raid10: RaidMeta(
    writePenalty: 2,
    minDisks: 4,
    parityPerGroup: 1,
    sceneKey: 'raid10Scene',
  ),
  RaidLevel.raid50: RaidMeta(
    writePenalty: 4,
    minDisks: 6,
    groupMin: 3,
    parityPerGroup: 1,
    sceneKey: 'raid50Scene',
  ),
  RaidLevel.raid60: RaidMeta(
    writePenalty: 6,
    minDisks: 8,
    groupMin: 4,
    parityPerGroup: 2,
    sceneKey: 'raid60Scene',
  ),
};

class IopsInput {
  const IopsInput({
    this.level = RaidLevel.raid5,
    this.disks = 4,
    this.capGb = 4000,
    this.diskIops = 90,
    this.diskSeqMbps = 180,
    this.diskLatencyMs = 8.3,
    this.rebuildMbps = 80,
    this.readPct = 70,
    this.groupSize = 4,
  });

  final RaidLevel level;
  final double disks;
  final double capGb;
  final double diskIops;
  final double diskSeqMbps;
  final double diskLatencyMs;
  final double rebuildMbps;
  final double readPct;
  final double groupSize;

  IopsInput copyWith({
    RaidLevel? level,
    double? disks,
    double? capGb,
    double? diskIops,
    double? diskSeqMbps,
    double? diskLatencyMs,
    double? rebuildMbps,
    double? readPct,
    double? groupSize,
  }) => IopsInput(
    level: level ?? this.level,
    disks: disks ?? this.disks,
    capGb: capGb ?? this.capGb,
    diskIops: diskIops ?? this.diskIops,
    diskSeqMbps: diskSeqMbps ?? this.diskSeqMbps,
    diskLatencyMs: diskLatencyMs ?? this.diskLatencyMs,
    rebuildMbps: rebuildMbps ?? this.rebuildMbps,
    readPct: readPct ?? this.readPct,
    groupSize: groupSize ?? this.groupSize,
  );
}

const IopsInput kDefaultIopsInput = IopsInput();

class IopsPreset {
  const IopsPreset({
    required this.key,
    required this.labelKey,
    required this.input,
  });

  final String key;
  final String labelKey;
  final IopsInput input;
}

final List<IopsPreset> kIopsPresets = [
  IopsPreset(
    key: 'hdd4-r5',
    labelKey: 'presetHdd4R5',
    input: kDefaultIopsInput.copyWith(
      level: RaidLevel.raid5,
      disks: 4,
      capGb: 4000,
      diskIops: 90,
      diskSeqMbps: 180,
      diskLatencyMs: 8.3,
      rebuildMbps: 80,
      readPct: 70,
      groupSize: 4,
    ),
  ),
  IopsPreset(
    key: 'hdd8-r6',
    labelKey: 'presetHdd8R6',
    input: kDefaultIopsInput.copyWith(
      level: RaidLevel.raid6,
      disks: 8,
      capGb: 8000,
      diskIops: 90,
      diskSeqMbps: 180,
      diskLatencyMs: 8.3,
      rebuildMbps: 80,
      readPct: 70,
      groupSize: 4,
    ),
  ),
  IopsPreset(
    key: 'hdd10-r50',
    labelKey: 'presetHdd10R50',
    input: kDefaultIopsInput.copyWith(
      level: RaidLevel.raid50,
      disks: 10,
      capGb: 4000,
      diskIops: 90,
      diskSeqMbps: 180,
      diskLatencyMs: 8.3,
      rebuildMbps: 80,
      readPct: 70,
      groupSize: 5,
    ),
  ),
  IopsPreset(
    key: 'sas12-r10',
    labelKey: 'presetSas12R10',
    input: kDefaultIopsInput.copyWith(
      level: RaidLevel.raid10,
      disks: 12,
      capGb: 1200,
      diskIops: 140,
      diskSeqMbps: 220,
      diskLatencyMs: 5.5,
      rebuildMbps: 150,
      readPct: 70,
      groupSize: 4,
    ),
  ),
  IopsPreset(
    key: 'ssd6-r5',
    labelKey: 'presetSsd6R5',
    input: kDefaultIopsInput.copyWith(
      level: RaidLevel.raid5,
      disks: 6,
      capGb: 1920,
      diskIops: 20000,
      diskSeqMbps: 550,
      diskLatencyMs: 0.25,
      rebuildMbps: 500,
      readPct: 70,
      groupSize: 4,
    ),
  ),
  IopsPreset(
    key: 'nvme8-r10',
    labelKey: 'presetNvme8R10',
    input: kDefaultIopsInput.copyWith(
      level: RaidLevel.raid10,
      disks: 8,
      capGb: 3840,
      diskIops: 200000,
      diskSeqMbps: 6500,
      diskLatencyMs: 0.08,
      rebuildMbps: 2000,
      readPct: 70,
      groupSize: 4,
    ),
  ),
];

class IopsIssue {
  const IopsIssue(this.key, [this.args = const []]);

  final String key;
  final List<Object?> args;
}

List<IopsIssue> validateIops(IopsInput inp) {
  final errors = <IopsIssue>[];
  final meta = kRaidMeta[inp.level];
  if (meta == null) errors.add(const IopsIssue('errRaid'));
  if (!(inp.disks > 0)) {
    errors.add(const IopsIssue('errDisks'));
  } else {
    if (meta != null && inp.disks < meta.minDisks) {
      errors.add(IopsIssue('errMinDisks', [inp.level.label, meta.minDisks]));
    }
    if (inp.level == RaidLevel.raid10 && inp.disks % 2 != 0) {
      errors.add(const IopsIssue('errEven'));
    }
    final groupMin = meta?.groupMin;
    if (groupMin != null) {
      if (inp.groupSize < groupMin) {
        errors.add(IopsIssue('errGroupMin', [inp.level.label, groupMin]));
      }
      if (inp.groupSize > inp.disks) {
        errors.add(const IopsIssue('errGroupMax'));
      }
    }
  }
  if (!(inp.capGb > 0)) errors.add(const IopsIssue('errCap'));
  if (!(inp.diskIops > 0)) errors.add(const IopsIssue('errIops'));
  if (!(inp.diskSeqMbps > 0)) errors.add(const IopsIssue('errSeq'));
  if (!(inp.diskLatencyMs > 0)) errors.add(const IopsIssue('errLatency'));
  if (!(inp.rebuildMbps > 0)) errors.add(const IopsIssue('errRebuild'));
  if (inp.readPct < 0 || inp.readPct > 100) {
    errors.add(const IopsIssue('errReadPct'));
  }
  if (inp.readPct > 100) errors.add(const IopsIssue('errReadMax'));
  return errors;
}

class ArrayLayout {
  const ArrayLayout({
    required this.groups,
    required this.dataDisks,
    required this.parityDisks,
    required this.spareDisks,
    required this.readParallel,
    required this.writeParallel,
    required this.writePenalty,
    required this.usableGb,
  });

  final int groups;
  final int dataDisks;
  final int parityDisks;
  final int spareDisks;
  final int readParallel;
  final int writeParallel;
  final double writePenalty;
  final double usableGb;
}

ArrayLayout calcLayout(
  RaidLevel level,
  double disks,
  double capGb,
  double groupSize,
) {
  final n = disks < 0 ? 0 : disks.floor();
  final g = groupSize < 1 ? 1 : groupSize.floor();
  final meta = kRaidMeta[level];
  var groups = 1;
  var dataDisks = 0;
  var parityDisks = 0;
  var spareDisks = 0;
  var readParallel = 0;
  var writeParallel = 0;

  switch (level) {
    case RaidLevel.raid0:
      dataDisks = n;
      readParallel = n;
      writeParallel = n;
    case RaidLevel.raid1:
    case RaidLevel.raid10:
      groups = n ~/ 2;
      dataDisks = groups;
      parityDisks = groups;
      spareDisks = n - groups * 2;
      readParallel = n;
      writeParallel = groups;
    case RaidLevel.raid5:
      dataDisks = n - 1 < 0 ? 0 : n - 1;
      parityDisks = 1;
      readParallel = dataDisks;
      writeParallel = dataDisks;
    case RaidLevel.raid6:
      dataDisks = n - 2 < 0 ? 0 : n - 2;
      parityDisks = 2;
      readParallel = dataDisks;
      writeParallel = dataDisks;
    case RaidLevel.raid50:
      groups = n ~/ g;
      dataDisks = groups * (g - 1 < 0 ? 0 : g - 1);
      parityDisks = groups;
      spareDisks = n - groups * g;
      readParallel = dataDisks;
      writeParallel = dataDisks;
    case RaidLevel.raid60:
      groups = n ~/ g;
      dataDisks = groups * (g - 2 < 0 ? 0 : g - 2);
      parityDisks = groups * 2;
      spareDisks = n - groups * g;
      readParallel = dataDisks;
      writeParallel = dataDisks;
  }
  return ArrayLayout(
    groups:
        level == RaidLevel.raid0 ||
            level == RaidLevel.raid5 ||
            level == RaidLevel.raid6
        ? 1
        : groups,
    dataDisks: dataDisks,
    parityDisks: parityDisks,
    spareDisks: spareDisks,
    readParallel: readParallel,
    writeParallel: writeParallel,
    writePenalty: meta?.writePenalty ?? 1,
    usableGb: dataDisks * (capGb < 0 ? 0 : capGb),
  );
}

double _harmonic(double pctA, double a, double pctB, double b) {
  final wA = pctA / 100;
  final wB = pctB / 100;
  if (wA > 0 && a <= 0) return 0;
  if (wB > 0 && b <= 0) return 0;
  if (wA > 0 && wB <= 0) return a;
  if (wB > 0 && wA <= 0) return b;
  return 1 / (wA / a + wB / b);
}

class IopsResult {
  const IopsResult({
    required this.layout,
    required this.maxReadIops,
    required this.maxWriteIops,
    required this.seqReadMbps,
    required this.seqWriteMbps,
    required this.mixedSeqMbps,
    required this.mixedIops,
    required this.random4kMbps,
    required this.readLatencyMs,
    required this.writeLatencyMs,
    required this.rebuildHours,
    required this.writePct,
  });

  final ArrayLayout layout;
  final double maxReadIops;
  final double maxWriteIops;
  final double seqReadMbps;
  final double seqWriteMbps;
  final double mixedSeqMbps;
  final double mixedIops;
  final double random4kMbps;
  final double readLatencyMs;
  final double writeLatencyMs;
  final double rebuildHours;
  final double writePct;
}

IopsResult calcIops(IopsInput inp) {
  final layout = calcLayout(inp.level, inp.disks, inp.capGb, inp.groupSize);
  final maxReadIops = inp.diskIops * layout.readParallel;
  final maxWriteIops =
      inp.diskIops * layout.writeParallel / layout.writePenalty;
  final seqReadMbps = inp.diskSeqMbps * layout.readParallel;
  final seqWriteMbps = inp.diskSeqMbps * layout.writeParallel;
  final readPct = inp.readPct.clamp(0, 100).toDouble();
  final writePct = 100 - readPct;
  final mixedIops = _harmonic(readPct, maxReadIops, writePct, maxWriteIops);
  final mixedSeqMbps = _harmonic(readPct, seqReadMbps, writePct, seqWriteMbps);
  final random4kMbps = mixedIops * 4 / 1024;

  final penalty = layout.writePenalty;
  final writeLatencyFactor = penalty == 1
      ? 1.0
      : _log2(penalty) < 1
      ? 1.0
      : _log2(penalty);
  final writeLatencyMs = inp.diskLatencyMs * writeLatencyFactor;
  final effectiveRebuild = inp.rebuildMbps < inp.diskSeqMbps
      ? inp.rebuildMbps
      : inp.diskSeqMbps;
  final rebuildHours = effectiveRebuild > 0
      ? (inp.capGb * 1000) / effectiveRebuild / 3600
      : 0.0;

  return IopsResult(
    layout: layout,
    maxReadIops: maxReadIops,
    maxWriteIops: maxWriteIops,
    seqReadMbps: seqReadMbps,
    seqWriteMbps: seqWriteMbps,
    mixedSeqMbps: mixedSeqMbps,
    mixedIops: mixedIops,
    random4kMbps: random4kMbps,
    readLatencyMs: inp.diskLatencyMs,
    writeLatencyMs: writeLatencyMs,
    rebuildHours: rebuildHours,
    writePct: writePct,
  );
}

double _log2(double x) => x <= 0 ? double.nan : math.log(x) / math.ln2;

String formatNumber(double v, {int digits = 0}) {
  if (!v.isFinite) return '—';
  final fixed = v.toStringAsFixed(digits);
  final parts = fixed.split('.');
  final intPart = parts[0];
  final negative = intPart.startsWith('-');
  final digitsOnly = negative ? intPart.substring(1) : intPart;
  final buffer = StringBuffer();
  for (var i = 0; i < digitsOnly.length; i++) {
    if (i > 0 && (digitsOnly.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digitsOnly[i]);
  }
  final joined = '${negative ? '-' : ''}$buffer';
  return parts.length > 1 ? '$joined.${parts[1]}' : joined;
}

String formatIops(double v) {
  if (!v.isFinite) return '—';
  if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
  return v.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');
}

String formatLatency(double ms) {
  if (!ms.isFinite) return '—';
  if (ms < 1) return '${(ms * 1000).round()} μs';
  return '${ms.toStringAsFixed(1)} ms';
}

String formatHours(
  double h, {
  String hourUnit = '小时',
  String minuteUnit = '分钟',
}) {
  if (!h.isFinite) return '—';
  if (h >= 1) return '${h.toStringAsFixed(1)} $hourUnit';
  return '${(h * 60).round()} $minuteUnit';
}

String formatCapGb(double gb) {
  if (!gb.isFinite) return '—';
  return gb >= 1000
      ? '${(gb / 1000).toStringAsFixed(2)} TB'
      : '${gb.toStringAsFixed(0)} GB';
}
