import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_select.dart';
import '../widgets/tool_table.dart';
import 'ss_netstat_parser.dart';
import 'ss_netstat_parser_lang.dart';
import 'ss_netstat_parser_strings.dart';

const List<String> _stateFilters = [
  'ALL',
  'LISTEN',
  'ESTABLISHED',
  'TIME-WAIT',
  'CLOSE-WAIT',
  'UDP',
];

/// 「ss / netstat 输出解析」。
class SsNetstatParserPage extends StatefulWidget {
  const SsNetstatParserPage({super.key});

  @override
  State<SsNetstatParserPage> createState() => _SsNetstatParserPageState();
}

class _SsNetstatParserPageState extends State<SsNetstatParserPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('ss_netstat_parser');
  late final TextEditingController _input = _draft.controller(
    'input',
    kSsSample,
  );
  late final TextEditingController _query = _draft.controller('query', '');
  late String _stateFilter = _draft.text('stateFilter') ?? 'ALL';
  late int? _selectedLine = _draft.integer('selectedLine');

  String _t(String key) => toolStr(kSsNetstatParserStrings, key);
  String _tf(String key, List<Object?> args) =>
      toolStrF(kSsNetstatParserStrings, key, args);

  @override
  void dispose() {
    _input.dispose();
    _query.dispose();
    super.dispose();
  }

  Color _levelColor(SsRiskLevel l) => switch (l) {
    SsRiskLevel.high => AppColors.error,
    SsRiskLevel.medium => AppColors.warning,
    SsRiskLevel.low => AppColors.tertiary,
  };

  String _levelKey(SsRiskLevel l) => switch (l) {
    SsRiskLevel.high => 'riskHigh',
    SsRiskLevel.medium => 'riskMedium',
    SsRiskLevel.low => 'riskLow',
  };

  String _formatKey(SsOutputFormat f) => switch (f) {
    SsOutputFormat.empty => 'fmtEmpty',
    SsOutputFormat.ss => 'fmtSs',
    SsOutputFormat.netstat => 'fmtNetstat',
    SsOutputFormat.windows => 'fmtWindows',
    SsOutputFormat.unknown => 'fmtUnknown',
  };

  Color? _stateColor(String state) => switch (state) {
    'LISTEN' => AppColors.primary,
    'ESTABLISHED' => AppColors.tertiary,
    'TIME-WAIT' => AppColors.warning,
    'CLOSE-WAIT' => AppColors.error,
    'UNCONN' => AppColors.violet,
    _ => null,
  };

  Widget _badge(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    ),
  );

  Widget _codeBlock(String text) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.surfaceHigher.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.outline.withValues(alpha: 0.6)),
    ),
    child: SelectableText(
      text,
      style: const TextStyle(
        fontSize: 11.5,
        height: 1.5,
        fontFamily: 'monospace',
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final text = _input.text;
    final errors = validateSsInput(text);
    final parsed = parseSsOutput(text);
    final stats = computeSsStats(parsed.connections);
    final risks = analyzeSsRisks(parsed.connections, stats);
    final level = overallSsRisk(risks);
    final visible = filterSsConnections(
      parsed.connections,
      _stateFilter,
      _query.text,
    );
    SsConnection? current;
    if (parsed.connections.isNotEmpty) {
      current = parsed.connections.first;
      for (final c in parsed.connections) {
        if (c.line == _selectedLine) current = c;
      }
    }
    final commands = current == null
        ? ''
        : buildSsTroubleshootCommands(current);

    String connLabel(SsConnection c) =>
        '#${c.line} ${c.proto} ${c.state} ${c.localAddress}:${c.localPort ?? '*'}';

    return ToolPage(
      title: toolText(kSsNetstatParserLang).name,
      icon: Icons.terminal_rounded,
      children: [
        ToolHint(_t('desc')),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('pasteTitle'),
          icon: Icons.content_paste_rounded,
          trailing: Wrap(
            spacing: 6,
            children: [
              for (final p in kSsPresets)
                TextButton(
                  onPressed: () {
                    _input.text = p.input;
                    _draft.set('selectedLine', null);
                    setState(() => _selectedLine = null);
                  },
                  child: Text(_t(p.labelKey)),
                ),
              TextButton(
                onPressed: () {
                  _input.text = '';
                  _draft.set('selectedLine', null);
                  setState(() => _selectedLine = null);
                },
                child: Text(_t('clear')),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolTextArea(
                controller: _input,
                hint:
                    'Netid State Recv-Q Send-Q Local Address:Port Peer Address:Port Process',
                minLines: 8,
                maxLines: 14,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              ToolHint(_t('pasteHint')),
            ],
          ),
        ),
        if (errors.isNotEmpty) ...[
          const SizedBox(height: 10),
          ToolSection(
            title: _t('errorsTitle'),
            icon: Icons.error_outline_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in errors)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: ToolHint('· ${_t(e)}', tone: ToolHintTone.error),
                  ),
              ],
            ),
          ),
        ] else ...[
          const SizedBox(height: 10),
          ToolSection(
            title: _t('overviewTitle'),
            icon: Icons.analytics_outlined,
            trailing: _badge(_t(_formatKey(parsed.format)), AppColors.primary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _stat(_t('total'), '${stats.total}'),
                    _stat(_t('listenPorts'), '${stats.listenPorts}'),
                    _stat(_t('established'), '${stats.established}'),
                    _stat(_t('uniqueProcesses'), '${stats.uniqueProcesses}'),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${_t('riskLevel')}：',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        _badge(_t(_levelKey(level)), _levelColor(level)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_t('stateDistribution')}：',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: stats.stateCounts.isEmpty
                            ? [
                                Text(
                                  '-',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ]
                            : [
                                for (final e in stats.stateCounts.entries)
                                  _badge(
                                    '${e.key} ${e.value}',
                                    _stateColor(e.key) ??
                                        AppColors.textSecondary,
                                  ),
                              ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  _t('riskTitle'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                if (risks.isEmpty)
                  Text(
                    _t('noRisk'),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  )
                else
                  for (final r in risks)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _badge(_t(_levelKey(r.level)), _levelColor(r.level)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _tf(r.key, r.args),
                              style: const TextStyle(
                                fontSize: 11.5,
                                height: 1.55,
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
            title: _t('detailsTitle'),
            icon: Icons.list_alt_rounded,
            trailing: TextButton.icon(
              onPressed: () =>
                  copyToolText(context, buildSsTsv(visible), _t('copied')),
              icon: const Icon(Icons.copy_rounded, size: 15),
              label: Text(_t('copyTsv')),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 170,
                      child: ToolSelect<String>(
                        value: _stateFilter,
                        items: _stateFilters,
                        labelOf: (s) => s == 'ALL'
                            ? _t('filterAll')
                            : s == 'UDP'
                            ? _t('filterUdp')
                            : s,
                        onChanged: (v) {
                          _draft.set('stateFilter', v);
                          setState(() => _stateFilter = v);
                        },
                      ),
                    ),
                    SizedBox(
                      width: 260,
                      child: ToolTextField(
                        controller: _query,
                        hint: _t('searchHint'),
                        monospace: false,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    Text(
                      _tf('countFmt', [visible.length]),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (parsed.skippedLines > 0)
                      Text(
                        _tf('skippedFmt', [parsed.skippedLines]),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.warning,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                ToolTable(
                  title: _t('detailsTitle'),
                  headers: [
                    _t('colProto'),
                    _t('colState'),
                    _t('colLocal'),
                    _t('colRemote'),
                    'Recv-Q',
                    'Send-Q',
                    _t('colProcess'),
                    _t('colPid'),
                  ],
                  flex: const [1, 2, 3, 3, 1, 1, 2, 2],
                  rows: [
                    for (final c in visible)
                      [
                        ToolCell(c.proto, mono: true),
                        ToolCell(
                          c.state.isEmpty ? '-' : c.state,
                          color: _stateColor(c.state),
                          mono: true,
                        ),
                        ToolCell(
                          '${c.localAddress}:${c.localPort ?? '*'}',
                          mono: true,
                        ),
                        ToolCell(
                          '${c.remoteAddress}:${c.remotePort ?? '*'}',
                          mono: true,
                        ),
                        ToolCell('${c.recvQ}', mono: true),
                        ToolCell('${c.sendQ}', mono: true),
                        ToolCell(c.process.isEmpty ? '-' : c.process),
                        ToolCell(
                          c.pidList.isEmpty ? '-' : c.pidList.join(', '),
                          mono: true,
                        ),
                      ],
                  ],
                  emptyText: _t('noConn'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('cmdTitle'),
            icon: Icons.build_circle_outlined,
            trailing: TextButton.icon(
              onPressed: current == null
                  ? null
                  : () => copyToolText(context, commands, _t('copied')),
              icon: const Icon(Icons.copy_rounded, size: 15),
              label: Text(_t('copyCmds')),
            ),
            child: current == null
                ? Text(
                    _t('noConn'),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ToolSelect<SsConnection>(
                        label: _t('selectConn'),
                        value: current,
                        items: parsed.connections,
                        labelOf: connLabel,
                        onChanged: (c) {
                          _draft.set('selectedLine', c.line);
                          setState(() => _selectedLine = c.line);
                        },
                      ),
                      const SizedBox(height: 8),
                      _codeBlock(commands),
                      const SizedBox(height: 6),
                      ToolHint(_t('cmdHint')),
                    ],
                  ),
          ),
        ],
        const SizedBox(height: 10),
        ToolSection(
          title: _t('notesTitle'),
          icon: Icons.notes_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 1; i <= 6; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: ToolHint('$i. ${_t('note$i')}'),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _stat(String label, String value) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        '$label：',
        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
      ),
      Text(
        value,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
    ],
  );
}
