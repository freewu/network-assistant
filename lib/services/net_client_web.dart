import 'net_types.dart';

/// Web 版占位实现：浏览器里跨域请求不可控，这些工具在 Web 上不展示。
Future<NetReply> netGet(
  Uri uri, {
  Duration timeout = const Duration(seconds: 15),
  Map<String, String> headers = const <String, String>{},
}) async => throw const NetError(NetErrorKind.unsupported);
