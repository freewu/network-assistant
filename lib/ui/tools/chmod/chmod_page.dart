import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_table.dart';
import 'chmod.dart';
import 'chmod_lang.dart';
import 'chmod_strings.dart';

/// 「Chmod 权限」：勾选权限位实时生成 chmod 命令，支持数字与符号写法互转。
class ChmodPage extends StatefulWidget {
  const ChmodPage({super.key});

  @override
  State<ChmodPage> createState() => _ChmodPageState();
}

class _ChmodPageState extends State<ChmodPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('chmod');
  late final TextEditingController _parse = _draft.controller('parse', '755');
  late final TextEditingController _fileName = _draft.controller(
    'filename',
    'file',
  );
  late int _special = int.tryParse(_draft.text('special') ?? '0') ?? 0;
  late int _user = int.tryParse(_draft.text('user') ?? '7') ?? 7;
  late int _group = int.tryParse(_draft.text('group') ?? '5') ?? 5;
  late int _other = int.tryParse(_draft.text('other') ?? '5') ?? 5;
  String? _notice;
  bool _noticeOk = true;

  String _t(String key) => toolStr(kChmodStrings, key);

  ChmodPerm get _perm =>
      ChmodPerm(special: _special, user: _user, group: _group, other: _other);

  @override
  void dispose() {
    _parse.dispose();
    _fileName.dispose();
    super.dispose();
  }

  void _save() {
    _draft.set('special', '$_special');
    _draft.set('user', '$_user');
    _draft.set('group', '$_group');
    _draft.set('other', '$_other');
  }

  void _toggleBit(String target, int bit, bool checked) {
    int apply(int value) => checked ? value | bit : value & ~bit;
    setState(() {
      if (target == 'user') _user = apply(_user);
      if (target == 'group') _group = apply(_group);
      if (target == 'other') _other = apply(_other);
      _save();
    });
  }

  void _toggleSpecial(int bit, bool checked) {
    setState(() {
      _special = checked ? _special | bit : _special & ~bit;
      _save();
    });
  }

  void _doParse() {
    final result = parseChmod(_parse.text);
    setState(() {
      if (result.perm != null) {
        _special = result.perm!.special;
        _user = result.perm!.user;
        _group = result.perm!.group;
        _other = result.perm!.other;
        _save();
        _noticeOk = true;
        _notice = toolStrF(kChmodStrings, 'parsedOk', [
          modeDigits(_perm),
          lsSymbol(_perm),
        ]);
      } else {
        _noticeOk = false;
        _notice = toolStrF(kChmodStrings, 'parseFailed', [
          result.errorArg == null
              ? _t(result.errorKey!)
              : toolStrF(kChmodStrings, result.errorKey!, [result.errorArg!]),
        ]);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final perm = _perm;
    final meanings = describeChmod(perm);
    final filename = _fileName.text;
    return ToolPage(
      title: toolText(kChmodLang).name,
      icon: Icons.lock_outline_rounded,
      children: [
        ToolSection(
          icon: Icons.search_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: ToolTextField(
                      label: _t('parse'),
                      controller: _parse,
                      hint: _t('parsePlaceholder'),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 18),
                    child: FilledButton(
                      onPressed: _doParse,
                      child: Text(_t('parse')),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                _t('parseHint'),
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
              ),
              if (_notice != null) ...[
                const SizedBox(height: 6),
                ToolHint(
                  _notice!,
                  tone: _noticeOk ? ToolHintTone.info : ToolHintTone.error,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('configTitle'),
          icon: Icons.checklist_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PermBox(
                title: _t('targetUser'),
                children: [
                  _bit('user', _user, 4, '${_t('read')} r'),
                  _bit('user', _user, 2, '${_t('write')} w'),
                  _bit('user', _user, 1, '${_t('exec')} x'),
                ],
              ),
              const SizedBox(height: 8),
              _PermBox(
                title: _t('targetGroup'),
                children: [
                  _bit('group', _group, 4, '${_t('read')} r'),
                  _bit('group', _group, 2, '${_t('write')} w'),
                  _bit('group', _group, 1, '${_t('exec')} x'),
                ],
              ),
              const SizedBox(height: 8),
              _PermBox(
                title: _t('targetOther'),
                children: [
                  _bit('other', _other, 4, '${_t('read')} r'),
                  _bit('other', _other, 2, '${_t('write')} w'),
                  _bit('other', _other, 1, '${_t('exec')} x'),
                ],
              ),
              const SizedBox(height: 8),
              _PermBox(
                title: _t('specialBits'),
                children: [
                  _specialBox(4, 'setuid (4)'),
                  _specialBox(2, 'setgid (2)'),
                  _specialBox(1, 'sticky (1)'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolTable(
          title: _t('meaning'),
          icon: Icons.table_rows_outlined,
          headers: [
            _t('object'),
            _t('numeric'),
            _t('symbols'),
            _t('meaning'),
            _t('special'),
          ],
          flex: const [4, 2, 2, 4, 4],
          rows: [
            for (final row in meanings)
              [
                ToolCell(_t(row.targetKey)),
                ToolCell('${row.bits}', mono: true),
                ToolCell(row.chars, mono: true),
                ToolCell(
                  [
                        if (row.read) _t('read'),
                        if (row.write) _t('write'),
                        if (row.exec) _t('exec'),
                      ].join(' / ').isEmpty
                      ? _t('noPerm')
                      : [
                          if (row.read) _t('read'),
                          if (row.write) _t('write'),
                          if (row.exec) _t('exec'),
                        ].join(' / '),
                ),
                ToolCell(
                  row.specialKey == null ? '—' : _t(row.specialKey!),
                  color: row.specialKey == null ? null : AppColors.orange,
                ),
              ],
          ],
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('notesTitle'),
          icon: Icons.info_outline_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolTextField(
                label: _t('fileName'),
                controller: _fileName,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              _CommandBlock(label: _t('numericLabel'), value: modeDigits(perm)),
              const SizedBox(height: 6),
              _CommandBlock(label: _t('lsDisplay'), value: lsSymbol(perm)),
              const SizedBox(height: 6),
              _CommandBlock(
                label: _t('symbolicMode'),
                value:
                    'chmod ${symbolicMode(perm)} '
                    '${filename.isEmpty ? 'file' : filename}',
              ),
              const SizedBox(height: 6),
              _CommandBlock(
                label: _t('copyCommand'),
                value: chmodCommand(perm, filename),
                copyable: true,
              ),
              const SizedBox(height: 10),
              Text(
                _t('note1'),
                style: TextStyle(
                  fontSize: 12,
                  height: 1.6,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _t('note2'),
                style: TextStyle(
                  fontSize: 12,
                  height: 1.6,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolTable(
          title: _t('notesTitle'),
          icon: Icons.grid_on_rounded,
          headers: [_t('digit'), _t('symbols'), _t('meaning')],
          flex: const [2, 3, 5],
          rows: [
            for (var value = 0; value <= 7; value++)
              [
                ToolCell('$value', color: AppColors.primary, mono: true),
                ToolCell(chmodBitsToChars(value), mono: true),
                ToolCell(
                  [
                        if (value & 4 != 0) _t('read'),
                        if (value & 2 != 0) _t('write'),
                        if (value & 1 != 0) _t('exec'),
                      ].join('+').isEmpty
                      ? _t('noPerm')
                      : [
                          if (value & 4 != 0) _t('read'),
                          if (value & 2 != 0) _t('write'),
                          if (value & 1 != 0) _t('exec'),
                        ].join('+'),
                ),
              ],
          ],
        ),
      ],
    );
  }

  Widget _bit(String target, int current, int bit, String label) {
    return _CheckTile(
      label: label,
      value: current & bit != 0,
      onChanged: (checked) => _toggleBit(target, bit, checked),
    );
  }

  Widget _specialBox(int bit, String label) {
    return _CheckTile(
      label: label,
      value: _special & bit != 0,
      onChanged: (checked) => _toggleSpecial(bit, checked),
    );
  }
}

class _PermBox extends StatelessWidget {
  const _PermBox({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.textSecondary.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
          Wrap(spacing: 4, runSpacing: 0, children: children),
        ],
      ),
    );
  }
}

class _CheckTile extends StatelessWidget {
  const _CheckTile({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              value
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              size: 18,
              color: value ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _CommandBlock extends StatelessWidget {
  const _CommandBlock({
    required this.label,
    required this.value,
    this.copyable = false,
  });

  final String label;
  final String value;
  final bool copyable;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 88,
          child: Text(
            label,
            style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
          ),
        ),
        Expanded(
          child: SelectableText(
            value,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        if (copyable)
          IconButton(
            icon: const Icon(Icons.copy_rounded, size: 16),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            onPressed: () =>
                copyToolText(context, value, toolText(kChmodLang).name),
          ),
      ],
    );
  }
}
