/// dmesg 关键字过滤的计算部分（纯 Dart）。
library;

/// 关键字分组。
class KeywordGroup {
  const KeywordGroup({
    required this.key,
    required this.labelKey,
    required this.descKey,
    required this.keywords,
  });

  final String key;
  final String labelKey;
  final String descKey;
  final List<String> keywords;
}

/// 内置关键字分组。
const List<KeywordGroup> kDmesgGroups = <KeywordGroup>[
  KeywordGroup(
    key: 'mem',
    labelKey: 'grpMem',
    descKey: 'grpMemDesc',
    keywords: [
      'Out of memory',
      'oom-kill',
      'Killed process',
      'invoked oom-killer',
      'page allocation failure',
    ],
  ),
  KeywordGroup(
    key: 'io',
    labelKey: 'grpIo',
    descKey: 'grpIoDesc',
    keywords: [
      'I/O error',
      'blk_update_request',
      'EXT4-fs error',
      'Buffer I/O error',
    ],
  ),
  KeywordGroup(
    key: 'net',
    labelKey: 'grpNet',
    descKey: 'grpNetDesc',
    keywords: ['Link is Down', 'Link is Up', 'bond'],
  ),
  KeywordGroup(
    key: 'kernel',
    labelKey: 'grpKernel',
    descKey: 'grpKernelDesc',
    keywords: [
      'BUG:',
      'Call Trace',
      'kernel panic',
      'general protection fault',
      'Oops',
    ],
  ),
  KeywordGroup(
    key: 'hw',
    labelKey: 'grpHw',
    descKey: 'grpHwDesc',
    keywords: ['MCE', 'EDAC'],
  ),
  KeywordGroup(
    key: 'driver',
    labelKey: 'grpDriver',
    descKey: 'grpDriverDesc',
    keywords: ['firmware', 'Unknown symbol'],
  ),
  KeywordGroup(
    key: 'usb',
    labelKey: 'grpUsb',
    descKey: 'grpUsbDesc',
    keywords: ['usb', 'disconnect'],
  ),
];

/// 所有分组键。
final List<String> kDmesgAllGroupKeys = kDmesgGroups.map((g) => g.key).toList();

/// 内置关键字总数。
final int kDmesgTotalKeywords = kDmesgGroups.fold(
  0,
  (sum, g) => sum + g.keywords.length,
);

/// 过滤选项。
class DmesgFilterOptions {
  const DmesgFilterOptions({
    required this.enabledGroups,
    this.customKeywords = '',
    this.regexMode = false,
    this.dedup = true,
    this.minLevel = 'all',
  });

  final List<String> enabledGroups;
  final String customKeywords;
  final bool regexMode;
  final bool dedup;
  final String minLevel;
}

/// 过滤结果条目。
class DmesgEntry {
  DmesgEntry({
    required this.raw,
    required this.level,
    required this.groups,
    required this.matches,
    this.count = 1,
  });

  final String raw;
  final String? level;
  final List<String> groups;
  final List<String> matches;
  int count;
}

/// 过滤结果。
class DmesgResult {
  const DmesgResult({
    required this.entries,
    required this.totalLines,
    required this.matchedLines,
    required this.uniqueLines,
    required this.duplicateRemoved,
    required this.keywordCount,
  });

  final List<DmesgEntry> entries;
  final int totalLines;
  final int matchedLines;
  final int uniqueLines;
  final int duplicateRemoved;
  final int keywordCount;
}

const List<String> kDmesgLevelNames = <String>[
  'emerg',
  'alert',
  'crit',
  'err',
  'warn',
  'notice',
  'info',
  'debug',
];

const Map<String, int> _levelRank = <String, int>{
  'emerg': 0,
  'panic': 0,
  'alert': 1,
  'crit': 2,
  'err': 3,
  'error': 3,
  'warn': 4,
  'warning': 4,
  'notice': 5,
  'info': 6,
  'debug': 7,
};

String? _normalizeLevel(String name) {
  final low = name.toLowerCase();
  if (low == 'warning') return 'warn';
  if (low == 'error') return 'err';
  if (_levelRank.containsKey(low)) return low;
  return null;
}

/// 解析日志级别。
({String? level, int? rank}) parseDmesgLevel(String line) {
  final raw = RegExp(r'^\s*<(\d+)>').firstMatch(line);
  if (raw != null) {
    final n = int.parse(raw[1]!);
    if (n >= 0 && n <= 7) return (level: kDmesgLevelNames[n], rank: n);
  }
  final facility = RegExp(
    r'^\s*kern\s*:\s*([a-zA-Z]+)\s*:',
    caseSensitive: false,
  ).firstMatch(line);
  if (facility != null) {
    final level = _normalizeLevel(facility[1]!);
    if (level != null) return (level: level, rank: _levelRank[level]);
  }
  return (level: null, rank: null);
}

/// 去掉级别前缀与时间戳，用于去重判断。
String dmesgDedupKey(String line) {
  var s = line.trim();
  s = s.replaceFirst(RegExp(r'^<\d+>\s*'), '');
  s = s.replaceFirst(
    RegExp(r'^kern\s*:\s*[a-zA-Z]+\s*:\s*', caseSensitive: false),
    '',
  );
  s = s.replaceFirst(RegExp(r'^\[[^\]]*\]\s*'), '');
  return s.trim();
}

/// 拆分自定义关键字。
List<String> parseDmesgKeywords(String text) => text
    .split(RegExp(r'[\n,]+'))
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .toList();

/// 转义正则元字符。
String escapeDmesgRegex(String s) =>
    s.replaceAllMapped(RegExp(r'[.*+?^${}()|[\]\\]'), (m) => '\\${m[0]}');

class _CompiledTerm {
  _CompiledTerm(this.raw, this.group, this.test);

  final String raw;
  final String? group;
  final bool Function(String) test;
}

List<_CompiledTerm> _compileTerms(DmesgFilterOptions opts) {
  final terms = <_CompiledTerm>[];
  final enabled = opts.enabledGroups.toSet();
  for (final group in kDmesgGroups) {
    if (!enabled.contains(group.key)) continue;
    for (final kw in group.keywords) {
      final low = kw.toLowerCase();
      terms.add(
        _CompiledTerm(
          kw,
          group.key,
          (line) => line.toLowerCase().contains(low),
        ),
      );
    }
  }
  for (final kw in parseDmesgKeywords(opts.customKeywords)) {
    if (opts.regexMode) {
      try {
        final re = RegExp(kw, caseSensitive: false);
        terms.add(_CompiledTerm(kw, null, re.hasMatch));
      } catch (_) {
        // 非法正则静默跳过。
      }
    } else {
      final low = kw.toLowerCase();
      terms.add(
        _CompiledTerm(kw, null, (line) => line.toLowerCase().contains(low)),
      );
    }
  }
  return terms;
}

/// 统计启用的关键字数量。
int countDmesgKeywords(List<String> enabledGroups, String customKeywords) {
  final enabled = enabledGroups.toSet();
  var n = 0;
  for (final group in kDmesgGroups) {
    if (enabled.contains(group.key)) n += group.keywords.length;
  }
  return n + parseDmesgKeywords(customKeywords).length;
}

/// 过滤日志。
DmesgResult filterDmesg(String log, DmesgFilterOptions opts) {
  final lines = log
      .replaceAll(RegExp(r'\r\n?'), '\n')
      .split('\n')
      .where((l) => l.trim().isNotEmpty)
      .toList();
  final terms = _compileTerms(opts);
  final keywordCount = countDmesgKeywords(
    opts.enabledGroups,
    opts.customKeywords,
  );
  final threshold = opts.minLevel == 'warn'
      ? 4
      : opts.minLevel == 'err'
      ? 3
      : null;
  final entries = <DmesgEntry>[];
  final seen = <String, DmesgEntry>{};
  var matchedLines = 0;
  for (final line in lines) {
    if (terms.isEmpty) continue;
    final parsed = parseDmesgLevel(line);
    if (threshold != null &&
        (parsed.rank == null || parsed.rank! > threshold)) {
      continue;
    }
    final hits = terms.where((term) => term.test(line)).toList();
    if (hits.isEmpty) continue;
    matchedLines++;
    final entry = DmesgEntry(
      raw: line,
      level: parsed.level,
      groups: <String>{
        for (final h in hits)
          if (h.group != null) h.group!,
      }.toList(),
      matches: <String>{for (final h in hits) h.raw}.toList(),
    );
    if (opts.dedup) {
      final key = dmesgDedupKey(line);
      final prev = seen[key];
      if (prev != null) {
        prev.count++;
        continue;
      }
      seen[key] = entry;
    }
    entries.add(entry);
  }
  return DmesgResult(
    entries: entries,
    totalLines: lines.length,
    matchedLines: matchedLines,
    uniqueLines: entries.length,
    duplicateRemoved: matchedLines - entries.length,
    keywordCount: keywordCount,
  );
}

/// 生成高亮正则。
RegExp? buildDmesgHighlight(DmesgFilterOptions opts) {
  final patterns = <String>[];
  final enabled = opts.enabledGroups.toSet();
  for (final group in kDmesgGroups) {
    if (!enabled.contains(group.key)) continue;
    for (final kw in group.keywords) {
      patterns.add(escapeDmesgRegex(kw));
    }
  }
  for (final kw in parseDmesgKeywords(opts.customKeywords)) {
    if (opts.regexMode) {
      try {
        RegExp(kw);
        patterns.add(kw);
      } catch (_) {}
    } else {
      patterns.add(escapeDmesgRegex(kw));
    }
  }
  if (patterns.isEmpty) return null;
  try {
    return RegExp('(${patterns.join('|')})', caseSensitive: false);
  } catch (_) {
    return null;
  }
}

/// 生成过滤命令。
String buildDmesgCommand(DmesgFilterOptions opts) {
  final patterns = <String>[];
  final enabled = opts.enabledGroups.toSet();
  for (final group in kDmesgGroups) {
    if (!enabled.contains(group.key)) continue;
    for (final kw in group.keywords) {
      patterns.add(escapeDmesgRegex(kw));
    }
  }
  for (final kw in parseDmesgKeywords(opts.customKeywords)) {
    patterns.add(opts.regexMode ? kw : escapeDmesgRegex(kw));
  }
  if (patterns.isEmpty) {
    return '# 请至少选择一个关键字分组或填写自定义关键字';
  }
  final pattern = patterns.join('|');
  final levels = opts.minLevel == 'warn'
      ? 'emerg,alert,crit,err,warn'
      : opts.minLevel == 'err'
      ? 'emerg,alert,crit,err'
      : 'err,warn';
  final lines = <String>[
    '# 带时间戳过滤关键词（最常用）',
    "dmesg -T | grep -Ei '$pattern'",
    '# 只看指定级别',
    'dmesg -T --level=$levels',
    '# 上一次启动的内核日志（排查已重启机器）',
    "journalctl -k -b -1 --no-pager | grep -Ei '$pattern'",
  ];
  if (opts.dedup) {
    lines.add('# 去重（相同内容只保留首次；按整行去重）');
    lines.add("dmesg -T | grep -Ei '$pattern' | awk '!seen[\$0]++'");
  }
  lines.add('# 实时跟踪');
  lines.add('dmesg -T -w');
  return lines.join('\n');
}

/// 示例日志。
const String kDmesgSample =
    '''[    0.000000] Linux version 6.1.0-18-amd64 (debian-kernel@lists.debian.org)
[   12.345678] usb 1-1: new high-speed USB device number 2 using ehci-pci
[  101.234567] Out of memory: Killed process 1234 (java) total-vm:2048000kB
[  102.000000] EXT4-fs error (device sda1): ext4_find_entry:1455: inode #2: comm ls: reading directory
[  102.000000] EXT4-fs error (device sda1): ext4_find_entry:1455: inode #2: comm ls: reading directory
<4>[  200.100000] usb 1-1: reset high-speed USB device number 2 using ehci-pci
<3>[  201.200000] I/O error, dev sda, sector 12345 op 0x0:(READ)
kern  :warn  : [  300.000000] e1000e 0000:00:1f.6 eth0: NIC Link is Down
[Tue Sep 10 12:00:00 2024] Call Trace:
kern  :err   : [  310.000000] BUG: unable to handle page fault for address: ffffffff81000000''';
