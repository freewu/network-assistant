/// 联网工具共用的请求 / 错误类型。
library;

/// 一次 GET 请求的结果。
class NetReply {
  const NetReply(this.status, this.body);

  /// HTTP 状态码。
  final int status;

  /// 响应正文（UTF-8 解码后）。
  final String body;

  /// 2xx 才算成功。
  bool get ok => status >= 200 && status < 300;
}

/// 请求失败的原因，工具页按它给出本地化提示。
enum NetErrorKind {
  /// 断网、DNS 解析失败、TLS 握手失败等。
  network,

  /// 超过超时时间还没返回。
  timeout,

  /// 接口返回了非 2xx 状态码。
  status,

  /// 当前平台不支持（浏览器里既没有 ICMP 也没有裸 TCP）。
  unsupported,

  /// 接口返回了内容，但解析不出来（结构变了 / 不是 JSON）。
  parse,
}

/// 网络请求失败，[detail] 是原始错误信息（只用于排查，不直接展示）。
class NetError implements Exception {
  const NetError(this.kind, [this.detail]);

  final NetErrorKind kind;
  final String? detail;

  @override
  String toString() =>
      'NetError(${kind.name})${detail == null ? '' : ': $detail'}';
}
