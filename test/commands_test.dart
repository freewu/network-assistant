import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_assistant/l10n/app_i18n.dart';
import 'package:network_assistant/l10n/app_language.dart';
import 'package:network_assistant/l10n/command_strings.dart';
import 'package:network_assistant/services/command_store.dart';
import 'package:network_assistant/state/settings_controller.dart';
import 'package:network_assistant/theme/app_theme.dart';
import 'package:network_assistant/ui/commands/commands_tab.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('命令文案', () {
    test('五种语言都提供文案，示例关键词为网络命令', () {
      for (final language in AppLanguage.values) {
        final ct = CommandStrings.of(language);
        expect(ct.title, isNotEmpty);
        expect(ct.overview(2, 3), contains('2'));
        expect(ct.searchEmptyHint, isNotEmpty);
        expect(ct.settingsCardHint, isNotEmpty);
      }
      expect(
        CommandStrings.of(AppLanguage.zhHans).searchEmptyHint,
        contains('ping'),
      );
      expect(CommandStrings.of(AppLanguage.en).title, 'Commands');
      expect(t.navCommands, isNotEmpty);
    });
  });

  group('命令速查数据', () {
    test('只导出网络相关手册，分类计数与数据一致', () async {
      final store = await CommandStore.instance();
      expect(store.totalSheets, greaterThan(0));
      expect(store.totalCommands, greaterThan(0));
      expect(store.meta.source, contains('tool.geek.cab'));
      expect(store.meta.generatedAt, isNotEmpty);

      final categories = store.categories();
      expect(categories, isNotEmpty);
      final totalByCategory = categories.fold<int>(
        0,
        (sum, category) => sum + category.sheetCount,
      );
      expect(totalByCategory, store.totalSheets);

      final slugs = store.cheatSheets().map((sheet) => sheet.slug).toSet();
      expect(
        slugs,
        containsAll(<String>[
          'curl-commands',
          'tcpdump-commands',
          'nmap-commands',
          'nc-commands',
          'tc-commands',
          'linux-perf-commands',
          'k8s-commands',
          'nginx-commands',
          'docker-commands',
          'esxcli-commands',
        ]),
      );
      expect(slugs.any((slug) => slug.contains('mysql')), isFalse);
      expect(slugs.any((slug) => slug.contains('redis')), isFalse);
    });

    test('按分类筛选、搜索手册与全局命令检索', () async {
      final store = await CommandStore.instance();
      final category = store.categories().first;
      final sheets = store.cheatSheets(categoryKey: category.key);
      expect(sheets.length, category.sheetCount);
      expect(
        sheets.every((sheet) => sheet.categoryKey == category.key),
        isTrue,
      );

      expect(
        store.searchSheets('nmap').map((sheet) => sheet.slug),
        contains('nmap-commands'),
      );
      final hits = store.search('ping');
      expect(hits, isNotEmpty);
      expect(
        hits.every(
          (hit) =>
              hit.command.toLowerCase().contains('ping') ||
              hit.description.toLowerCase().contains('ping'),
        ),
        isTrue,
      );
      expect(hits.first.sheetName, isNotNull);
    });

    test('详情按关键词过滤分组与命令', () async {
      final store = await CommandStore.instance();
      final sheet = store.cheatSheetBySlug('curl-commands')!;
      final detail = store.detail(sheet.id)!;
      expect(detail.groups, isNotEmpty);
      expect(detail.commandCount, greaterThan(0));

      final filtered = store.detail(sheet.id, query: 'POST')!;
      expect(filtered.commandCount, lessThan(detail.commandCount));
      for (final group in filtered.groups) {
        expect(group.commands, isNotEmpty);
        for (final command in group.commands) {
          expect(
            command.command.toLowerCase().contains('post') ||
                command.description.toLowerCase().contains('post'),
            isTrue,
          );
        }
      }
    });
  });

  group('命令页', () {
    for (final language in AppLanguage.values) {
      testWidgets('在 ${language.code} 下渲染标题并搜索', (tester) async {
        await tester.binding.setSurfaceSize(const Size(420, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        applyAppLanguage(language);
        final settings = SettingsController(language: language);
        currentSettings = settings;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            home: Scaffold(body: CommandsTab()),
          ),
        );
        await tester.pumpAndSettle();

        final ct = CommandStrings.of(language);
        expect(find.text(ct.title), findsWidgets);
        expect(find.byType(TextField), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'ping');
        await tester.pumpAndSettle();
        expect(find.text(ct.searchResults), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      });
    }
  });
}
