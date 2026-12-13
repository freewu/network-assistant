import 'net_types.dart';

/// 浏览器里没有裸 TCP，探测功能一律不可用。
const bool kProbeSupported = false;

Future<double?> tcpPing(
  String host,
  int port, {
  Duration timeout = const Duration(seconds: 2),
}) async => throw const NetError(NetErrorKind.unsupported);

Future<bool> tcpPortOpen(
  String host,
  int port, {
  Duration timeout = const Duration(milliseconds: 800),
}) async => throw const NetError(NetErrorKind.unsupported);
