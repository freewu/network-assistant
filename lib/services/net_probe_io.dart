import 'dart:async';
import 'dart:io';

/// 当前平台是否支持 TCP 探测。
const bool kProbeSupported = true;

/// 连一次 TCP，返回毫秒数；连不上返回 null。
///
/// 返回的是浮点毫秒，局域网里几十微秒也能看出来。
Future<double?> tcpPing(
  String host,
  int port, {
  Duration timeout = const Duration(seconds: 2),
}) async {
  final watch = Stopwatch()..start();
  Socket? socket;
  try {
    socket = await Socket.connect(host, port, timeout: timeout);
    watch.stop();
    return watch.elapsedMicroseconds / 1000;
  } on SocketException {
    return null;
  } on TimeoutException {
    return null;
  } finally {
    socket?.destroy();
  }
}

/// 端口是否开放（能建立 TCP 连接）。
Future<bool> tcpPortOpen(
  String host,
  int port, {
  Duration timeout = const Duration(milliseconds: 800),
}) async {
  Socket? socket;
  try {
    socket = await Socket.connect(host, port, timeout: timeout);
    return true;
  } on SocketException {
    return false;
  } on TimeoutException {
    return false;
  } finally {
    socket?.destroy();
  }
}
