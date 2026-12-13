import 'package:flutter/material.dart';

import 'app.dart';
import 'l10n/app_language.dart';
import 'state/settings_controller.dart';

void main() {
  // 要在读平台语言之前初始化绑定，否则 Web 上拿不到 platformDispatcher。
  WidgetsFlutterBinding.ensureInitialized();
  // Web 端支持 ?page=tools|settings 直接打开对应页面，
  // ?tool=cidr_overlap 直接打开某个工具，
  // ?theme=light 用浅色启动，?lang=zh-Hant|en|ja|es 指定界面语言（截图与分享用）。
  final query = Uri.base.queryParameters;
  final page = query['page'];
  // 首次启动跟随系统语言，之后以设置页里存的为准；带 ?lang= 时以链接为准。
  final deepLinkLanguage = AppLanguage.fromCode(query['lang']);
  final language =
      deepLinkLanguage ??
      AppLanguage.fromLocale(WidgetsBinding.instance.platformDispatcher.locale);
  runApp(
    NetworkAssistantApp(
      settings: SettingsController(
        language: language,
        themeMode: AppThemeMode.fromCode(query['theme']) ?? AppThemeMode.system,
      ),
      initialTab: switch (page) {
        'tools' => 1,
        'settings' => 2,
        // 只带 ?tool=xxx 时也直接停在工具页
        _ when query['tool'] != null => 1,
        _ => 0,
      },
      initialTool: query['tool'],
      deepLinkLanguage: deepLinkLanguage,
    ),
  );
}
