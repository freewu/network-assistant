import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_assistant/l10n/app_i18n.dart';
import 'package:network_assistant/l10n/app_language.dart';
import 'package:network_assistant/state/app_appearance.dart';
import 'package:network_assistant/state/settings_controller.dart';
import 'package:network_assistant/theme/app_theme.dart';
import 'package:network_assistant/ui/settings_page.dart';
import 'package:network_assistant/ui/tools/tool_catalog.dart';
import 'package:network_assistant/ui/tools/cidr_overlap/cidr_overlap_page.dart';
import 'package:network_assistant/ui/tools/mac_vendor/mac_vendor_page.dart';
import 'package:network_assistant/ui/tools/tool_category.dart';
import 'package:network_assistant/ui/tools_page.dart';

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

  testWidgets('工具页按分类展示并支持按分类搜索与筛选', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    applyAppLanguage(AppLanguage.zhHans);
    final settings = SettingsController(language: AppLanguage.zhHans);
    currentSettings = settings;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(body: ToolsPage()),
      ),
    );
    await tester.pumpAndSettle();

    // 页首标题右侧的文案靠右对齐。
    final offline = tester.widget<Text>(find.text(t.toolsOffline));
    expect(offline.textAlign, TextAlign.right);

    // 分类分区标题与分类下拉都在，交互与命令页一致。
    expect(find.byKey(const Key('tools-category-box')), findsOneWidget);
    expect(find.byKey(const Key('tools-category')), findsOneWidget);
    expect(find.text(t.toolsCategoryAll), findsOneWidget);
    expect(find.text('地址与子网'), findsWidgets);

    // 输入分类名也能搜出该类下的工具；搜索时分类下拉隐藏。
    await tester.enterText(find.byKey(const Key('tools-search')), '诊断与查询');
    await tester.pumpAndSettle();
    expect(find.text('DNS 服务器'), findsOneWidget);
    expect(find.text('子网计算器'), findsNothing);
    expect(find.byKey(const Key('tools-category')), findsNothing);

    // 清空搜索后通过分类下拉筛选，只剩该分类的工具。
    await tester.tap(find.byKey(const Key('tools-search-clear')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tools-category')));
    await tester.pumpAndSettle();
    expect(find.text('系统运维'), findsOneWidget);
    await tester.tap(find.text('系统运维'));
    await tester.pumpAndSettle();
    final dropdown = tester.widget<DropdownButton<ToolCategory?>>(
      find.byKey(const Key('tools-category')),
    );
    expect(dropdown.value, ToolCategory.ops);
    expect(find.text('Chmod 权限'), findsOneWidget);
    expect(find.text('子网计算器'), findsNothing);
  });

  testWidgets('网段重叠检测分组说明展示覆盖范围', (tester) async {
    applyAppLanguage(AppLanguage.zhHans);
    final settings = SettingsController(language: AppLanguage.zhHans);
    currentSettings = settings;

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.dark(), home: const CidrOverlapPage()),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Closure'), findsNothing);
    expect(find.textContaining('10.10.0.0/24 · 2 个成员'), findsOneWidget);
  });

  testWidgets('MAC 地址厂商可查内置 IEEE 厂商并提示本地管理地址', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    applyAppLanguage(AppLanguage.zhHans);
    final settings = SettingsController(language: AppLanguage.zhHans);
    currentSettings = settings;

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.dark(), home: const MacVendorPage()),
    );
    await tester.pumpAndSettle();

    // 点快速示例直接填入并查询 Apple 的 MA-L 记录。
    await tester.tap(find.byKey(const Key('mac-vendor-sample-sampleApple')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '00:1B:63:84:45:E6',
    );
    expect(find.text('MA-L（24 位 OUI）'), findsOneWidget);
    expect(find.textContaining('Apple, Inc.'), findsOneWidget);

    // 完整输入其他 MAC 即返回厂商名、前缀与地址。
    await tester.enterText(find.byType(TextField), '28-6F-B9-00-00-01');
    await tester.pumpAndSettle();
    expect(find.text('MA-L（24 位 OUI）'), findsOneWidget);
    expect(find.text('286FB9'), findsOneWidget);
    expect(find.textContaining('Nokia Shanghai Bell'), findsOneWidget);

    // 点击 MA-M 示例会走最长 28 位前缀匹配。
    await tester.ensureVisible(
      find.byKey(const Key('mac-vendor-sample-sampleNokia')),
    );
    await tester.tap(find.byKey(const Key('mac-vendor-sample-sampleNokia')));
    await tester.pumpAndSettle();
    expect(find.text('MA-M（28 位）'), findsOneWidget);
    expect(find.text('0C45C64'), findsOneWidget);
    expect(find.text('Nokia'), findsOneWidget);

    // 组播 / 本地管理位置位时给出提示，查不到也不报错。
    await tester.enterText(find.byType(TextField), '02:00:00:00:00:01');
    await tester.pumpAndSettle();
    expect(find.textContaining('本地管理地址'), findsOneWidget);
    expect(find.textContaining('没有以 02:00:00 开头'), findsOneWidget);

    // 输入不完整时提示补全。
    await tester.enterText(find.byType(TextField), '00:1a');
    await tester.pumpAndSettle();
    expect(find.textContaining('请输入完整的 MAC 地址'), findsOneWidget);
    // 等草稿防抖定时器落盘，避免测试结束时有挂起的 Timer。
    await tester.pump(const Duration(milliseconds: 500));
  });

  testWidgets('设置页能渲染出系统托盘开关', (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    applyAppLanguage(AppLanguage.zhHans);
    final settings = SettingsController(language: AppLanguage.zhHans);
    currentSettings = settings;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(body: SettingsPage(controller: settings)),
      ),
    );
    await tester.pumpAndSettle();

    // 只有 Windows 桌面版有这个开关，测试跑在 Windows 上
    expect(find.text(t.settingsTray), findsOneWidget);
    expect(find.text(t.settingsTrayCloseToTray), findsOneWidget);
    // 默认开着：点关闭按钮只收进托盘
    expect(settings.closeToTray, isTrue);
    final toggle = tester.widget<Switch>(
      find.byKey(const Key('settings-tray-close-to-tray')),
    );
    expect(toggle.value, isTrue);
  });

  testWidgets('设置页命令数据卡片背景跟随主题切换', (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    applyAppLanguage(AppLanguage.zhHans);
    AppColors.apply(kDarkPalette);
    final settings = SettingsController(language: AppLanguage.zhHans);
    currentSettings = settings;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(body: SettingsPage(controller: settings)),
      ),
    );
    await tester.pumpAndSettle();

    Color? cardColor() {
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byKey(const Key('settings-command-card')),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      return (box.decoration as BoxDecoration).color;
    }

    expect(cardColor(), kDarkPalette.surface);

    // 模拟切到浅色：全局配色更新并推进外观版本号，卡片必须跟着重建。
    AppColors.apply(kLightPalette);
    appAppearanceRevision.value++;
    await tester.pumpAndSettle();
    expect(cardColor(), kLightPalette.surface);
  });
}
