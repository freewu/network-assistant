import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'net_types.dart';

/// 发一个 GET 请求，返回状态码与响应正文（UTF-8）。
///
/// 断网、超时、TLS 失败都会转成 [NetError]，由工具页面给出本地化提示。
Future<NetReply> netGet(
  Uri uri, {
  Duration timeout = const Duration(seconds: 15),
  Map<String, String> headers = const <String, String>{},
}) async {
  final client = HttpClient()
    ..connectionTimeout = timeout
    ..userAgent =
        'network-assistant/1.0 (+https://github.com/freewu/network-assistant)';
  try {
    final request = await client.getUrl(uri).timeout(timeout);
    headers.forEach(request.headers.set);
    final response = await request.close().timeout(timeout);
    final body = await utf8.decodeStream(response).timeout(timeout);
    return NetReply(response.statusCode, body);
  } on TimeoutException {
    throw const NetError(NetErrorKind.timeout);
  } on SocketException catch (error) {
    throw NetError(NetErrorKind.network, error.message);
  } on HandshakeException catch (error) {
    throw NetError(NetErrorKind.network, error.message);
  } on HttpException catch (error) {
    throw NetError(NetErrorKind.network, error.message);
  } finally {
    client.close(force: true);
  }
}
