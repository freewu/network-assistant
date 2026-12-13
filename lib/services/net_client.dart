/// 联网工具用的极简 HTTP 客户端。
///
/// Web 上这些工具是隐藏的（`ToolInfo.needsNetwork`），但代码仍要参与编译，
/// 所以这里用条件导入把 `dart:io` 隔开，Web 版实现只抛「不支持」。
library;

export 'net_client_io.dart' if (dart.library.js_interop) 'net_client_web.dart';
