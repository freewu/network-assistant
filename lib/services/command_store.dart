import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/command_models.dart';

/// 命令速查数据源：读取内置的网络命令速查 JSON（纯离线，无平台依赖）。
///
/// 数据文件 `assets/db/commands.json` 由 `tool/export_commands.py` 从
/// develop-assistant 的速查库中筛出网络相关手册与命令生成，保持同一套
/// 分类 / 手册 / 分组 / 命令 / 常见组合 / 常见问题的结构。
///
/// 查询都在主线程同步执行：四千多条命令一次载入后走内存检索，毫秒级。
class CommandStore {
  CommandStore._(Map<String, dynamic> root)
    : _meta = _map(root['meta']),
      _categories = <CommandCategory>[
        for (final raw in _list(root['categories']))
          CommandCategory(
            key: '${_map(raw)['key'] ?? ''}',
            name: '${_map(raw)['name'] ?? ''}',
            description: '${_map(raw)['description'] ?? ''}',
            sheetCount: 0,
          ),
      ] {
    _sheets = _parseSheets(root);
    _commands = <_CommandRecord>[
      for (var s = 0; s < _sheets.length; s++)
        for (final group in _sheets[s].groups)
          for (var c = 0; c < group.commands.length; c++)
            _CommandRecord(
              entry: CommandEntry(
                id: group.commands[c].id,
                command: group.commands[c].command,
                description: group.commands[c].description,
                sheetId: _sheets[s].sheet.id,
                sheetName: _sheets[s].sheet.name,
                groupName: group.name,
              ),
              sheetPosition: _sheets[s].position,
              commandPosition: c,
            ),
    ];
  }

  final Map<String, dynamic> _meta;
  final List<CommandCategory> _categories;
  late final List<_SheetRecord> _sheets;
  late final List<_CommandRecord> _commands;

  static CommandStore? _instance;
  static Future<CommandStore>? _opening;

  /// 资产里的数据路径。
  static const String assetPath = 'assets/db/commands.json';

  /// 打开（或复用）全局唯一的数据源。
  static Future<CommandStore> instance() {
    final opened = _instance;
    if (opened != null) return Future<CommandStore>.value(opened);
    return _opening ??= _open();
  }

  static Future<CommandStore> _open() async {
    try {
      final raw = await rootBundle.loadString(assetPath);
      final root = jsonDecode(raw);
      if (root is! Map<String, dynamic>) {
        throw const FormatException('命令数据格式不正确');
      }
      final store = CommandStore._(root);
      _instance = store;
      return store;
    } finally {
      _opening = null;
    }
  }

  /// 数据来源与生成日期，设置页展示用。
  ({String source, String generatedAt, int totalCommands, int totalSheets})
  get meta => (
    source: '${_meta['source'] ?? ''}',
    generatedAt: '${_meta['generatedAt'] ?? ''}',
    totalCommands: totalCommands,
    totalSheets: totalSheets,
  );

  /// 全部速查手册数量。
  int get totalSheets => _sheets.length;

  /// 全部命令条数。
  int get totalCommands => _commands.length;

  /// 全部领域（按页面顺序，数量按实际导出的手册统计）。
  List<CommandCategory> categories() {
    return <CommandCategory>[
      for (final category in _categories)
        CommandCategory(
          key: category.key,
          name: category.name,
          description: category.description,
          sheetCount: _sheets
              .where((record) => record.sheet.categoryKey == category.key)
              .length,
        ),
    ];
  }

  /// 速查手册列表；[categoryKey] 为空表示全部领域。
  List<CheatSheet> cheatSheets({String? categoryKey}) {
    return <CheatSheet>[
      for (final record in _sheets)
        if (categoryKey == null || record.sheet.categoryKey == categoryKey)
          record.sheet,
    ];
  }

  /// 按名称搜索命令集（速查手册）：匹配关键词的手册排在名称以关键词开头的后面。
  List<CheatSheet> searchSheets(String query, {int limit = 24}) {
    final keyword = query.trim().toLowerCase();
    if (keyword.isEmpty) return const <CheatSheet>[];
    final matched =
        <_SheetRecord>[
          for (final record in _sheets)
            if (record.sheet.name.toLowerCase().contains(keyword)) record,
        ]..sort((a, b) {
          final aPrefix = a.sheet.name.toLowerCase().startsWith(keyword)
              ? 0
              : 1;
          final bPrefix = b.sheet.name.toLowerCase().startsWith(keyword)
              ? 0
              : 1;
          if (aPrefix != bPrefix) return aPrefix - bPrefix;
          return a.position - b.position;
        });
    return <CheatSheet>[for (final record in matched.take(limit)) record.sheet];
  }

  /// 按 slug 查一部手册（深链用）。
  CheatSheet? cheatSheetBySlug(String slug) {
    for (final record in _sheets) {
      if (record.sheet.slug == slug) return record.sheet;
    }
    return null;
  }

  /// 按 id 查一部手册（搜索结果跳转用）。
  CheatSheet? cheatSheetById(int id) {
    for (final record in _sheets) {
      if (record.sheet.id == id) return record.sheet;
    }
    return null;
  }

  /// 详情：分组命令、常用组合、常见问题与「关于」。
  ///
  /// [query] 非空时只返回命中的命令，命中的分组保持原有顺序，
  /// 没有命中的分组会被丢掉。
  CheatSheetDetail? detail(int sheetId, {String? query}) {
    _SheetRecord? record;
    for (final item in _sheets) {
      if (item.sheet.id == sheetId) {
        record = item;
        break;
      }
    }
    if (record == null) return null;
    final keyword = (query ?? '').trim().toLowerCase();
    final groups = <CommandGroup>[];
    for (final group in record.groups) {
      final commands = <CommandEntry>[
        for (final entry in group.commands)
          if (keyword.isEmpty ||
              entry.command.toLowerCase().contains(keyword) ||
              entry.description.toLowerCase().contains(keyword))
            entry,
      ];
      if (keyword.isNotEmpty && commands.isEmpty) continue;
      groups.add(
        CommandGroup(
          id: group.id,
          name: group.name,
          emoji: group.emoji,
          commands: commands,
        ),
      );
    }
    return CheatSheetDetail(
      sheet: record.sheet,
      about: record.about,
      updated: record.updated,
      highlights: record.highlights,
      groups: groups,
      recipes: record.recipes,
      faqs: record.faqs,
    );
  }

  /// 全局搜索：在全部手册的命令与说明里查找。
  ///
  /// 排序规则：以关键词开头的命令优先，其次是短命令（通常更通用），
  /// 最后按手册与命令的原始顺序，保证结果稳定。
  List<CommandEntry> search(String query, {int limit = 200}) {
    final keyword = query.trim().toLowerCase();
    if (keyword.isEmpty) return const <CommandEntry>[];
    final matched =
        <_CommandRecord>[
          for (final record in _commands)
            if (record.entry.command.toLowerCase().contains(keyword) ||
                record.entry.description.toLowerCase().contains(keyword))
              record,
        ]..sort((a, b) {
          final aPrefix = a.entry.command.toLowerCase().startsWith(keyword)
              ? 0
              : 1;
          final bPrefix = b.entry.command.toLowerCase().startsWith(keyword)
              ? 0
              : 1;
          if (aPrefix != bPrefix) return aPrefix - bPrefix;
          final byLength = a.entry.command.length.compareTo(
            b.entry.command.length,
          );
          if (byLength != 0) return byLength;
          final bySheet = a.sheetPosition.compareTo(b.sheetPosition);
          if (bySheet != 0) return bySheet;
          return a.commandPosition.compareTo(b.commandPosition);
        });
    return <CommandEntry>[
      for (final record in matched.take(limit)) record.entry,
    ];
  }

  /// 关掉数据源（测试与热重启用）。
  void dispose() {
    _instance = null;
  }

  static List<_SheetRecord> _parseSheets(Map<String, dynamic> root) {
    final records = <_SheetRecord>[];
    var position = 0;
    for (final rawSheet in _list(root['sheets'])) {
      final sheetMap = _map(rawSheet);
      final groups = <_GroupRecord>[
        for (final rawGroup in _list(sheetMap['groups']))
          _GroupRecord(
            id: _int(_map(rawGroup)['id']),
            name: '${_map(rawGroup)['name'] ?? ''}',
            emoji: '${_map(rawGroup)['emoji'] ?? ''}',
            commands: <CommandEntry>[
              for (final rawCommand in _list(_map(rawGroup)['commands']))
                CommandEntry(
                  id: _int(_map(rawCommand)['id']),
                  command: '${_map(rawCommand)['command'] ?? ''}',
                  description: '${_map(rawCommand)['description'] ?? ''}',
                ),
            ],
          ),
      ];
      final sheet = CheatSheet(
        id: _int(sheetMap['id']),
        slug: '${sheetMap['slug'] ?? ''}',
        url: '${sheetMap['url'] ?? ''}',
        name: '${sheetMap['name'] ?? ''}',
        tagline: '${sheetMap['tagline'] ?? ''}',
        summary: '${sheetMap['summary'] ?? ''}',
        icon: '${sheetMap['icon'] ?? ''}',
        categoryKey: '${sheetMap['categoryKey'] ?? ''}',
        categoryName: '${sheetMap['categoryName'] ?? ''}',
        commandCount: _int(sheetMap['commandCount']),
        groupCount: _int(sheetMap['groupCount']),
      );
      records.add(
        _SheetRecord(
          sheet: sheet,
          position: position++,
          about: '${sheetMap['about'] ?? ''}',
          updated: '${sheetMap['updated'] ?? ''}',
          highlights: <String>[
            for (final item in _list(sheetMap['highlights'])) '$item',
          ],
          groups: groups,
          recipes: <CommandRecipe>[
            for (final item in _list(sheetMap['recipes']))
              CommandRecipe(
                name: '${_map(item)['name'] ?? ''}',
                command: '${_map(item)['command'] ?? ''}',
              ),
          ],
          faqs: <CommandFaq>[
            for (final item in _list(sheetMap['faqs']))
              CommandFaq(
                question: '${_map(item)['question'] ?? ''}',
                answer: '${_map(item)['answer'] ?? ''}',
              ),
          ],
        ),
      );
    }
    return records;
  }
}

Map<String, dynamic> _map(Object? value) =>
    value is Map<String, dynamic> ? value : const <String, dynamic>{};

List<dynamic> _list(Object? value) =>
    value is List<dynamic> ? value : const <dynamic>[];

int _int(Object? value) => value is int ? value : int.tryParse('$value') ?? 0;

class _SheetRecord {
  const _SheetRecord({
    required this.sheet,
    required this.position,
    required this.about,
    required this.updated,
    required this.highlights,
    required this.groups,
    required this.recipes,
    required this.faqs,
  });

  final CheatSheet sheet;
  final int position;
  final String about;
  final String updated;
  final List<String> highlights;
  final List<_GroupRecord> groups;
  final List<CommandRecipe> recipes;
  final List<CommandFaq> faqs;
}

class _GroupRecord {
  const _GroupRecord({
    required this.id,
    required this.name,
    required this.emoji,
    required this.commands,
  });

  final int id;
  final String name;
  final String emoji;
  final List<CommandEntry> commands;
}

class _CommandRecord {
  const _CommandRecord({
    required this.entry,
    required this.sheetPosition,
    required this.commandPosition,
  });

  final CommandEntry entry;
  final int sheetPosition;
  final int commandPosition;
}
