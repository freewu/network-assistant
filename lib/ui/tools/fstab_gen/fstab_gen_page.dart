import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_select.dart';
import 'fstab_gen.dart';
import 'fstab_gen_lang.dart';
import 'fstab_gen_strings.dart';

class _EntryRow {
  _EntryRow(this.entry)
    : spec = TextEditingController(text: entry.spec),
      mountPoint = TextEditingController(text: entry.mountPoint),
      options = TextEditingController(text: entry.options);

  FstabEntry entry;
  final TextEditingController spec;
  final TextEditingController mountPoint;
  final TextEditingController options;

  void dispose() {
    spec.dispose();
    mountPoint.dispose();
    options.dispose();
  }
}

/// 「Fstab 生成与校验」：编辑条目并实时校验。
class FstabGenPage extends StatefulWidget {
  const FstabGenPage({super.key});

  @override
  State<FstabGenPage> createState() => _FstabGenPageState();
}

class _FstabGenPageState extends State<FstabGenPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('fstab_gen');
  final List<_EntryRow> _rows = [];
  bool _loaded = false;

  String _t(String key) => toolStr(kFstabGenStrings, key);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final saved = _draft.text('entries');
    if (saved == null) {
      _setEntries(presetFstabEntries('system'));
    } else if (saved == '__empty__' || saved.isEmpty) {
      _setEntries(const []);
    } else {
      final parsed = <FstabEntry>[];
      for (final line in saved.split('\n')) {
        final parts = line.split('\t');
        if (parts.length < 6) continue;
        parsed.add(
          FstabEntry(
            spec: parts[0],
            mountPoint: parts[1],
            fsType: parts[2],
            options: parts[3],
            dump: int.tryParse(parts[4]) ?? 0,
            pass: int.tryParse(parts[5]) ?? 0,
          ),
        );
      }
      _setEntries(parsed);
    }
  }

  @override
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  void _setEntries(List<FstabEntry> entries) {
    for (final row in _rows) {
      row.dispose();
    }
    _rows
      ..clear()
      ..addAll(entries.map(_EntryRow.new));
    _persist();
  }

  void _persist() {
    final rows = _rows.map((row) => row.entry).toList();
    if (rows.isEmpty) {
      _draft.set('entries', '__empty__');
      return;
    }
    _draft.set(
      'entries',
      rows
          .map(
            (e) =>
                '${e.spec}\t${e.mountPoint}\t${e.fsType}\t${e.options}\t'
                '${e.dump}\t${e.pass}',
          )
          .join('\n'),
    );
  }

  void _update(int index, FstabEntry entry) {
    setState(() {
      _rows[index].entry = entry;
      _persist();
    });
  }

  @override
  Widget build(BuildContext context) {
    final entries = _rows.map((row) => row.entry).toList();
    final issues = validateFstab(entries);
    final errors = issues.where((issue) => issue.isError).toList();
    final warnings = issues.where((issue) => !issue.isError).toList();
    final fstabText = buildFstab(entries);
    final applyText = buildFstabApplyCommands(entries);
    return ToolPage(
      title: toolText(kFstabGenLang).name,
      icon: Icons.storage_rounded,
      children: [
        ToolSection(
          title: _t('templates'),
          icon: Icons.dashboard_customize_outlined,
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final preset in kFstabPresets)
                ActionChip(
                  label: Text(
                    _t(preset.labelKey),
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  onPressed: () => setState(
                    () => _setEntries(presetFstabEntries(preset.key)),
                  ),
                ),
              ActionChip(
                label: Text(
                  _t('clear'),
                  style: const TextStyle(fontSize: 11.5),
                ),
                onPressed: () => setState(() => _setEntries(const [])),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: toolStrF(kFstabGenStrings, 'entryCount', [entries.length]),
          icon: Icons.list_alt_rounded,
          trailing: TextButton.icon(
            onPressed: () => setState(() {
              _rows.add(_EntryRow(kDefaultFstabEntry));
              _persist();
            }),
            icon: const Icon(Icons.add_rounded, size: 16),
            label: Text(_t('addEntry')),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < _rows.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                _buildEntry(i),
              ],
            ],
          ),
        ),
        if (errors.isNotEmpty) ...[
          const SizedBox(height: 10),
          ToolHint(
            [
              toolStrF(kFstabGenStrings, 'errors', [errors.length]),
              ...errors.map(
                (issue) =>
                    '· '
                    '${toolStrF(kFstabGenStrings, issue.code, issue.args)}',
              ),
            ].join('\n'),
            tone: ToolHintTone.error,
          ),
        ],
        if (warnings.isNotEmpty) ...[
          const SizedBox(height: 10),
          ToolHint(
            [
              toolStrF(kFstabGenStrings, 'warnings', [warnings.length]),
              ...warnings.map(
                (issue) =>
                    '· '
                    '${toolStrF(kFstabGenStrings, issue.code, issue.args)}',
              ),
            ].join('\n'),
            tone: ToolHintTone.warning,
          ),
        ],
        const SizedBox(height: 10),
        ToolSection(
          title: '/etc/fstab',
          icon: Icons.description_outlined,
          trailing: TextButton.icon(
            onPressed: () => copyToolText(context, fstabText, _t('copied')),
            icon: const Icon(Icons.copy_rounded, size: 15),
            label: Text(_t('copy')),
          ),
          child: SelectableText(
            fstabText,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.5,
              color: AppColors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('applyTitle'),
          icon: Icons.terminal_rounded,
          trailing: TextButton.icon(
            onPressed: () => copyToolText(context, applyText, _t('copied')),
            icon: const Icon(Icons.copy_rounded, size: 15),
            label: Text(_t('copyCommands')),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SelectableText(
                applyText,
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.5,
                  color: AppColors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _t('applyHint'),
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
    );
  }

  Widget _buildEntry(int index) {
    final row = _rows[index];
    final entry = row.entry;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.textSecondary.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                '#${index + 1}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                tooltip: _t('delete'),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                onPressed: () => setState(() {
                  _rows.removeAt(index).dispose();
                  _persist();
                }),
              ),
            ],
          ),
          ToolTextField(
            label: _t('spec'),
            controller: row.spec,
            onChanged: (value) => _update(index, entry.copyWith(spec: value)),
          ),
          const SizedBox(height: 8),
          ToolTextField(
            label: _t('mountPoint'),
            controller: row.mountPoint,
            onChanged: (value) =>
                _update(index, entry.copyWith(mountPoint: value)),
          ),
          const SizedBox(height: 8),
          ToolSelect<String>(
            label: 'fs_type',
            value: kFstabFsTypes.contains(entry.fsType) ? entry.fsType : 'ext4',
            items: kFstabFsTypes,
            labelOf: (value) => value,
            onChanged: (value) => _update(index, entry.copyWith(fsType: value)),
          ),
          const SizedBox(height: 8),
          ToolTextField(
            label: _t('options'),
            controller: row.options,
            onChanged: (value) =>
                _update(index, entry.copyWith(options: value)),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ToolSelect<int>(
                  label: 'dump',
                  value: entry.dump,
                  items: const [0, 1, 2],
                  labelOf: (value) => '$value',
                  onChanged: (value) =>
                      _update(index, entry.copyWith(dump: value)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ToolSelect<int>(
                  label: 'pass',
                  value: entry.pass,
                  items: const [0, 1, 2],
                  labelOf: (value) => '$value',
                  onChanged: (value) =>
                      _update(index, entry.copyWith(pass: value)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
