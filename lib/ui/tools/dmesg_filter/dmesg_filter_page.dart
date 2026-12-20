import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import 'dmesg_filter.dart';
import 'dmesg_filter_lang.dart';
import 'dmesg_filter_strings.dart';

/// 「dmesg 关键字过滤」：按关键字筛选内核日志并生成过滤命令。
class DmesgFilterPage extends StatefulWidget {
  const DmesgFilterPage({super.key});

  @override
  State<DmesgFilterPage> createState() => _DmesgFilterPageState();
}

class _DmesgFilterPageState extends State<DmesgFilterPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('dmesg_filter');
  late final TextEditingController _log = _draft.controller('log', '');
  late final TextEditingController _custom = _draft.controller('custom', '');
  late final Set<String> _groups;
  late bool _regexMode = _draft.flag('regexMode');
  late bool _dedup = _draft.flag('dedup');
  late String _minLevel = _draft.text('minLevel') ?? 'all';

  String _t(String key) => toolStr(kDmesgFilterStrings, key);

  @override
  void initState() {
    super.initState();
    final saved = _draft.text('groups');
    _groups = saved == null
        ? kDmesgAllGroupKeys.toSet()
        : saved.split(',').where((s) => s.isNotEmpty).toSet();
  }

  @override
  void dispose() {
    _log.dispose();
    _custom.dispose();
    super.dispose();
  }

  void _persistGroups() => _draft.set('groups', _groups.join(','));

  DmesgFilterOptions get _opts => DmesgFilterOptions(
    enabledGroups: _groups.toList(),
    customKeywords: _custom.text,
    regexMode: _regexMode,
    dedup: _dedup,
    minLevel: _minLevel,
  );

  @override
  Widget build(BuildContext context) {
    final opts = _opts;
    final result = filterDmesg(_log.text, opts);
    final highlight = buildDmesgHighlight(opts);
    final commands = buildDmesgCommand(opts);
    final keywordCount = countDmesgKeywords(
      opts.enabledGroups,
      opts.customKeywords,
    );
    return ToolPage(
      title: toolText(kDmesgFilterLang).name,
      icon: Icons.filter_alt_outlined,
      children: [
        ToolSection(
          title:
              '${_t('groups')} · '
              '${toolStrF(kDmesgFilterStrings, 'keywordCount', [keywordCount])}',
          icon: Icons.sell_outlined,
          trailing: Wrap(
            spacing: 4,
            children: [
              TextButton(
                onPressed: () => setState(() {
                  _groups
                    ..clear()
                    ..addAll(kDmesgAllGroupKeys);
                  _persistGroups();
                }),
                child: Text(_t('selectAll')),
              ),
              TextButton(
                onPressed: () => setState(() {
                  _groups.clear();
                  _persistGroups();
                }),
                child: Text(_t('selectNone')),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final group in kDmesgGroups) ...[
                CheckboxListTile(
                  value: _groups.contains(group.key),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    '${_t(group.labelKey)} (${group.keywords.length})',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    _t(group.descKey),
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      if (value ?? false) {
                        _groups.add(group.key);
                      } else {
                        _groups.remove(group.key);
                      }
                      _persistGroups();
                    });
                  },
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 4),
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      for (final kw in group.keywords)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color:
                                (_groups.contains(group.key)
                                        ? AppColors.primary
                                        : AppColors.textSecondary)
                                    .withValues(alpha: 0.12),
                          ),
                          child: Text(
                            kw,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontFamily: 'monospace',
                              color: _groups.contains(group.key)
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 6),
              ToolTextArea(
                label: _t('custom'),
                controller: _custom,
                hint: _t('customHint'),
                minLines: 2,
                maxLines: 4,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilterChip(
                    label: Text(
                      _t('regexMode'),
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    selected: _regexMode,
                    onSelected: (value) {
                      _draft.setFlag('regexMode', value);
                      setState(() => _regexMode = value);
                    },
                  ),
                  FilterChip(
                    label: Text(
                      _t('dedup'),
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    selected: _dedup,
                    onSelected: (value) {
                      _draft.setFlag('dedup', value);
                      setState(() => _dedup = value);
                    },
                  ),
                  ChoiceChip(
                    label: Text(
                      _t('allLevels'),
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    selected: _minLevel == 'all',
                    onSelected: (_) {
                      _draft.set('minLevel', 'all');
                      setState(() => _minLevel = 'all');
                    },
                  ),
                  ChoiceChip(
                    label: Text(
                      _t('warnUp'),
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    selected: _minLevel == 'warn',
                    onSelected: (_) {
                      _draft.set('minLevel', 'warn');
                      setState(() => _minLevel = 'warn');
                    },
                  ),
                  ChoiceChip(
                    label: Text(
                      _t('errUp'),
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    selected: _minLevel == 'err',
                    onSelected: (_) {
                      _draft.set('minLevel', 'err');
                      setState(() => _minLevel = 'err');
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('logContent'),
          icon: Icons.article_outlined,
          trailing: Wrap(
            spacing: 4,
            children: [
              TextButton(
                onPressed: () {
                  _log.text = kDmesgSample;
                  _draft.set('log', kDmesgSample);
                  setState(() {});
                },
                child: Text(_t('loadSample')),
              ),
              TextButton(
                onPressed: () {
                  _log.clear();
                  _draft.set('log', '');
                  setState(() {});
                },
                child: Text(_t('clearLog')),
              ),
            ],
          ),
          child: ToolTextArea(
            controller: _log,
            hint: _t('logHint'),
            minLines: 8,
            maxLines: 14,
            onChanged: (_) => setState(() {}),
          ),
        ),
        if (_log.text.trim().isNotEmpty || result.matchedLines > 0) ...[
          const SizedBox(height: 10),
          ToolSection(
            title: _t('results'),
            icon: Icons.list_alt_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _stat('${_t('totalLines')} ${result.totalLines}'),
                    _stat(
                      '${_t('matched')} ${result.matchedLines}',
                      color: AppColors.primary,
                    ),
                    _stat(
                      '${_t('unique')} ${result.uniqueLines}',
                      color: AppColors.tertiary,
                    ),
                    _stat(
                      '${_t('removed')} ${result.duplicateRemoved}',
                      color: AppColors.orange,
                    ),
                    _stat('$kDmesgTotalKeywords ${_t('builtin')}'),
                  ],
                ),
                const SizedBox(height: 8),
                if (result.entries.isEmpty)
                  Text(
                    _log.text.trim().isEmpty ? _t('pasteLog') : _t('noMatch'),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  )
                else
                  for (final entry in result.entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Wrap(
                        spacing: 4,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (entry.level != null)
                            _tag(entry.level!, AppColors.error),
                          if (entry.count > 1)
                            _tag('×${entry.count}', AppColors.primary),
                          for (final g in entry.groups)
                            if (kDmesgGroups.any((x) => x.key == g))
                              _tag(
                                _t(
                                  kDmesgGroups
                                      .firstWhere((x) => x.key == g)
                                      .labelKey,
                                ),
                                AppColors.secondary,
                              ),
                          SelectableText.rich(
                            TextSpan(
                              style: TextStyle(
                                fontSize: 11.5,
                                height: 1.45,
                                color: AppColors.textPrimary,
                                fontFamily: 'monospace',
                              ),
                              children: _highlighted(entry.raw, highlight),
                            ),
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        ToolSection(
          title: _t('serverFilter'),
          icon: Icons.terminal_rounded,
          trailing: TextButton.icon(
            onPressed: () => copyToolText(context, commands, _t('copied')),
            icon: const Icon(Icons.copy_rounded, size: 15),
            label: Text(_t('copyCommands')),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SelectableText(
                commands,
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.5,
                  color: AppColors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _t('bufferHint'),
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('usage'),
          icon: Icons.info_outline_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 1; i <= 6; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text(
                    '· ${_t('tip$i')}',
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _stat(String text, {Color? color}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(6),
      color: (color ?? AppColors.textSecondary).withValues(alpha: 0.12),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.textSecondary,
      ),
    ),
  );

  Widget _tag(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(4),
      color: color.withValues(alpha: 0.15),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
    ),
  );

  List<InlineSpan> _highlighted(String line, RegExp? pattern) {
    if (pattern == null) return [TextSpan(text: line)];
    final spans = <InlineSpan>[];
    var last = 0;
    for (final match in pattern.allMatches(line)) {
      if (match.start > last) {
        spans.add(TextSpan(text: line.substring(last, match.start)));
      }
      spans.add(
        TextSpan(
          text: match[0],
          style: TextStyle(
            color: AppColors.error,
            fontWeight: FontWeight.w700,
            backgroundColor: AppColors.error.withValues(alpha: 0.12),
          ),
        ),
      );
      last = match.end;
    }
    if (last < line.length) spans.add(TextSpan(text: line.substring(last)));
    return spans;
  }
}
