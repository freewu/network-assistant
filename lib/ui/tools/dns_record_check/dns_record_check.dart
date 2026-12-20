/// DNS 记录校验器的计算部分（纯 Dart）。
library;

import '../../../core/ipv4.dart';
import '../../../core/ipv6.dart';

/// DNS 记录类型。
enum DnsRecordType { a, aaaa, cname, mx, txt, ns, ptr }

const Map<String, DnsRecordType> _typesByName = <String, DnsRecordType>{
  'A': DnsRecordType.a,
  'AAAA': DnsRecordType.aaaa,
  'CNAME': DnsRecordType.cname,
  'MX': DnsRecordType.mx,
  'TXT': DnsRecordType.txt,
  'NS': DnsRecordType.ns,
  'PTR': DnsRecordType.ptr,
};

String dnsTypeLabel(DnsRecordType type) => switch (type) {
  DnsRecordType.a => 'A',
  DnsRecordType.aaaa => 'AAAA',
  DnsRecordType.cname => 'CNAME',
  DnsRecordType.mx => 'MX',
  DnsRecordType.txt => 'TXT',
  DnsRecordType.ns => 'NS',
  DnsRecordType.ptr => 'PTR',
};

/// 问题等级。
enum DnsIssueLevel { warning, error }

/// 一条问题。
class DnsIssue {
  const DnsIssue({
    required this.line,
    required this.code,
    required this.level,
    this.detail,
  });

  final int line;
  final String code;
  final DnsIssueLevel level;
  final String? detail;
}

/// 记录行状态。
enum DnsRecordStatus { ok, warning, error }

/// 一条解析后的记录。
class DnsRecordRow {
  DnsRecordRow({
    required this.line,
    required this.raw,
    required this.name,
    this.ttl,
    this.type,
    this.value = '',
    this.priority,
  });

  final int line;
  final String raw;
  final String name;
  int? ttl;
  DnsRecordType? type;
  String value;
  int? priority;
  final List<DnsIssue> issues = <DnsIssue>[];
  DnsRecordStatus status = DnsRecordStatus.ok;
}

/// 汇总信息。
class DnsCheckSummary {
  const DnsCheckSummary({
    required this.total,
    required this.ok,
    required this.warning,
    required this.error,
  });

  final int total;
  final int ok;
  final int warning;
  final int error;
}

/// 一次校验结果。
class DnsCheckResult {
  const DnsCheckResult({
    required this.rows,
    required this.issues,
    required this.summary,
  });

  final List<DnsRecordRow> rows;
  final List<DnsIssue> issues;
  final DnsCheckSummary summary;
}

/// 示例输入。
const String kDnsSample =
    '@ 3600 A 192.168.1.10\n'
    'www 3600 CNAME example.com.\n'
    'www 3600 A 192.168.1.11\n'
    'mail 3600 A 999.1.1.1\n'
    '@ 3600 MX 10 mail.example.com.\n'
    '@ 3600 TXT "v=spf1 include:_spf.example.com ~all"\n'
    'api 3600 AAAA 2001:db8::1\n'
    'ns1 3600 A 192.168.1.53\n'
    'dup 3600 A 10.0.0.1\n'
    'dup 3600 A 10.0.0.1';

void _addIssue(
  DnsRecordRow row,
  String code,
  DnsIssueLevel level, {
  String? detail,
}) {
  row.issues.add(
    DnsIssue(line: row.line, code: code, level: level, detail: detail),
  );
}

/// 校验带点域名（允许 `_`、通配符、根 `@`）。
bool isValidHostname(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return false;
  if (trimmed == '@') return true;
  final noDot = trimmed.endsWith('.')
      ? trimmed.substring(0, trimmed.length - 1)
      : trimmed;
  if (noDot.isEmpty || noDot.length > 253) return false;
  final labelPattern = RegExp(r'^[A-Za-z0-9_-]+$');
  for (final label in noDot.split('.')) {
    if (label.isEmpty || label.length > 63) return false;
    if (label == '*') continue;
    if (!labelPattern.hasMatch(label)) return false;
    if (label.startsWith('-') || label.endsWith('-')) return false;
  }
  return true;
}

/// 解析并校验 DNS zone 记录行。
DnsCheckResult checkDnsRecords(String text) {
  final rows = <DnsRecordRow>[];
  final lines = text.split(RegExp(r'\r?\n'));
  for (var index = 0; index < lines.length; index++) {
    final lineNo = index + 1;
    final line = lines[index].trim();
    if (line.isEmpty || line.startsWith(';') || line.startsWith('#')) {
      continue;
    }
    final tokens = line.split(RegExp(r'\s+'));
    final row = DnsRecordRow(
      line: lineNo,
      raw: line,
      name: tokens.isEmpty ? '' : tokens.removeAt(0),
    );
    if (tokens.isEmpty) {
      _addIssue(row, 'invalidFormat', DnsIssueLevel.error);
      rows.add(row);
      continue;
    }
    if (RegExp(r'^\d+$').hasMatch(tokens[0])) {
      final ttl = int.parse(tokens.removeAt(0));
      if (ttl > 2147483647) {
        _addIssue(row, 'invalidTtl', DnsIssueLevel.error, detail: '$ttl');
      }
      row.ttl = ttl;
    }
    final typeRaw = tokens.isEmpty ? '' : tokens.removeAt(0).toUpperCase();
    final type = _typesByName[typeRaw];
    if (type == null) {
      row.value = tokens.join(' ');
      _addIssue(
        row,
        'invalidType',
        DnsIssueLevel.error,
        detail: typeRaw.isEmpty ? '?' : typeRaw,
      );
      if (!isValidHostname(row.name)) {
        _addIssue(row, 'invalidName', DnsIssueLevel.error, detail: row.name);
      }
      rows.add(row);
      continue;
    }
    row.type = type;
    row.value = tokens.join(' ');
    if (!isValidHostname(row.name)) {
      _addIssue(row, 'invalidName', DnsIssueLevel.error, detail: row.name);
    }
    if (row.value.isEmpty) {
      _addIssue(row, 'emptyValue', DnsIssueLevel.error);
      rows.add(row);
      continue;
    }
    final value = row.value;
    switch (type) {
      case DnsRecordType.a:
        if (parseIpv4(value) == null) {
          _addIssue(row, 'invalidIpv4', DnsIssueLevel.error, detail: value);
        }
      case DnsRecordType.aaaa:
        if (parseIpv6(value) == null) {
          _addIssue(row, 'invalidIpv6', DnsIssueLevel.error, detail: value);
        }
      case DnsRecordType.cname:
      case DnsRecordType.ns:
      case DnsRecordType.ptr:
        if (!isValidHostname(value)) {
          _addIssue(row, 'invalidHost', DnsIssueLevel.error, detail: value);
        }
      case DnsRecordType.mx:
        final parts = value
            .split(RegExp(r'\s+'))
            .where((part) => part.isNotEmpty)
            .toList();
        if (parts.length < 2) {
          _addIssue(row, 'invalidMx', DnsIssueLevel.error, detail: value);
          break;
        }
        final priority = int.tryParse(parts[0]);
        if (priority == null || priority < 0 || priority > 65535) {
          _addIssue(
            row,
            'invalidPriority',
            DnsIssueLevel.error,
            detail: parts[0],
          );
        } else {
          row.priority = priority;
        }
        if (!isValidHostname(parts[1])) {
          _addIssue(row, 'invalidHost', DnsIssueLevel.error, detail: parts[1]);
        }
      case DnsRecordType.txt:
        break;
    }
    rows.add(row);
  }
  // 重复记录检测
  final seen = <String, int>{};
  for (final row in rows) {
    if (row.type == null || row.value.isEmpty) continue;
    final normalizedValue = row.type == DnsRecordType.mx
        ? row.value.replaceAll(RegExp(r'\s+'), ' ')
        : row.value;
    final key =
        '${row.name.toLowerCase()}|${dnsTypeLabel(row.type!)}|$normalizedValue';
    final previous = seen[key];
    if (previous != null) {
      _addIssue(
        row,
        'duplicate',
        DnsIssueLevel.warning,
        detail: 'line $previous',
      );
    } else {
      seen[key] = row.line;
    }
  }
  // 同一名称 CNAME 冲突检测
  final byName = <String, List<DnsRecordRow>>{};
  for (final row in rows) {
    if (row.name.isEmpty || row.type == null) continue;
    final name = row.name.toLowerCase();
    (byName[name] ??= <DnsRecordRow>[]).add(row);
  }
  for (final entry in byName.entries) {
    final group = entry.value;
    if (group.length < 2) continue;
    final cnames = group
        .where((row) => row.type == DnsRecordType.cname)
        .toList();
    if (cnames.isEmpty) continue;
    for (final row in group) {
      _addIssue(
        row,
        'cnameConflict',
        DnsIssueLevel.error,
        detail: '${entry.key} (${dnsTypeLabel(row.type!)})',
      );
    }
    for (final row in cnames.skip(1)) {
      _addIssue(row, 'cnameMultiple', DnsIssueLevel.error, detail: entry.key);
    }
  }
  for (final row in rows) {
    if (row.issues.any((issue) => issue.level == DnsIssueLevel.error)) {
      row.status = DnsRecordStatus.error;
    } else if (row.issues.isNotEmpty) {
      row.status = DnsRecordStatus.warning;
    }
  }
  final issues = <DnsIssue>[for (final row in rows) ...row.issues];
  return DnsCheckResult(
    rows: rows,
    issues: issues,
    summary: DnsCheckSummary(
      total: rows.length,
      ok: rows.where((row) => row.status == DnsRecordStatus.ok).length,
      warning: rows
          .where((row) => row.status == DnsRecordStatus.warning)
          .length,
      error: rows.where((row) => row.status == DnsRecordStatus.error).length,
    ),
  );
}
