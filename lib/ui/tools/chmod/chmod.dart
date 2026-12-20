/// chmod 权限位的计算部分（纯 Dart）。
library;

/// 权限位：特殊位各占 1 位，属主 / 属组 / 其它各 0-7。
class ChmodPerm {
  const ChmodPerm({
    required this.special,
    required this.user,
    required this.group,
    required this.other,
  });

  final int special;
  final int user;
  final int group;
  final int other;

  ChmodPerm copyWith({int? special, int? user, int? group, int? other}) =>
      ChmodPerm(
        special: special ?? this.special,
        user: user ?? this.user,
        group: group ?? this.group,
        other: other ?? this.other,
      );
}

const Map<int, String> _octToChars = <int, String>{
  0: '---',
  1: '--x',
  2: '-w-',
  3: '-wx',
  4: 'r--',
  5: 'r-x',
  6: 'rw-',
  7: 'rwx',
};

/// 0-7 转 rwx 字符。
String chmodBitsToChars(int bits) => _octToChars[bits & 7] ?? '---';

int _digit(int bits) => bits & 7;

/// 按 special 渲染 9 位 ls 符号（-rwsr-xr-x 之类）。
String lsSymbol(ChmodPerm p) {
  final base =
      chmodBitsToChars(_digit(p.user)) +
      chmodBitsToChars(_digit(p.group)) +
      chmodBitsToChars(_digit(p.other));
  final arr = base.split('');
  if (p.special & 4 != 0) arr[2] = (p.user & 1) != 0 ? 's' : 'S';
  if (p.special & 2 != 0) arr[5] = (p.group & 1) != 0 ? 's' : 'S';
  if (p.special & 1 != 0) arr[8] = (p.other & 1) != 0 ? 't' : 'T';
  return arr.join();
}

/// 数字 chmod 值：3 位（如 755）/ 有特殊位则 4 位（如 4755）。
String modeDigits(ChmodPerm p) {
  final base = '${_digit(p.user)}${_digit(p.group)}${_digit(p.other)}';
  return p.special == 0 ? base : '${p.special}$base';
}

/// 符号写法命令参数：u=rwx,g=rx,o=rx[,u+s][,g+s][,o+t]。
String symbolicMode(ChmodPerm p) {
  final parts = <String>[
    'u=${chmodBitsToChars(_digit(p.user)).replaceAll('-', '')}',
    'g=${chmodBitsToChars(_digit(p.group)).replaceAll('-', '')}',
    'o=${chmodBitsToChars(_digit(p.other)).replaceAll('-', '')}',
  ];
  if (p.special & 4 != 0) parts.add('u+s');
  if (p.special & 2 != 0) parts.add('g+s');
  if (p.special & 1 != 0) parts.add('o+t');
  return parts.join(',');
}

/// 生成 chmod 命令。
String chmodCommand(ChmodPerm p, String filename) =>
    'chmod ${modeDigits(p)} ${filename.isEmpty ? 'file' : filename}';

/// 一行权限含义。
class ChmodMeaning {
  const ChmodMeaning({
    required this.targetKey,
    required this.bits,
    required this.chars,
    required this.read,
    required this.write,
    required this.exec,
    required this.specialKey,
  });

  final String targetKey;
  final int bits;
  final String chars;
  final bool read;
  final bool write;
  final bool exec;
  final String? specialKey;
}

/// 输出可展示的含义明细。
List<ChmodMeaning> describeChmod(ChmodPerm p) {
  final rows = <({String targetKey, int bits})>[
    (targetKey: 'ownerTarget', bits: _digit(p.user)),
    (targetKey: 'groupTarget', bits: _digit(p.group)),
    (targetKey: 'otherTarget', bits: _digit(p.other)),
  ];
  return [
    for (var i = 0; i < rows.length; i++)
      ChmodMeaning(
        targetKey: rows[i].targetKey,
        bits: rows[i].bits,
        chars: chmodBitsToChars(rows[i].bits),
        read: (rows[i].bits & 4) != 0,
        write: (rows[i].bits & 2) != 0,
        exec: (rows[i].bits & 1) != 0,
        specialKey: i == 0 && (p.special & 4) != 0
            ? 'specialSetuid'
            : i == 1 && (p.special & 2) != 0
            ? 'specialSetgid'
            : i == 2 && (p.special & 1) != 0
            ? 'specialSticky'
            : null,
      ),
  ];
}

/// 解析结果。
class ChmodParseResult {
  const ChmodParseResult({this.perm, this.errorKey, this.errorArg});

  final ChmodPerm? perm;
  final String? errorKey;
  final String? errorArg;

  bool get ok => perm != null;
}

/// 数字（755/4755/0777）、ls 符号（-rwxr-xr-x）或 chmod 命令均可解读。
ChmodParseResult parseChmod(String input) {
  var s = input.trim();
  if (s.isEmpty) {
    return const ChmodParseResult(errorKey: 'errEmpty');
  }
  s = s.replaceFirst(RegExp(r'^chmod\s+', caseSensitive: false), '');
  final parts = s.split(RegExp(r'\s+'));
  final token = parts.isEmpty ? '' : parts.first;
  final lsMatch = RegExp(r'^([-dlbcps])?([rwxXsStT-]{9})$').firstMatch(token);
  if (lsMatch != null) {
    final bits9 = lsMatch[2]!;
    String groupCh(int i) => bits9.substring(3 * i, 3 * i + 3);
    final userStr = groupCh(0);
    final groupStr = groupCh(1);
    final otherStr = groupCh(2);
    final u =
        (userStr[0] == 'r' ? 4 : 0) |
        (userStr[1] == 'w' ? 2 : 0) |
        (userStr[2] == 'x' || userStr[2] == 's' ? 1 : 0);
    final g =
        (groupStr[0] == 'r' ? 4 : 0) |
        (groupStr[1] == 'w' ? 2 : 0) |
        (groupStr[2] == 'x' || groupStr[2] == 's' ? 1 : 0);
    final o =
        (otherStr[0] == 'r' ? 4 : 0) |
        (otherStr[1] == 'w' ? 2 : 0) |
        (otherStr[2] == 'x' || otherStr[2] == 't' ? 1 : 0);
    var special = 0;
    if (userStr[2] == 's' || userStr[2] == 'S') special |= 4;
    if (groupStr[2] == 's' || groupStr[2] == 'S') special |= 2;
    if (otherStr[2] == 't' || otherStr[2] == 'T') special |= 1;
    return ChmodParseResult(
      perm: ChmodPerm(special: special, user: u, group: g, other: o),
    );
  }
  if (RegExp(r'^[0-7]{3,4}$').hasMatch(token)) {
    final digits = token.padLeft(4, '0');
    return ChmodParseResult(
      perm: ChmodPerm(
        special: int.parse(digits[0]),
        user: int.parse(digits[1]),
        group: int.parse(digits[2]),
        other: int.parse(digits[3]),
      ),
    );
  }
  return ChmodParseResult(errorKey: 'errFormat', errorArg: token);
}
