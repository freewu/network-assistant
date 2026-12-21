import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_assistant/l10n/app_i18n.dart';
import 'package:network_assistant/l10n/app_language.dart';
import 'package:network_assistant/l10n/command_strings.dart';
import 'package:network_assistant/services/command_store.dart';
import 'package:network_assistant/services/settings_store.dart';
import 'package:network_assistant/state/settings_controller.dart';
import 'package:network_assistant/theme/app_theme.dart';
import 'package:network_assistant/ui/commands/commands_tab.dart';

/// 测试用的内存设置存储：不碰开发机上的 `settings.json`。
class _MemorySettingsStore extends SettingsStore {
  _MemorySettingsStore([Map<String, String>? initial])
    : values = <String, String>{...?initial};

  final Map<String, String> values;

  @override
  Future<Map<String, String>> readAll() async => Map<String, String>.of(values);

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // 数据源在 setUpAll 里提前载入，单个 widget 测试单独跑时也能命中缓存。
  setUpAll(() async {
    await CommandStore.instance();
  });

  group('命令文案', () {
    test('五种语言都提供文案，示例关键词为网络命令', () {
      for (final language in AppLanguage.values) {
        final ct = CommandStrings.of(language);
        expect(ct.title, isNotEmpty);
        expect(ct.overview(2, 3), contains('2'));
        expect(ct.searchEmptyHint, isNotEmpty);
        expect(ct.settingsCardHint, isNotEmpty);
        expect(ct.pinnedSheets, isNotEmpty);
        expect(ct.otherSheets, isNotEmpty);
        expect(ct.pinnedCount(1, 3), contains('1'));
        expect(ct.pinLimit(3), contains('3'));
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

  group('命令置顶', () {
    late _MemorySettingsStore store;

    setUp(() {
      store = _MemorySettingsStore();
      SettingsController.defaultStore = store;
    });

    tearDown(() {
      SettingsController.defaultStore = null;
      currentSettings = null;
    });

    test('置顶状态持久化，与工具各自计数，上限调小会裁剪', () async {
      final settings = SettingsController(language: AppLanguage.zhHans);
      await settings.load();

      expect(await settings.togglePinnedCommand('curl-commands'), isTrue);
      expect(await settings.togglePinnedCommand('nmap-commands'), isTrue);
      expect(await settings.togglePinnedCommand('tcpdump-commands'), isTrue);
      expect(await settings.togglePinnedCommand('nc-commands'), isFalse);
      expect(settings.isCommandPinned('curl-commands'), isTrue);
      expect(settings.pinnedCommands, hasLength(3));
      expect(
        store.values['pinned_commands'],
        'curl-commands,nmap-commands,tcpdump-commands',
      );

      // 工具与命令手册各自独立计数：工具置顶不受命令占满影响。
      expect(await settings.togglePinned('ip_calc'), isTrue);
      expect(settings.pinnedTools, <String>['ip_calc']);

      await settings.setPinnedLimit(2);
      expect(settings.pinnedLimit, 2);
      expect(settings.pinnedCommands, <String>[
        'curl-commands',
        'nmap-commands',
      ]);
      expect(store.values['pinned_commands'], 'curl-commands,nmap-commands');

      // 重新读盘后仍是裁剪后的状态。
      final reloaded = SettingsController(language: AppLanguage.zhHans);
      await reloaded.load();
      expect(reloaded.pinnedCommands, <String>[
        'curl-commands',
        'nmap-commands',
      ]);
      expect(reloaded.pinnedTools, <String>['ip_calc']);

      // 取消置顶会同步写盘。
      expect(await reloaded.togglePinnedCommand('curl-commands'), isTrue);
      expect(store.values['pinned_commands'], 'nmap-commands');
    });

    testWidgets('命令页可置顶手册、筛选时隐藏置顶分区', (tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      applyAppLanguage(AppLanguage.zhHans);
      final settings = SettingsController(language: AppLanguage.zhHans);
      currentSettings = settings;
      final data = await CommandStore.instance();
      final first = data.cheatSheets().first;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: const Scaffold(body: CommandsTab()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(ct.pinnedSheets), findsNothing);

      await tester.tap(find.byKey(Key('cheatsheet-pin-${first.slug}')));
      await tester.pumpAndSettle();
      expect(settings.pinnedCommands, <String>[first.slug]);
      expect(store.values['pinned_commands'], first.slug);
      expect(find.text(ct.pinnedSheets), findsOneWidget);
      expect(find.text(ct.pinnedCount(1, 3)), findsOneWidget);
      expect(find.text(ct.otherSheets), findsOneWidget);

      // 搜索时不单列置顶分区。
      await tester.enterText(find.byKey(const Key('commands-search')), 'curl');
      await tester.pumpAndSettle();
      expect(find.text(ct.pinnedSheets), findsNothing);
      expect(find.text(ct.otherSheets), findsNothing);

      // 清空搜索后置顶分区回来，再点图钉取消置顶。
      await tester.tap(find.byKey(const Key('commands-search-clear')));
      await tester.pumpAndSettle();
      expect(find.text(ct.pinnedSheets), findsOneWidget);
      await tester.tap(find.byKey(Key('cheatsheet-pin-${first.slug}')));
      await tester.pumpAndSettle();
      expect(settings.pinnedCommands, isEmpty);
      expect(find.text(ct.pinnedSheets), findsNothing);
      expect(store.values['pinned_commands'], '');
    });

    testWidgets('置顶已满时提示上限', (tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      applyAppLanguage(AppLanguage.zhHans);
      final settings = SettingsController(language: AppLanguage.zhHans);
      currentSettings = settings;
      final data = await CommandStore.instance();
      final sheets = data.cheatSheets();
      for (final sheet in sheets.take(3)) {
        expect(await settings.togglePinnedCommand(sheet.slug), isTrue);
      }
      final next = sheets[3];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: const Scaffold(body: CommandsTab()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('cheatsheet-pin-${next.slug}')));
      await tester.pumpAndSettle();
      expect(find.text(ct.pinLimit(3)), findsOneWidget);
      expect(settings.pinnedCommands, hasLength(3));
      expect(settings.isCommandPinned(next.slug), isFalse);
    });
  });
}
