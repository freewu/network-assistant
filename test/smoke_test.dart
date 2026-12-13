import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_assistant/l10n/app_i18n.dart';
import 'package:network_assistant/l10n/app_language.dart';
import 'package:network_assistant/state/settings_controller.dart';
import 'package:network_assistant/theme/app_theme.dart';
import 'package:network_assistant/ui/tools/tool_catalog.dart';

/// 冒烟测试：每个工具页都能在五种语言下渲染出来，不抛异常。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final language in AppLanguage.values) {
    testWidgets('工具页在 ${language.code} 下都能渲染', (tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      applyAppLanguage(language);
      final settings = SettingsController(language: language);
      currentSettings = settings;

      for (final tool in kTools) {
        final text = tool.lang[language];
        expect(text, isNotNull, reason: '${tool.id} 缺 ${language.code}');

        late Widget page;
        await tester.pumpWidget(
          Builder(
            builder: (context) {
              page = tool.builder(context);
              return MaterialApp(theme: AppTheme.dark(), home: page);
            },
          ),
        );
        await tester.pumpAndSettle();

        // 标题栏里能看到当前语言下的工具名
        expect(
          find.text(text!.name, findRichText: true),
          findsWidgets,
          reason: '${tool.id} 的标题缺失：${text.name}',
        );

        // 卸载页面，避免下一个工具受影响
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      }
    });
  }
}
