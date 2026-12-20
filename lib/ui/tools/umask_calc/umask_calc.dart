/// Umask 与文件权限的计算部分（纯 Dart）。
library;

/// umask 与默认权限换算结果。
class UmaskPerms {
  const UmaskPerms({
    required this.umask,
    required this.fileMode,
    required this.dirMode,
    required this.removed,
  });

  final int umask;
  final int fileMode;
  final int dirMode;
  final int removed;
}

/// 解析 umask 文本（如 022 / 27 / 0777），非法返回 null。
int? parseUmask(String text) {
  final s = text.trim();
  if (!RegExp(r'^0?[0-7]{2,3}$').hasMatch(s)) return null;
  final value = int.parse(s, radix: 8);
  return value >= 0 && value <= 0x1FF ? value : null;
}

/// 八进制权限串（含特殊位：如 4755 / 644）。
String umaskOctalOf(int mode) =>
    (mode & 0xFFF).toRadixString(8).padLeft(3, '0');

/// rwx 符号权限（9 位，含 setuid/setgid/sticky 的 s/S/t/T）。
String umaskSymbolicOf(int mode) {
  final special = (mode >> 9) & 7;
  String one(int bits, bool specialBit, String setCh) {
    var out = bits & 4 != 0 ? 'r' : '-';
    out += bits & 2 != 0 ? 'w' : '-';
    if (specialBit) {
      out += bits & 1 != 0 ? setCh : setCh.toUpperCase();
    } else {
      out += bits & 1 != 0 ? 'x' : '-';
    }
    return out;
  }

  return one((mode >> 6) & 7, (special & 4) != 0, 's') +
      one((mode >> 3) & 7, (special & 2) != 0, 's') +
      one(mode & 7, (special & 1) != 0, 't');
}

/// umask 换算新建文件（666 − umask）与新建目录（777 − umask）默认权限。
UmaskPerms umaskPerms(int umask) {
  final u = umask & 0x1FF;
  return UmaskPerms(
    umask: u,
    fileMode: 0x1B6 & ~u,
    dirMode: 0x1FF & ~u,
    removed: u,
  );
}

/// chmod 符号写法（如 u=rw,g=r,o=r，特殊位加 u+s / g+s / +t）。
String umaskSymbolicSpec(int mode) {
  final special = (mode >> 9) & 7;
  final targets = <({String name, int bits, bool set, String ch})>[
    (name: 'u', bits: (mode >> 6) & 7, set: (special & 4) != 0, ch: 'u+s'),
    (name: 'g', bits: (mode >> 3) & 7, set: (special & 2) != 0, ch: 'g+s'),
    (name: 'o', bits: mode & 7, set: (special & 1) != 0, ch: '+t'),
  ];
  final parts = <String>[];
  for (final t in targets) {
    final chars =
        '${t.bits & 4 != 0 ? 'r' : ''}'
        '${t.bits & 2 != 0 ? 'w' : ''}'
        '${t.bits & 1 != 0 ? 'x' : ''}';
    parts.add('${t.name}=$chars');
    if (t.set) parts.add(t.ch);
  }
  return parts.join(',');
}

/// 生成两条 chmod 命令（数字 / 符号）。
({String octal, String symbolic}) umaskChmodCommands(
  int mode, {
  String target = '<文件或目录>',
}) => (
  octal: 'chmod ${umaskOctalOf(mode)} $target',
  symbolic: 'chmod ${umaskSymbolicSpec(mode)} $target',
);

/// 常见权限对照表条目。
class UmaskPermRow {
  const UmaskPermRow({
    required this.octal,
    required this.symbolic,
    required this.usageKey,
    required this.noteKey,
  });

  final String octal;
  final String symbolic;
  final String usageKey;
  final String noteKey;
}

/// 常见权限对照表。
const List<UmaskPermRow> kUmaskPermTable = <UmaskPermRow>[
  UmaskPermRow(
    octal: '600',
    symbolic: 'rw-------',
    usageKey: 'u600',
    noteKey: 'n600',
  ),
  UmaskPermRow(
    octal: '640',
    symbolic: 'rw-r-----',
    usageKey: 'u640',
    noteKey: 'n640',
  ),
  UmaskPermRow(
    octal: '644',
    symbolic: 'rw-r--r--',
    usageKey: 'u644',
    noteKey: 'n644',
  ),
  UmaskPermRow(
    octal: '660',
    symbolic: 'rw-rw----',
    usageKey: 'u660',
    noteKey: 'n660',
  ),
  UmaskPermRow(
    octal: '664',
    symbolic: 'rw-rw-r--',
    usageKey: 'u664',
    noteKey: 'n664',
  ),
  UmaskPermRow(
    octal: '666',
    symbolic: 'rw-rw-rw-',
    usageKey: 'u666',
    noteKey: 'n666',
  ),
  UmaskPermRow(
    octal: '700',
    symbolic: 'rwx------',
    usageKey: 'u700',
    noteKey: 'n700',
  ),
  UmaskPermRow(
    octal: '750',
    symbolic: 'rwxr-x---',
    usageKey: 'u750',
    noteKey: 'n750',
  ),
  UmaskPermRow(
    octal: '755',
    symbolic: 'rwxr-xr-x',
    usageKey: 'u755',
    noteKey: 'n755',
  ),
  UmaskPermRow(
    octal: '775',
    symbolic: 'rwxrwxr-x',
    usageKey: 'u775',
    noteKey: 'n775',
  ),
  UmaskPermRow(
    octal: '777',
    symbolic: 'rwxrwxrwx',
    usageKey: 'u777',
    noteKey: 'n777',
  ),
  UmaskPermRow(
    octal: '1777',
    symbolic: 'rwxrwxrwt',
    usageKey: 'u1777',
    noteKey: 'n1777',
  ),
];

/// umask 预设。
const List<({String value, String labelKey, String descKey})> kUmaskPresets =
    <({String value, String labelKey, String descKey})>[
      (value: '022', labelKey: 'preset022', descKey: 'preset022Desc'),
      (value: '027', labelKey: 'preset027', descKey: 'preset027Desc'),
      (value: '077', labelKey: 'preset077', descKey: 'preset077Desc'),
      (value: '002', labelKey: 'preset002', descKey: 'preset002Desc'),
    ];
