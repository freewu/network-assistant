import 'dart:io';

import 'package:flutter/services.dart';

/// 与 windows/runner/tray_icon.cpp 通信的通道名。
const MethodChannel _channel = MethodChannel('network_assistant/tray');

/// 当前平台是否支持系统托盘（只有 Windows 桌面版）。
bool get traySupported => Platform.isWindows;

/// 托盘菜单里切换「关闭时最小化到托盘」时的回调。
void Function(bool value)? _onCloseToTrayChanged;

/// 初始化托盘：菜单文案跟着界面语言走，同时同步「关闭时最小化到托盘」。
///
/// 通道没准备好（Web / 非 Windows / 测试环境）时静默忽略。
Future<void> initTray({
  required List<String> labels,
  required bool closeToTray,
}) async {
  if (!traySupported) return;
  try {
    await _channel.invokeMethod<void>('init', <String, Object>{
      'labels': labels,
      'closeToTray': closeToTray,
    });
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'closeToTrayChanged' && call.arguments is bool) {
        _onCloseToTrayChanged?.call(call.arguments as bool);
      }
    });
  } on MissingPluginException {
    // 原生侧还没实现（例如跑在不带 runner 的宿主里），忽略。
  } on PlatformException {
    // 同上。
  }
}

/// 注册「用户从托盘菜单切换了开关」的回调。
void setTrayCloseToTrayHandler(void Function(bool value)? handler) {
  _onCloseToTrayChanged = handler;
}

/// 同步设置页里的「关闭时最小化到托盘」。
Future<void> setTrayCloseToTray(bool value) async {
  if (!traySupported) return;
  try {
    await _channel.invokeMethod<void>('setCloseToTray', value);
  } on MissingPluginException {
    // 忽略。
  } on PlatformException {
    // 忽略。
  }
}

/// 从应用内向托盘退出（设置页 / 快捷键用）。
Future<void> quitApp() async {
  if (!traySupported) return;
  try {
    await _channel.invokeMethod<void>('quit');
  } on MissingPluginException {
    // 忽略。
  } on PlatformException {
    // 忽略。
  }
}
