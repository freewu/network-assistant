/// 端口速率双工看板的计算部分（纯 Dart）。
library;

/// 双工模式。
enum DuplexMode { full, half }

/// 端口状态。
enum PortStatus { ok, warning, error }

/// 解析出的一行端口。
class PortRow {
  const PortRow({
    required this.port,
    required this.speed,
    required this.duplex,
    required this.halfDuplex,
    required this.speedMismatch,
    required this.status,
  });

  final String port;
  final int speed;
  final DuplexMode duplex;
  final bool halfDuplex;
  final bool speedMismatch;
  final PortStatus status;
}

/// 汇总信息。
class PortSummary {
  const PortSummary({
    required this.total,
    required this.ok,
    required this.halfDuplex,
    required this.speedMismatch,
  });

  final int total;
  final int ok;
  final int halfDuplex;
  final int speedMismatch;
}

/// 一次解析结果。
class PortParseResult {
  const PortParseResult({
    required this.rows,
    required this.invalid,
    required this.summary,
    required this.expectedSpeed,
  });

  final List<PortRow> rows;
  final List<String> invalid;
  final PortSummary summary;
  final int expectedSpeed;
}

/// 示例输入。
const String kPortSample =
    'Gi0/1 1000 full\n'
    'Gi0/2 100 full\n'
    'Gi0/3 1000 half\n'
    'Gi0/4 100 half\n'
    'Gi0/5 1000 full';

/// 常用速率预设（Mbps）。
const List<int> kSpeedPresets = <int>[
  10,
  100,
  1000,
  2500,
  10000,
  25000,
  40000,
  100000,
];

/// 解析单行 "端口 速率 双工"。
({String port, int speed, DuplexMode duplex})? parsePortLine(String line) {
  final parts = line.trim().split(RegExp(r'\s+'))
    ..removeWhere((part) => part.isEmpty);
  if (parts.length < 3) return null;
  final port = parts[0];
  final speed = int.tryParse(parts[1]);
  if (port.isEmpty || speed == null || speed <= 0) return null;
  final duplexText = parts[2].toLowerCase();
  final DuplexMode duplex;
  switch (duplexText) {
    case 'full':
    case 'f':
      duplex = DuplexMode.full;
    case 'half':
    case 'h':
      duplex = DuplexMode.half;
    default:
      return null;
  }
  return (port: port, speed: speed, duplex: duplex);
}

/// 批量解析端口行，并按期望速率标注。
PortParseResult parsePortLines(String text, int expectedSpeed) {
  final rows = <PortRow>[];
  final invalid = <String>[];
  for (final raw in text.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final parsed = parsePortLine(line);
    if (parsed == null) {
      invalid.add(line);
      continue;
    }
    final halfDuplex = parsed.duplex == DuplexMode.half;
    final speedMismatch = parsed.speed != expectedSpeed;
    final status = speedMismatch
        ? PortStatus.error
        : halfDuplex
        ? PortStatus.warning
        : PortStatus.ok;
    rows.add(
      PortRow(
        port: parsed.port,
        speed: parsed.speed,
        duplex: parsed.duplex,
        halfDuplex: halfDuplex,
        speedMismatch: speedMismatch,
        status: status,
      ),
    );
  }
  return PortParseResult(
    rows: rows,
    invalid: invalid,
    summary: PortSummary(
      total: rows.length,
      ok: rows.where((row) => row.status == PortStatus.ok).length,
      halfDuplex: rows.where((row) => row.halfDuplex).length,
      speedMismatch: rows.where((row) => row.speedMismatch).length,
    ),
    expectedSpeed: expectedSpeed,
  );
}

/// 速率显示：1000 → 1G，100 → 100M。
String formatSpeed(int speed) {
  if (speed >= 1000) {
    final g = speed / 1000;
    final text = g == g.truncateToDouble()
        ? g.toStringAsFixed(0)
        : g.toString();
    return '${text}G';
  }
  return '${speed}M';
}
