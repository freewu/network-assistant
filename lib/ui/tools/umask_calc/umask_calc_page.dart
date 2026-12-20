import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import '../widgets/tool_table.dart';
import 'umask_calc.dart';
import 'umask_calc_lang.dart';
import 'umask_calc_strings.dart';

/// 「Umask 与文件权限计算器」。
class UmaskCalcPage extends StatefulWidget {
  const UmaskCalcPage({super.key});

  @override
  State<UmaskCalcPage> createState() => _UmaskCalcPageState();
}

class _UmaskCalcPageState extends State<UmaskCalcPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('umask_calc');
  late final TextEditingController _umask = _draft.controller('umask', '022');
  late int _special = int.tryParse(_draft.text('special') ?? '0') ?? 0;
  late int _user = int.tryParse(_draft.text('user') ?? '6') ?? 6;
  late int _group = int.tryParse(_draft.text('group') ?? '4') ?? 4;
  late int _other = int.tryParse(_draft.text('other') ?? '4') ?? 4;

  String _t(String key) => toolStr(kUmaskCalcStrings, key);

  @override
  void dispose() {
    _umask.dispose();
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

  @override
  Widget build(BuildContext context) {
    final parsed = parseUmask(_umask.text);
    final perms = umaskPerms(parsed ?? 0x12);
    final mode = (_special << 9) | (_user << 6) | (_group << 3) | _other;
    final cmds = umaskChmodCommands(mode);
    return ToolPage(
      title: toolText(kUmaskCalcLang).name,
      icon: Icons.calculate_outlined,
      children: [
        ToolSection(
          title: _t('umaskSection'),
          icon: Icons.tune_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolTextField(
                label: _t('umaskLabel'),
                controller: _umask,
                hint: _t('umaskPlaceholder'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final preset in kUmaskPresets)
                    ActionChip(
                      label: Text(
                        _t(preset.labelKey),
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      onPressed: () {
                        _umask.text = preset.value;
                        setState(() {});
                      },
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (parsed == null)
                ToolHint(_t('errUmask'), tone: ToolHintTone.error)
              else ...[
                ToolResultList(
                  title: _t('umaskSection'),
                  values: [
                    ToolValue(
                      _t('fileDefault'),
                      '${umaskOctalOf(perms.fileMode)}  '
                      '${umaskSymbolicOf(perms.fileMode)}',
                    ),
                    ToolValue(
                      _t('dirDefault'),
                      '${umaskOctalOf(perms.dirMode)}  '
                      '${umaskSymbolicOf(perms.dirMode)}',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  toolStrF(kUmaskCalcStrings, 'summary', [
                    umaskOctalOf(perms.fileMode),
                    umaskSymbolicOf(perms.fileMode),
                    umaskOctalOf(perms.dirMode),
                    umaskSymbolicOf(perms.dirMode),
                  ]),
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('bitCalc'),
          icon: Icons.checklist_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _targetBox(_t('owner'), [
                _bit('user', _user, 4, '${_t('read')} r'),
                _bit('user', _user, 2, '${_t('write')} w'),
                _bit('user', _user, 1, '${_t('exec')} x'),
              ]),
              const SizedBox(height: 8),
              _targetBox(_t('group'), [
                _bit('group', _group, 4, '${_t('read')} r'),
                _bit('group', _group, 2, '${_t('write')} w'),
                _bit('group', _group, 1, '${_t('exec')} x'),
              ]),
              const SizedBox(height: 8),
              _targetBox(_t('other'), [
                _bit('other', _other, 4, '${_t('read')} r'),
                _bit('other', _other, 2, '${_t('write')} w'),
                _bit('other', _other, 1, '${_t('exec')} x'),
              ]),
              const SizedBox(height: 8),
              _targetBox(_t('specialBits'), [
                _specialTile(4, _t('setuid')),
                _specialTile(2, _t('setgid')),
                _specialTile(1, _t('sticky')),
              ]),
              const SizedBox(height: 10),
              ToolResultList(
                title: _t('bitCalc'),
                values: [
                  ToolValue(_t('octalMode'), umaskOctalOf(mode)),
                  ToolValue(_t('symbolicMode'), umaskSymbolicOf(mode)),
                  ToolValue(_t('file'), '- ${umaskSymbolicOf(mode)}'),
                  ToolValue(_t('dir'), 'd ${umaskSymbolicOf(mode)}'),
                  ToolValue(
                    _t('commonChmod'),
                    '${cmds.octal}\n${cmds.symbolic}',
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () =>
                      copyToolText(context, cmds.octal, _t('copied')),
                  icon: const Icon(Icons.copy_rounded, size: 15),
                  label: Text(_t('copyChmod')),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolTable(
          title: _t('permTable'),
          icon: Icons.table_rows_outlined,
          headers: [_t('mode'), _t('symbolic'), _t('usage'), _t('note')],
          flex: const [2, 4, 4, 6],
          rows: [
            for (final row in kUmaskPermTable)
              [
                ToolCell(row.octal, color: AppColors.primary, mono: true),
                ToolCell(row.symbolic, mono: true),
                ToolCell(_t(row.usageKey)),
                ToolCell(_t(row.noteKey), color: AppColors.textSecondary),
              ],
          ],
        ),
      ],
    );
  }

  Widget _bit(String target, int current, int bit, String label) => _CheckTile(
    label: label,
    value: current & bit != 0,
    onChanged: (checked) => _toggleBit(target, bit, checked),
  );

  Widget _specialTile(int bit, String label) => _CheckTile(
    label: label,
    value: _special & bit != 0,
    onChanged: (checked) => _toggleSpecial(bit, checked),
  );

  Widget _targetBox(String title, List<Widget> children) {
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
