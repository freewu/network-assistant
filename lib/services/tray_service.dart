/// 系统托盘（Windows 任务栏通知区）能力。
///
/// 只有 Windows 桌面版有原生托盘：关窗口时隐藏到托盘、托盘菜单切显示 / 退出。
/// 其他平台（含 Web）走空实现，设置页据此隐藏相关开关。
library;

export 'tray_service_io.dart'
    if (dart.library.js_interop) 'tray_service_web.dart';
