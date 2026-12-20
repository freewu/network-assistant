/// LVM 规划计算器（纯 Dart）。
library;

/// 磁盘容量单位。
enum DiskUnit { gb, tb }

/// 逻辑卷文件系统。
enum LvFs { xfs, ext4, swap }

/// 逻辑卷规格。
class LvSpec {
  const LvSpec({required this.name, required this.sizeGb, required this.fs});

  final String name;
  final double sizeGb;
  final LvFs fs;

  LvSpec copyWith({String? name, double? sizeGb, LvFs? fs}) => LvSpec(
    name: name ?? this.name,
    sizeGb: sizeGb ?? this.sizeGb,
    fs: fs ?? this.fs,
  );
}

/// LVM 输入。
class LvmInput {
  const LvmInput({
    required this.diskCount,
    required this.diskSize,
    required this.diskUnit,
    required this.peSizeMb,
    required this.vgReservePercent,
    required this.vgName,
    required this.fsOverheadPercent,
    required this.lvs,
  });

  final int diskCount;
  final double diskSize;
  final DiskUnit diskUnit;
  final int peSizeMb;
  final double vgReservePercent;
  final String vgName;
  final double fsOverheadPercent;
  final List<LvSpec> lvs;

  LvmInput copyWith({
    int? diskCount,
    double? diskSize,
    DiskUnit? diskUnit,
    int? peSizeMb,
    double? vgReservePercent,
    String? vgName,
    double? fsOverheadPercent,
    List<LvSpec>? lvs,
  }) => LvmInput(
    diskCount: diskCount ?? this.diskCount,
    diskSize: diskSize ?? this.diskSize,
    diskUnit: diskUnit ?? this.diskUnit,
    peSizeMb: peSizeMb ?? this.peSizeMb,
    vgReservePercent: vgReservePercent ?? this.vgReservePercent,
    vgName: vgName ?? this.vgName,
    fsOverheadPercent: fsOverheadPercent ?? this.fsOverheadPercent,
    lvs: lvs ?? this.lvs,
  );
}

/// LVM 计算结果。
class LvmResult {
  const LvmResult({
    required this.rawGb,
    required this.vgTotalGb,
    required this.peCount,
    required this.peAlignedGb,
    required this.metadataGb,
    required this.vgReserveGb,
    required this.allocatedGb,
    required this.remainingGb,
    required this.fsOverheadGb,
    required this.writableGb,
    required this.usagePercent,
    required this.error,
  });

  final double rawGb;
  final double vgTotalGb;
  final int peCount;
  final double peAlignedGb;
  final double metadataGb;
  final double vgReserveGb;
  final double allocatedGb;
  final double remainingGb;
  final double fsOverheadGb;
  final double writableGb;
  final double usagePercent;
  final String? error;
}

/// 可选 PE 大小（MB）。
const List<int> kLvmPeOptions = <int>[1, 2, 4, 8, 16, 32, 64];

/// 默认输入。
const LvmInput kDefaultLvmInput = LvmInput(
  diskCount: 4,
  diskSize: 2,
  diskUnit: DiskUnit.tb,
  peSizeMb: 4,
  vgReservePercent: 10,
  vgName: 'vg_data',
  fsOverheadPercent: 2,
  lvs: <LvSpec>[
    LvSpec(name: 'lv_root', sizeGb: 50, fs: LvFs.xfs),
    LvSpec(name: 'lv_var', sizeGb: 100, fs: LvFs.xfs),
    LvSpec(name: 'lv_home', sizeGb: 200, fs: LvFs.xfs),
    LvSpec(name: 'lv_swap', sizeGb: 16, fs: LvFs.swap),
  ],
);

/// 预设。
class LvmPreset {
  const LvmPreset({
    required this.key,
    required this.labelKey,
    required this.lvs,
    this.vgReservePercent,
  });

  final String key;
  final String labelKey;
  final List<LvSpec> lvs;
  final double? vgReservePercent;
}

/// 方案预设。
const List<LvmPreset> kLvmPresets = <LvmPreset>[
  LvmPreset(
    key: 'general',
    labelKey: 'presetGeneral',
    lvs: <LvSpec>[
      LvSpec(name: 'lv_root', sizeGb: 50, fs: LvFs.xfs),
      LvSpec(name: 'lv_var', sizeGb: 100, fs: LvFs.xfs),
      LvSpec(name: 'lv_home', sizeGb: 200, fs: LvFs.xfs),
      LvSpec(name: 'lv_swap', sizeGb: 16, fs: LvFs.swap),
    ],
  ),
  LvmPreset(
    key: 'database',
    labelKey: 'presetDatabase',
    vgReservePercent: 20,
    lvs: <LvSpec>[
      LvSpec(name: 'lv_root', sizeGb: 50, fs: LvFs.xfs),
      LvSpec(name: 'lv_data', sizeGb: 500, fs: LvFs.xfs),
      LvSpec(name: 'lv_log', sizeGb: 100, fs: LvFs.xfs),
      LvSpec(name: 'lv_swap', sizeGb: 32, fs: LvFs.swap),
    ],
  ),
  LvmPreset(
    key: 'single-root',
    labelKey: 'presetSingleRoot',
    vgReservePercent: 10,
    lvs: <LvSpec>[LvSpec(name: 'lv_root', sizeGb: 0, fs: LvFs.xfs)],
  ),
];

/// 单位换算为 GB。
double diskUnitToGb(double size, DiskUnit unit) =>
    unit == DiskUnit.tb ? size * 1024 : size;

/// 生成设备名。
List<String> lvmDeviceNames(int count) => List<String>.generate(
  count,
  (i) => '/dev/sd${String.fromCharCode(98 + i)}',
);

double _clampPercent(double v) => v.clamp(0, 99).toDouble();

/// 计算 LVM。
LvmResult computeLvm(LvmInput input) {
  final rawGb =
      (input.diskCount < 0 ? 0 : input.diskCount) *
      diskUnitToGb(input.diskSize < 0 ? 0 : input.diskSize, input.diskUnit);
  final vgTotalGb = rawGb * (1 - _clampPercent(input.vgReservePercent) / 100);
  final peGb = (input.peSizeMb < 1 ? 1 : input.peSizeMb) / 1024;
  final rawPes = vgTotalGb / peGb;
  final metadataGb = (input.diskCount < 0 ? 0 : input.diskCount) / 1024;
  final usableForPes = vgTotalGb - metadataGb > 0
      ? vgTotalGb - metadataGb
      : 0.0;
  final peCount = (usableForPes / peGb).floor();
  final peAlignedGb = peCount * peGb;
  final vgReserveGb = rawGb - vgTotalGb;
  final lvs = input.lvs
      .map((lv) => lv.sizeGb <= 0 ? lv.copyWith(sizeGb: peAlignedGb) : lv)
      .toList();
  final allocatedGb = lvs.fold<double>(
    0,
    (s, lv) => s + (lv.sizeGb < 0 ? 0 : lv.sizeGb),
  );
  final remainingGb = peAlignedGb - allocatedGb;
  final fsOverheadGb = lvs
      .where((lv) => lv.fs != LvFs.swap)
      .fold<double>(
        0,
        (s, lv) =>
            s +
            (lv.sizeGb < 0 ? 0 : lv.sizeGb) *
                _clampPercent(input.fsOverheadPercent) /
                100,
      );
  final writableGb = allocatedGb - fsOverheadGb > 0
      ? allocatedGb - fsOverheadGb
      : 0.0;
  final usagePercent = peAlignedGb > 0 ? allocatedGb / peAlignedGb * 100 : 0.0;

  String? error;
  if (input.diskCount < 1) {
    error = '磁盘数量至少为 1';
  } else if (rawGb <= 0) {
    error = '单盘容量必须大于 0';
  } else if (input.lvs.isEmpty) {
    error = '至少需要规划一个逻辑卷';
  } else if (remainingGb < 0) {
    error = '逻辑卷总容量超出 VG 可用容量 ${formatLvmGb(-remainingGb)}';
  } else if (rawPes < 1) {
    error = '可用容量不足一个 PE';
  }
  return LvmResult(
    rawGb: rawGb,
    vgTotalGb: vgTotalGb,
    peCount: peCount,
    peAlignedGb: peAlignedGb,
    metadataGb: metadataGb,
    vgReserveGb: vgReserveGb,
    allocatedGb: allocatedGb,
    remainingGb: remainingGb < 0 ? 0 : remainingGb,
    fsOverheadGb: fsOverheadGb,
    writableGb: writableGb,
    usagePercent: usagePercent,
    error: error,
  );
}

String _stripZero(String s) => s
    .replaceFirst(RegExp(r'\.0+$'), '')
    .replaceFirst(RegExp(r'(\.\d*?)0+$'), r'$1');

/// 格式化容量（GB/TB）。
String formatLvmGb(double gb) {
  if (gb.isNaN || gb.isInfinite) return '-';
  if (gb.abs() >= 1024) {
    return '${_stripZero((gb / 1024).toStringAsFixed(2))} TB';
  }
  return '${_stripZero(gb.toStringAsFixed(2))} GB';
}

/// 生成创建与挂载命令。
String buildLvmCommands(LvmInput input, LvmResult result) {
  final devs = lvmDeviceNames(input.diskCount < 1 ? 1 : input.diskCount);
  final vg = input.vgName.trim().isEmpty ? 'vg_data' : input.vgName.trim();
  final lines = <String>[
    '# 1. 创建物理卷',
    'pvcreate ${devs.join(' ')}',
    '',
    '# 2. 创建卷组（PE 大小 ${input.peSizeMb}MB）',
    'vgcreate -s ${input.peSizeMb}M $vg ${devs.join(' ')}',
    '',
    '# 3. 创建逻辑卷',
    '# 执行前确认磁盘上没有需要保留的数据',
  ];
  final lvs = input.lvs
      .map(
        (lv) => lv.sizeGb <= 0
            ? lv.copyWith(sizeGb: result.peAlignedGb.floorToDouble())
            : lv,
      )
      .toList();
  for (final lv in lvs) {
    lines.add(
      'lvcreate -L ${formatLvmGb(lv.sizeGb)} -n ${lv.name.isEmpty ? 'lv' : lv.name} $vg',
    );
  }
  lines.add('');
  lines.add('# 4. 格式化与挂载');
  for (final lv in lvs) {
    final name = lv.name.isEmpty ? 'lv' : lv.name;
    final path = '/dev/$vg/$name';
    if (lv.fs == LvFs.swap) {
      lines.add('mkswap $path && swapon $path');
    } else {
      lines.add('mkfs.${lv.fs.name} $path && mount $path /mnt/$name');
    }
  }
  if (result.remainingGb > 0) {
    lines.add('');
    lines.add('# 剩余 ${formatLvmGb(result.remainingGb)} 预留在 VG 中，可随时扩容或做快照');
  }
  return lines.join('\n');
}

/// 解析逻辑卷文本（每行：名称, 大小GB, 文件系统）。
List<LvSpec> parseLvmSpecs(String text) {
  final out = <LvSpec>[];
  for (final raw in text.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final parts = line.split(RegExp(r'[,，\s]+'));
    if (parts.isEmpty) continue;
    final name = parts[0];
    final size = parts.length > 1 ? double.tryParse(parts[1]) ?? 0 : 0.0;
    final fs = switch (parts.length > 2 ? parts[2].toLowerCase() : 'xfs') {
      'ext4' => LvFs.ext4,
      'swap' => LvFs.swap,
      _ => LvFs.xfs,
    };
    out.add(LvSpec(name: name, sizeGb: size, fs: fs));
  }
  return out;
}

/// 序列化逻辑卷列表为文本。
String serializeLvmSpecs(List<LvSpec> lvs) =>
    lvs.map((lv) => '${lv.name}, ${lv.sizeGb}, ${lv.fs.name}').join('\n');
