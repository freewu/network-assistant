/// Web 端没有系统托盘：全部空实现，设置页也不会显示相关开关。
library;

/// Web 不支持托盘。
bool get traySupported => false;

/// 空实现。
Future<void> initTray({
  required List<String> labels,
  required bool closeToTray,
}) async {}

/// 空实现。
void setTrayCloseToTrayHandler(void Function(bool value)? handler) {}

/// 空实现。
Future<void> setTrayCloseToTray(bool value) async {}

/// 空实现。
Future<void> quitApp() async {}
