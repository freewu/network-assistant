/// 「网络诊断」的三个 tab：TCP ping / 端口扫描 / 下载测速。
const int kNetDiagTabCount = 3;

/// 一次 ping 的结果汇总。
class PingStats {
  PingStats(this.samples);

  /// 每次探测的耗时（毫秒）；超时记 null。
  final List<double?> samples;

  int get sent => samples.length;

  int get received => samples.where((sample) => sample != null).length;

  /// 丢包率（0 ~ 1）。
  double get loss => sent == 0 ? 0 : (sent - received) / sent;

  List<double> get _ok => <double>[for (final sample in samples) ?sample];

  double? get min => _ok.isEmpty ? null : _ok.reduce((a, b) => a < b ? a : b);

  double? get max => _ok.isEmpty ? null : _ok.reduce((a, b) => a > b ? a : b);

  double? get avg =>
      _ok.isEmpty ? null : _ok.reduce((a, b) => a + b) / _ok.length;
}

/// 解析端口列表：支持 `80`、`22,80,443`、`1-1024`、空格 / 换行分隔。
///
/// 返回去重并排好序的端口；超出 512 个或有不合法片段时返回 null，
/// 免得一个手滑把 /0 扫一遍。
List<int>? parsePortList(String text) {
  final ports = <int>{};
  for (final part in text.split(RegExp(r'[,\s，、]+'))) {
    final piece = part.trim();
    if (piece.isEmpty) continue;
    final dash = piece.indexOf('-');
    if (dash > 0) {
      final start = int.tryParse(piece.substring(0, dash));
      final end = int.tryParse(piece.substring(dash + 1));
      if (start == null || end == null) return null;
      if (start < 1 || end > 65535 || start > end) return null;
      for (var port = start; port <= end; port++) {
        ports.add(port);
        if (ports.length > 512) return null;
      }
    } else {
      final port = int.tryParse(piece);
      if (port == null || port < 1 || port > 65535) return null;
      ports.add(port);
    }
  }
  if (ports.isEmpty) return null;
  return ports.toList()..sort();
}

/// 限并发地跑一批任务，避免同时开几百个 socket。
Future<List<T>> mapConcurrent<S, T>(
  List<S> items,
  int limit,
  Future<T> Function(S item) task,
) async {
  final results = List<T?>.filled(items.length, null);
  var next = 0;
  Future<void> worker() async {
    while (true) {
      final index = next;
      next += 1;
      if (index >= items.length) return;
      results[index] = await task(items[index]);
    }
  }

  await Future.wait([
    for (var i = 0; i < (limit < items.length ? limit : items.length); i++)
      worker(),
  ]);
  return <T>[for (final result in results) result as T];
}

/// 下载测速用的地址：默认 Cloudflare 的公共测速端点。
const String kDefaultSpeedUrl = 'https://speed.cloudflare.com/__down';

/// 拼出「下载 [bytes] 字节」的地址。
Uri speedTestUri(String base, int bytes) {
  final trimmed = base.trim();
  final separator = trimmed.contains('?') ? '&' : '?';
  return Uri.parse('$trimmed${separator}bytes=$bytes');
}
