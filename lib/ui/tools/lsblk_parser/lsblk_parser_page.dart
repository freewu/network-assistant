import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_table.dart';
import 'lsblk_parser.dart';
import 'lsblk_parser_lang.dart';
import 'lsblk_parser_strings.dart';

/// 「lsblk 解析器」：解析 lsblk 输出并生成处理命令。
class LsblkParserPage extends StatefulWidget {
  const LsblkParserPage({super.key});

  @override
  State<LsblkParserPage> createState() => _LsblkParserPageState();
}

class _LsblkParserPageState extends State<LsblkParserPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('lsblk_parser');
  late final TextEditingController _text = _draft.controller('text', '');
  String? _selectedName;

  String _t(String key) => toolStr(kLsblkParserStrings, key);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  String _issueLabel(String code) => switch (code) {
    'no-fs' => _t('noFs'),
    'unmounted' => _t('notMounted'),
    'empty-disk' => _t('emptyDisk'),
    'luks-closed' => _t('luksClosed'),
    'lvm-grow' => _t('lvmGrow'),
    _ => code,
  };

  String _issueMessage(LsblkNode node, LsblkIssue issue) {
    final device = issue.device;
    return switch (issue.code) {
      'empty-disk' => toolStrF(kLsblkParserStrings, 'msgEmptyDisk', [device]),
      'luks-closed' => toolStrF(kLsblkParserStrings, 'msgLuksClosed', [device]),
      'no-fs' => toolStrF(kLsblkParserStrings, 'msgNoFs', [device]),
      'unmounted' => toolStrF(kLsblkParserStrings, 'msgUnmounted', [
        device,
        node.fstype,
      ]),
      'lvm-grow' => toolStrF(kLsblkParserStrings, 'msgLvmGrow', [device]),
      _ => issue.code,
    };
  }

  @override
  Widget build(BuildContext context) {
    final result = parseLsblk(_text.text);
    final tableText = formatLsblkTable(result.nodes);
    LsblkNode? selected;
    for (final n in result.nodes) {
      if (n.name == _selectedName) {
        selected = n;
        break;
      }
    }
    final commands = selected == null ? '' : getLsblkDeviceCommands(selected);
    final issuesByDevice = <String, List<String>>{};
    for (final issue in result.issues) {
      issuesByDevice.putIfAbsent(issue.device, () => []).add(issue.code);
    }
    final nodeByName = <String, LsblkNode>{
      for (final n in result.nodes) n.name: n,
    };
    return ToolPage(
      title: toolText(kLsblkParserLang).name,
      icon: Icons.account_tree_outlined,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.content_paste_rounded,
          trailing: Wrap(
            spacing: 4,
            children: [
              TextButton(
                onPressed: () {
                  _text.text = kLsblkSample;
                  _draft.set('text', kLsblkSample);
                  setState(() => _selectedName = null);
                },
                child: Text(_t('loadSample')),
              ),
              TextButton(
                onPressed: () {
                  _text.clear();
                  _draft.set('text', '');
                  setState(() => _selectedName = null);
                },
                child: Text(_t('clear')),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolTextArea(
                label: '',
                controller: _text,
                hint: _t('hint'),
                minLines: 8,
                maxLines: 14,
                onChanged: (_) => setState(() => _selectedName = null),
              ),
              const SizedBox(height: 6),
              Text(
                _t('inputHint'),
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (result.errors.isNotEmpty && _text.text.trim().isNotEmpty) ...[
          const SizedBox(height: 10),
          ToolSection(
            title: _t('parseFailed'),
            icon: Icons.error_outline_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in result.errors)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: ToolHint('· ${_t(e)}', tone: ToolHintTone.error),
                  ),
              ],
            ),
          ),
        ],
        if (result.nodes.isNotEmpty) ...[
          const SizedBox(height: 10),
          ToolSection(
            title: _t('stats'),
            icon: Icons.insights_rounded,
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _tag('${_t('total')} ${result.stats.total}', AppColors.primary),
                _tag('${_t('disks')} ${result.stats.disks}', AppColors.primary),
                _tag(
                  '${_t('parts')} ${result.stats.parts}',
                  AppColors.secondary,
                ),
                _tag('${_t('lvms')} ${result.stats.lvms}', AppColors.violet),
                _tag(
                  '${_t('mounted')} ${result.stats.mounted}',
                  AppColors.tertiary,
                ),
                _tag(
                  '${_t('unmounted')} ${result.stats.unmounted}',
                  AppColors.orange,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ToolTable(
            title: _t('structure'),
            icon: Icons.storage_rounded,
            headers: [
              _t('deviceCol'),
              _t('sizeCol'),
              _t('typeCol'),
              _t('fstypeCol'),
              _t('mountCol'),
              _t('issueCol'),
            ],
            flex: const [3, 2, 2, 2, 3, 3],
            rows: [
              for (final n in result.nodes)
                [
                  ToolCell(
                    '${'  ' * n.depth}${n.depth > 0 ? '└─ ' : ''}${n.name}',
                    mono: true,
                    color: n.name == _selectedName ? AppColors.primary : null,
                  ),
                  ToolCell(n.size.isEmpty ? '-' : n.size, mono: true),
                  ToolCell(n.type.isEmpty ? '-' : n.type, mono: true),
                  ToolCell(n.fstype.isEmpty ? '-' : n.fstype, mono: true),
                  ToolCell(
                    n.mountpoints.isEmpty ? '-' : n.mountpoints.join(', '),
                    mono: true,
                  ),
                  ToolCell(
                    (issuesByDevice[n.name] ?? const <String>[])
                        .map(_issueLabel)
                        .join(', '),
                    color: (issuesByDevice[n.name] ?? const <String>[]).isEmpty
                        ? AppColors.textSecondary
                        : AppColors.orange,
                  ),
                ],
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final n in result.nodes)
                ChoiceChip(
                  label: Text(
                    n.name,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontFamily: 'monospace',
                    ),
                  ),
                  selected: n.name == _selectedName,
                  onSelected: (_) => setState(() => _selectedName = n.name),
                ),
            ],
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('issuesTitle'),
            icon: Icons.report_problem_outlined,
            trailing: TextButton(
              onPressed: result.issues.isEmpty
                  ? null
                  : () {
                      final list = <String>[];
                      for (final issue in result.issues) {
                        final node = nodeByName[issue.device];
                        if (node != null) {
                          list.add(
                            '${issue.device}: ${_issueMessage(node, issue)}',
                          );
                        }
                      }
                      copyToolText(context, list.join('\n'), _t('copied'));
                    },
              child: Text(_t('copyIssues')),
            ),
            child: result.issues.isEmpty
                ? Text(
                    _t('noIssues'),
                    style: TextStyle(fontSize: 12, color: AppColors.tertiary),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final issue in result.issues)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _tag(issue.device, AppColors.orange),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _issueMessage(
                                    nodeByName[issue.device]!,
                                    issue,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('tableTitle'),
            icon: Icons.table_chart_outlined,
            trailing: TextButton.icon(
              onPressed: () => copyToolText(context, tableText, _t('copied')),
              icon: const Icon(Icons.copy_rounded, size: 15),
              label: Text(_t('copyTable')),
            ),
            child: SelectableText(
              tableText,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.45,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: selected == null
                ? _t('deviceCommands')
                : '${_t('deviceCommands')} · ${selected.name}',
            icon: Icons.terminal_rounded,
            trailing: selected == null
                ? null
                : TextButton.icon(
                    onPressed: () =>
                        copyToolText(context, commands, _t('copied')),
                    icon: const Icon(Icons.copy_rounded, size: 15),
                    label: Text(_t('copyCommands')),
                  ),
            child: selected == null
                ? Text(
                    _t('selectDevice'),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SelectableText(
                        commands,
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.5,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _t('cmdHint'),
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
        const SizedBox(height: 10),
        ToolSection(
          title: _t('notes'),
          icon: Icons.info_outline_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 1; i <= 5; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text(
                    '· ${_t('note$i')}',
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

  Widget _tag(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(6),
      color: color.withValues(alpha: 0.12),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
    ),
  );
}
