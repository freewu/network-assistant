/// Fstab 生成与校验的计算部分（纯 Dart）。
library;

/// 文件系统类型。
const List<String> kFstabFsTypes = <String>[
  'ext4',
  'xfs',
  'btrfs',
  'swap',
  'nfs4',
  'nfs',
  'cifs',
  'tmpfs',
  'vfat',
  'none',
];

/// 一条 fstab 条目。
class FstabEntry {
  const FstabEntry({
    required this.spec,
    required this.mountPoint,
    required this.fsType,
    required this.options,
    required this.dump,
    required this.pass,
  });

  final String spec;
  final String mountPoint;
  final String fsType;
  final String options;
  final int dump;
  final int pass;

  FstabEntry copyWith({
    String? spec,
    String? mountPoint,
    String? fsType,
    String? options,
    int? dump,
    int? pass,
  }) => FstabEntry(
    spec: spec ?? this.spec,
    mountPoint: mountPoint ?? this.mountPoint,
    fsType: fsType ?? this.fsType,
    options: options ?? this.options,
    dump: dump ?? this.dump,
    pass: pass ?? this.pass,
  );
}

/// 模板定义。
class FstabPreset {
  const FstabPreset({
    required this.key,
    required this.labelKey,
    required this.entries,
  });

  final String key;
  final String labelKey;
  final List<FstabEntry> entries;
}

/// 模板集合。
const List<FstabPreset> kFstabPresets = <FstabPreset>[
  FstabPreset(
    key: 'system',
    labelKey: 'presetSystem',
    entries: [
      FstabEntry(
        spec: 'UUID=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx',
        mountPoint: '/',
        fsType: 'ext4',
        options: 'defaults',
        dump: 0,
        pass: 1,
      ),
      FstabEntry(
        spec: 'UUID=yyyyyyyy-yyyy-yyyy-yyyy-yyyyyyyyyyyy',
        mountPoint: '/boot',
        fsType: 'ext4',
        options: 'defaults',
        dump: 0,
        pass: 2,
      ),
      FstabEntry(
        spec: 'UUID=zzzzzzzz-zzzz-zzzz-zzzz-zzzzzzzzzzzz',
        mountPoint: 'none',
        fsType: 'swap',
        options: 'sw',
        dump: 0,
        pass: 0,
      ),
    ],
  ),
  FstabPreset(
    key: 'data',
    labelKey: 'presetData',
    entries: [
      FstabEntry(
        spec: 'UUID=11111111-1111-1111-1111-111111111111',
        mountPoint: '/data',
        fsType: 'ext4',
        options: 'defaults,noatime',
        dump: 0,
        pass: 2,
      ),
    ],
  ),
  FstabPreset(
    key: 'nfs',
    labelKey: 'presetNfs',
    entries: [
      FstabEntry(
        spec: '192.168.1.10:/export/data',
        mountPoint: '/mnt/data',
        fsType: 'nfs4',
        options: 'defaults,_netdev',
        dump: 0,
        pass: 0,
      ),
    ],
  ),
  FstabPreset(
    key: 'tmpfs',
    labelKey: 'presetTmpfs',
    entries: [
      FstabEntry(
        spec: 'tmpfs',
        mountPoint: '/tmp',
        fsType: 'tmpfs',
        options: 'defaults,size=4G',
        dump: 0,
        pass: 0,
      ),
    ],
  ),
  FstabPreset(
    key: 'bind',
    labelKey: 'presetBind',
    entries: [
      FstabEntry(
        spec: '/data/app',
        mountPoint: '/var/www/app',
        fsType: 'none',
        options: 'bind,ro',
        dump: 0,
        pass: 0,
      ),
    ],
  ),
];

/// 默认新条目。
const FstabEntry kDefaultFstabEntry = FstabEntry(
  spec: '',
  mountPoint: '',
  fsType: 'ext4',
  options: 'defaults',
  dump: 0,
  pass: 2,
);

/// 取模板条目副本。
List<FstabEntry> presetFstabEntries(String key) {
  for (final preset in kFstabPresets) {
    if (preset.key == key) return [...preset.entries];
  }
  return const <FstabEntry>[];
}

List<String> _optionTokens(String options) =>
    options.split(',').map((x) => x.trim()).where((x) => x.isNotEmpty).toList();

/// 校验问题条目。
class FstabIssue {
  const FstabIssue({
    required this.isError,
    required this.index,
    required this.code,
    this.args = const <Object>[],
  });

  final bool isError;
  final int index;
  final String code;
  final List<Object> args;
}

/// 校验 fstab 条目列表。
List<FstabIssue> validateFstab(List<FstabEntry> entries) {
  final issues = <FstabIssue>[];
  final seen = <String, int>{};
  for (var index = 0; index < entries.length; index++) {
    final e = entries[index];
    final line = index + 1;
    final spec = e.spec.trim();
    final mp = e.mountPoint.trim();
    final options = e.options.trim();
    void add(bool isError, String code, [List<Object> args = const []]) {
      issues.add(
        FstabIssue(
          isError: isError,
          index: index,
          code: code,
          args: [line, ...args],
        ),
      );
    }

    if (spec.isEmpty) add(true, 'specEmpty');
    if (RegExp(r'\s').hasMatch(spec)) add(true, 'specSpace');
    if (e.fsType == 'swap') {
      if (mp.isNotEmpty && mp != 'none' && mp != 'swap') {
        add(false, 'swapMount');
      }
      if (options.isNotEmpty && !_optionTokens(options).contains('sw')) {
        add(false, 'swapOpt');
      }
      if (e.pass != 0) add(false, 'swapPass');
    } else {
      if (mp.isEmpty) {
        add(true, 'mpEmpty');
      } else if (!mp.startsWith('/')) {
        add(true, 'mpAbs');
      }
      if (RegExp(r'\s').hasMatch(mp)) add(true, 'mpSpace');
      if (mp.isNotEmpty) {
        final prev = seen[mp];
        if (prev != null) {
          add(true, 'mpDuplicate', [mp, prev + 1]);
        } else {
          seen[mp] = index;
        }
      }
    }
    if (options.isEmpty) add(true, 'optEmpty');
    if (RegExp(r'\s').hasMatch(options)) add(true, 'optSpace');
    if (![0, 1, 2].contains(e.dump)) add(true, 'dumpInvalid');
    if (![0, 1, 2].contains(e.pass)) add(true, 'passInvalid');
    final tokens = _optionTokens(options);
    if (['nfs', 'nfs4', 'cifs'].contains(e.fsType) &&
        !tokens.contains('_netdev')) {
      add(false, 'netdev');
    }
    if (e.fsType == 'tmpfs' && !tokens.any((t) => t.startsWith('size='))) {
      add(false, 'tmpfsSize');
    }
    if (e.fsType == 'none' && !tokens.contains('bind')) {
      add(false, 'bindOpt');
    }
    if (mp == '/' && e.fsType != 'swap' && e.pass != 1) {
      add(false, 'rootPass');
    }
    if (e.fsType != 'swap' && mp.isNotEmpty && e.pass == 1 && mp != '/') {
      add(false, 'nonRootPass');
    }
  }
  return issues;
}

/// 生成 /etc/fstab 文本。
String buildFstab(List<FstabEntry> entries) {
  final rows = entries
      .map(
        (e) => [
          e.spec.trim(),
          e.mountPoint.trim(),
          e.fsType,
          e.options.trim(),
          '${e.dump}',
          '${e.pass}',
        ],
      )
      .toList();
  final widths = [0, 1, 2, 3].map((c) {
    var w = 1;
    for (final r in rows) {
      if (r[c].length > w) w = r[c].length;
    }
    return w;
  }).toList();
  final lines = <String>[
    '# /etc/fstab',
    '# 修改前请先备份：cp /etc/fstab /etc/fstab.bak',
    '# <file system>  <mount point>  <type>  <options>  <dump>  <pass>',
  ];
  for (final r in rows) {
    lines.add(
      '${r[0].padRight(widths[0])}  ${r[1].padRight(widths[1])}  '
      '${r[2].padRight(widths[2])}  ${r[3].padRight(widths[3])}  '
      '${r[4]}  ${r[5]}',
    );
  }
  return lines.join('\n');
}

/// 生成应用与验证命令。
String buildFstabApplyCommands(List<FstabEntry> entries) {
  final mountPoints = <String>{
    for (final e in entries)
      if (e.fsType != 'swap' &&
          e.mountPoint.startsWith('/') &&
          e.mountPoint != '/')
        e.mountPoint.trim(),
  }.toList();
  final lines = <String>[
    '# 1. 先创建挂载点（已存在会自动忽略）',
    mountPoints.isNotEmpty
        ? 'sudo mkdir -p ${mountPoints.join(' ')}'
        : '# 无需要创建的挂载点',
    '# 2. 逐条测试挂载, 只影响当前会话',
  ];
  for (final e in entries) {
    if (e.fsType != 'swap' && e.mountPoint.startsWith('/')) {
      lines.add('sudo mount ${e.mountPoint.trim()}');
    } else if (e.fsType == 'swap') {
      lines.add('sudo swapon ${e.spec.trim()}');
    }
  }
  lines.addAll([
    '# 3. 确认无误再写入 /etc/fstab 并整体校验',
    'sudo cp /etc/fstab /etc/fstab.bak',
    'sudo mount -a',
    'findmnt --verify --verbose',
  ]);
  return lines.join('\n');
}
