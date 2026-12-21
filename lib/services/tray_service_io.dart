import 'dart:io';

import 'package:flutter/services.dart';

/// 与 windows/runner/tray_icon.cpp 通信的通道名。
const MethodChannel _channel = MethodChannel('network_assistant/tray');

/// 当前平台是否支持系统托盘（只有 Windows 桌面版）。
bool get traySupported => Platform.isWindows;

/// 托盘菜单里切换「关闭时最小化到托盘」时的回调。
void Function(bool value)? _onCloseToTrayChanged;

/// 托盘菜单里切换界面语言时的回调（参数是语言代码）。
void Function(String code)? _onLanguageChanged;

/// 托盘菜单里切换展示模式时的回调（参数是模式代码）。
void Function(String code)? _onThemeModeChanged;

/// 初始化托盘：菜单文案跟着界面语言走，同时同步当前语言、展示模式与
/// 「关闭时最小化到托盘」。
///
/// [languages] / [languageCodes] 与 [themeModes] / [themeModeCodes] 是托盘
/// 子菜单的显示文案与对应代码，顺序一一对应。
///
/// 通道没准备好（非 Windows 或测试环境）时静默忽略。
Future<void> initTray({
  required List<String> labels,
  required bool closeToTray,
  required String language,
  required List<String> languages,
  required List<String> languageCodes,
  required String themeMode,
  required List<String> themeModes,
  required List<String> themeModeCodes,
  required bool isDark,
}) async {
  if (!traySupported) return;
  try {
    await _channel.invokeMethod<void>('init', <String, Object>{
      'labels': labels,
      'closeToTray': closeToTray,
      'language': language,
      'languages': languages,
      'languageCodes': languageCodes,
      'themeMode': themeMode,
      'themeModes': themeModes,
      'themeModeCodes': themeModeCodes,
      'isDark': isDark,
    });
    _channel.setMethodCallHandler((call) async {
      final arguments = call.arguments;
      if (call.method == 'closeToTrayChanged' && arguments is bool) {
        _onCloseToTrayChanged?.call(arguments);
      } else if (call.method == 'languageChanged' && arguments is String) {
        _onLanguageChanged?.call(arguments);
      } else if (call.method == 'themeModeChanged' && arguments is String) {
        _onThemeModeChanged?.call(arguments);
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

/// 注册「用户从托盘菜单切换了语言」的回调。
void setTrayLanguageHandler(void Function(String code)? handler) {
  _onLanguageChanged = handler;
}

/// 注册「用户从托盘菜单切换了展示模式」的回调。
void setTrayThemeModeHandler(void Function(String code)? handler) {
  _onThemeModeChanged = handler;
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
