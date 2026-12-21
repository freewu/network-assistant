import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_assistant/services/tray_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('network_assistant/tray');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  test('托盘初始化同步语言与展示模式子菜单', () async {
    if (!traySupported) return;
    MethodCall? captured;
    messenger.setMockMethodCallHandler(channel, (call) async {
      captured = call;
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await initTray(
      labels: const ['显示主窗口', '隐藏到托盘', '退出', '语言', '展示模式'],
      closeToTray: true,
      language: 'en',
      languages: const ['简体中文', '繁體中文', 'English', '日本語', 'Español'],
      languageCodes: const ['zh-Hans', 'zh-Hant', 'en', 'ja', 'es'],
      themeMode: 'dark',
      themeModes: const ['跟随系统', '浅色', '深色'],
      themeModeCodes: const ['system', 'light', 'dark'],
      isDark: true,
    );

    expect(captured?.method, 'init');
    final args = captured!.arguments as Map<Object?, Object?>;
    expect(args['labels'], ['显示主窗口', '隐藏到托盘', '退出', '语言', '展示模式']);
    expect(args['language'], 'en');
    expect(args['languageCodes'], ['zh-Hans', 'zh-Hant', 'en', 'ja', 'es']);
    expect(args['languages'], ['简体中文', '繁體中文', 'English', '日本語', 'Español']);
    expect(args['themeMode'], 'dark');
    expect(args['themeModes'], ['跟随系统', '浅色', '深色']);
    expect(args['themeModeCodes'], ['system', 'light', 'dark']);
    expect(args['isDark'], isTrue);

    // 浅色展示模式会把解析后的明暗一起通知原生侧切换托盘图标。
    captured = null;
    await initTray(
      labels: const ['显示主窗口', '隐藏到托盘', '退出', '语言', '展示模式'],
      closeToTray: false,
      language: 'zh-Hans',
      languages: const ['简体中文', 'English'],
      languageCodes: const ['zh-Hans', 'en'],
      themeMode: 'light',
      themeModes: const ['跟随系统', '浅色', '深色'],
      themeModeCodes: const ['system', 'light', 'dark'],
      isDark: false,
    );
    final lightArgs = captured!.arguments as Map<Object?, Object?>;
    expect(lightArgs['themeMode'], 'light');
    expect(lightArgs['isDark'], isFalse);
    expect(lightArgs['closeToTray'], isFalse);
  });
}
