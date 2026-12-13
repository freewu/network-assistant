/// TCP 连通性探测（ping / 端口扫描）。
///
/// 桌面与移动端用 `dart:io` 的 Socket 连一下再断开，浏览器里没有裸 TCP，
/// 所以 Web 版只报「不支持」，对应的工具在 Web 上也不展示。
library;

export 'net_probe_io.dart' if (dart.library.js_interop) 'net_probe_web.dart';
