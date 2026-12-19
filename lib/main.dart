import 'package:flutter/material.dart';

import 'app.dart';
import 'l10n/app_language.dart';
import 'state/settings_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // 首次启动跟随系统语言，之后以设置页里存的为准。
  final language = AppLanguage.fromLocale(
    WidgetsBinding.instance.platformDispatcher.locale,
  );
  runApp(NetworkAssistantApp(settings: SettingsController(language: language)));
}
