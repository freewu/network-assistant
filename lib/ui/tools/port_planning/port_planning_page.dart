import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_select.dart';
import 'port_planning.dart';
import 'port_planning_lang.dart';
import 'port_planning_strings.dart';

/// 「端口规划表生成」。
class PortPlanningPage extends StatefulWidget {
  const PortPlanningPage({super.key});

  @override
  State<PortPlanningPage> createState() => _PortPlanningPageState();
}

class _PortPlanningPageState extends State<PortPlanningPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('port_planning');
  late List<PortRow> _rows = _loadRows();
  final Map<String, Map<String, TextEditingController>> _ctrls = {};
  late String _tab = _draft.text('tab') ?? 'markdown';
  late final TextEditingController _preview = _draft.controller('preview', '');

  String _t(String key) => toolStr(kPortPlanningStrings, key);
  String _tf(String key, List<Object?> args) =>
      toolStrF(kPortPlanningStrings, key, args);

  List<PortRow> _loadRows() {
    final raw = _draft.text('rows');
    if (raw != null && raw.isNotEmpty) {
      try {
        final data = jsonDecode(raw);
        if (data is List) {
          final rows = data
              .whereType<Map>()
              .map((m) => PortRow.fromJson(m.cast<String, Object?>()))
              .toList();
          if (rows.isNotEmpty) return rows;
        }
      } catch (_) {
        // 损坏的草稿回落到默认预设
      }
    }
    return kDefaultPortRows;
  }

  void _saveRows() {
    _draft.set('rows', jsonEncode([for (final r in _rows) r.toJson()]));
  }

  void _dropControllers(Iterable<String> ids) {
    for (final id in ids) {
      final m = _ctrls.remove(id);
      if (m != null) {
        for (final c in m.values) {
          c.dispose();
        }
      }
    }
  }

  TextEditingController _ctrl(PortRow row, String field, String initial) {
    final rowMap = _ctrls.putIfAbsent(row.id, () => {});
    return rowMap.putIfAbsent(
      field,
      () => TextEditingController(text: initial),
    );
  }

  @override
  void dispose() {
    _dropControllers(_ctrls.keys.toList());
    _preview.dispose();
    super.dispose();
  }

  void _applyPreset(String key) {
    final oldIds = _rows.map((r) => r.id).toList();
    final next = rowsFromPreset(key);
    setState(() {
      _rows = next;
      _dropControllers(oldIds);
      _saveRows();
    });
  }

  void _addRow() {
    setState(() {
      _rows = [..._rows, createEmptyPortRow()];
      _saveRows();
    });
  }

  void _removeRow(String id) {
    setState(() {
      _rows = _rows.where((r) => r.id != id).toList();
      _dropControllers([id]);
      _saveRows();
    });
  }

  void _patch(int index, PortRow next) {
    setState(() {
      final copy = [..._rows];
      copy[index] = next;
      _rows = copy;
      _saveRows();
    });
  }

  @override
  Widget build(BuildContext context) {
    final errors = validatePortPlan(_rows);
    final warnings = checkPortWarnings(_rows);
    final summary = summarizePortPlan(_rows);
    final markdown = buildPortMarkdown(_rows, _t);
    final csv = buildPortCsv(_rows, _t);
    final commands = buildPortCheckCommands(_rows);
    final activeContent = switch (_tab) {
      'csv' => csv,
      'commands' => commands,
      _ => markdown,
    };
    if (_preview.text != activeContent) {
      _preview.text = activeContent;
    }
    final valid = errors.isEmpty;
    return ToolPage(
      title: toolText(kPortPlanningLang).name,
      icon: Icons.grid_on_rounded,
      children: [
        ToolHint(_t('desc')),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('presetTitle'),
          icon: Icons.auto_awesome_outlined,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in kPortPresets)
                Tooltip(
                  message: _t(p.descKey),
                  child: OutlinedButton(
                    onPressed: () => _applyPreset(p.key),
                    child: Text(_t(p.labelKey)),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('rowsTitle'),
          icon: Icons.edit_note_rounded,
          trailing: Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _tf('rowCount', [_rows.length]),
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              FilledButton.icon(
                onPressed: _addRow,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: Text(_t('addRow')),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < _rows.length; i++) _rowEditor(i, _rows[i]),
              if (_rows.isNotEmpty) const SizedBox(height: 4),
              ToolHint(_t('rowsHint')),
            ],
          ),
        ),
        if (!valid) ...[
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
                    child: ToolHint(
                      '· ${_tf(e.key, e.args)}',
                      tone: ToolHintTone.error,
                    ),
                  ),
              ],
            ),
          ),
        ] else ...[
          const SizedBox(height: 10),
          ToolSection(
            title: _t('overviewTitle'),
            icon: Icons.fact_check_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _stat(_t('sumEntries'), _tf('entriesN', [summary.entries])),
                    _stat(_t('sumTotal'), _tf('portsN', [summary.totalPorts])),
                    _stat(
                      _t('sumPublic'),
                      _tf('entriesN', [summary.publicEntries]),
                    ),
                    _stat(
                      _t('sumIssues'),
                      '${summary.errorCount} / ${summary.warningCount}',
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (warnings.isEmpty)
                  ToolHint(_t('noWarning'))
                else ...[
                  Text(
                    _tf('warnTitle', [warnings.length]),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warning,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final w in warnings)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: ToolHint('· ${_tf(w.key, w.args)}'),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('exportTitle'),
            icon: Icons.file_download_outlined,
            trailing: TextButton.icon(
              onPressed: () =>
                  copyToolText(context, activeContent, _t('copied')),
              icon: const Icon(Icons.copy_rounded, size: 15),
              label: Text(_t('copy')),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(
                      value: 'markdown',
                      label: Text(_t('tabMarkdown')),
                    ),
                    ButtonSegment(value: 'csv', label: Text(_t('tabCsv'))),
                    ButtonSegment(
                      value: 'commands',
                      label: Text(_t('tabCommands')),
                    ),
                  ],
                  selected: {_tab},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) {
                    _draft.set('tab', s.first);
                    setState(() => _tab = s.first);
                  },
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigher.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.outline.withValues(alpha: 0.6),
                    ),
                  ),
                  child: SelectableText(
                    activeContent,
                    style: const TextStyle(
                      fontSize: 11.5,
                      height: 1.5,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                ToolHint(_t('exportHint')),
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

  Widget _rowEditor(int index, PortRow row) {
    final service = _ctrl(row, 'service', row.service);
    final port = _ctrl(row, 'port', row.port);
    final node = _ctrl(row, 'node', row.node);
    final note = _ctrl(row, 'note', row.note);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(10, 8, 6, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                '#${index + 1}',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _removeRow(row.id),
                icon: const Icon(Icons.delete_outline_rounded, size: 16),
                label: Text(_t('delete')),
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SizedBox(
                width: 180,
                child: ToolTextField(
                  label: _t('colService'),
                  controller: service,
                  hint: _t('svcHint'),
                  monospace: false,
                  onChanged: (v) => _patch(index, row.copyWith(service: v)),
                ),
              ),
              SizedBox(
                width: 120,
                child: ToolSelect<PortProtocol>(
                  label: _t('colProtocol'),
                  value: row.protocol,
                  items: PortProtocol.values,
                  labelOf: (p) => switch (p) {
                    PortProtocol.tcp => _t('protocolTcp'),
                    PortProtocol.udp => _t('protocolUdp'),
                    PortProtocol.both => _t('protocolBoth'),
                  },
                  onChanged: (p) => _patch(index, row.copyWith(protocol: p)),
                ),
              ),
              SizedBox(
                width: 150,
                child: ToolTextField(
                  label: _t('colPort'),
                  controller: port,
                  hint: _t('portHint'),
                  onChanged: (v) => _patch(index, row.copyWith(port: v)),
                ),
              ),
              SizedBox(
                width: 140,
                child: ToolTextField(
                  label: _t('colNode'),
                  controller: node,
                  hint: _t('nodeHint'),
                  onChanged: (v) => _patch(index, row.copyWith(node: v)),
                ),
              ),
              SizedBox(
                width: 120,
                child: ToolSelect<PortExpose>(
                  label: _t('colExpose'),
                  value: row.expose,
                  items: PortExpose.values,
                  labelOf: (e) => switch (e) {
                    PortExpose.localhost => _t('exposeLocal'),
                    PortExpose.internal => _t('exposeInternal'),
                    PortExpose.public => _t('exposePublic'),
                  },
                  onChanged: (e) => _patch(index, row.copyWith(expose: e)),
                ),
              ),
              SizedBox(
                width: 220,
                child: ToolTextField(
                  label: _t('colNote'),
                  controller: note,
                  hint: _t('noteHint'),
                  monospace: false,
                  onChanged: (v) => _patch(index, row.copyWith(note: v)),
                ),
              ),
            ],
          ),
        ],
      ),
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
