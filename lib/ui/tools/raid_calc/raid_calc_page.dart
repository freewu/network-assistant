import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import '../widgets/tool_select.dart';
import '../widgets/tool_table.dart';
import 'raid_calc.dart';
import 'raid_calc_lang.dart';
import 'raid_calc_strings.dart';

/// 「RAID 容量计算器」：按磁盘数量与容量计算 RAID 可用容量与容错。
class RaidCalcPage extends StatefulWidget {
  const RaidCalcPage({super.key});

  @override
  State<RaidCalcPage> createState() => _RaidCalcPageState();
}

class _RaidCalcPageState extends State<RaidCalcPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('raid_calc');
  late final TextEditingController _disks = _draft.controller('disks', '4');
  late final TextEditingController _cap = _draft.controller('cap', '4');
  late final TextEditingController _spare = _draft.controller('spare', '0');
  late final TextEditingController _groupSize = _draft.controller(
    'groupSize',
    '4',
  );
  late RaidLevel _level = _levelFromName(_draft.text('level'));
  late RaidCapUnit _unit = _draft.text('unit') == 'gb'
      ? RaidCapUnit.gb
      : RaidCapUnit.tb;

  static RaidLevel _levelFromName(String? name) {
    for (final lv in RaidLevel.values) {
      if (lv.name == name) return lv;
    }
    return RaidLevel.raid5;
  }

  String _t(String key) => toolStr(kRaidCalcStrings, key);

  @override
  void dispose() {
    _disks.dispose();
    _cap.dispose();
    _spare.dispose();
    _groupSize.dispose();
    super.dispose();
  }

  double get _capValue => double.tryParse(_cap.text.trim()) ?? 0;
  double get _capGb =>
      _unit == RaidCapUnit.tb ? _capValue * kRaidGbPerTb : _capValue;

  RaidInput get _input => RaidInput(
    level: _level,
    disks: int.tryParse(_disks.text.trim()) ?? 0,
    capGb: _capGb,
    spare: int.tryParse(_spare.text.trim()) ?? 0,
    groupSize: int.tryParse(_groupSize.text.trim()) ?? 0,
  );

  void _applyPreset(RaidPreset preset) {
    final tb = preset.capGb >= 1000;
    _draft.set('level', preset.level.name);
    _draft.set('disks', '${preset.disks}');
    _draft.set('cap', '${tb ? preset.capGb / 1000 : preset.capGb}');
    _draft.set('unit', tb ? 'tb' : 'gb');
    _draft.set('spare', '${preset.spare}');
    _draft.set('groupSize', '${preset.groupSize}');
    setState(() {
      _level = preset.level;
      _unit = tb ? RaidCapUnit.tb : RaidCapUnit.gb;
      _disks.text = '${preset.disks}';
      _cap.text = '${tb ? preset.capGb / 1000 : preset.capGb}';
      _spare.text = '${preset.spare}';
      _groupSize.text = '${preset.groupSize}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final input = _input;
    final outcome = calcRaid(input);
    final result = outcome.result;
    final disksValue = input.disks;
    final spareValue = input.spare;
    final compareRows = <List<ToolCell>>[];
    for (final lv in RaidLevel.values) {
      final info = kRaidLevelInfo[lv]!;
      final gs = info.groupMin != null
          ? autoRaidGroupSize(
              lv,
              disksValue - spareValue < 0 ? 0 : disksValue - spareValue,
            )
          : input.groupSize;
      final out = calcRaid(
        RaidInput(
          level: lv,
          disks: disksValue,
          capGb: _capGb,
          spare: spareValue,
          groupSize: gs,
        ),
      );
      final r = out.result;
      compareRows.add([
        ToolCell(lv.name.toUpperCase(), mono: true, color: AppColors.primary),
        ToolCell(r == null ? '—' : formatRaidCapacity(r.usableGb), mono: true),
        ToolCell(r == null ? '—' : formatRaidPercent(r.utilizationPct)),
        ToolCell(
          r == null
              ? '—'
              : toolStrF(kRaidCalcStrings, 'toleranceValue', [r.tolerance]),
        ),
        ToolCell(
          r == null
              ? (out.error == null
                    ? ''
                    : toolStrF(kRaidCalcStrings, out.error!, out.args))
              : _t(lv == _level ? 'current' : 'available'),
          color: r == null
              ? AppColors.textSecondary
              : lv == _level
              ? AppColors.primary
              : AppColors.secondary,
        ),
      ]);
    }
    return ToolPage(
      title: toolText(kRaidCalcLang).name,
      icon: Icons.dns_outlined,
      children: [
        ToolSection(
          title: _t('params'),
          icon: Icons.tune_rounded,
          trailing: TextButton(
            onPressed: () {
              _draft.set('disks', '0');
              _draft.set('cap', '0');
              _draft.set('spare', '0');
              setState(() {
                _disks.text = '0';
                _cap.text = '0';
                _spare.text = '0';
              });
            },
            child: Text(_t('clear')),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: ToolSelect<RaidLevel>(
                      label: _t('level'),
                      value: _level,
                      items: RaidLevel.values,
                      labelOf: (v) => v.name.toUpperCase(),
                      onChanged: (value) {
                        _draft.set('level', value.name);
                        setState(() => _level = value);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ToolNumberField(
                      label: _t('disks'),
                      controller: _disks,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ToolNumberField(
                      label: _t('cap'),
                      controller: _cap,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ToolSelect<RaidCapUnit>(
                      label: _t('cap'),
                      value: _unit,
                      items: RaidCapUnit.values,
                      labelOf: (v) => v.name.toUpperCase(),
                      onChanged: (value) {
                        _draft.set('unit', value.name);
                        setState(() => _unit = value);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ToolNumberField(
                      label: _t('spare'),
                      controller: _spare,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ToolNumberField(
                      label: _t('groupSize'),
                      controller: _groupSize,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    _t('presets'),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  for (final preset in kRaidPresets)
                    ActionChip(
                      label: Text(
                        _t(preset.labelKey),
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      onPressed: () => _applyPreset(preset),
                    ),
                ],
              ),
              if (outcome.error != null) ...[
                const SizedBox(height: 8),
                ToolHint(
                  toolStrF(kRaidCalcStrings, outcome.error!, outcome.args),
                  tone: ToolHintTone.error,
                ),
              ],
            ],
          ),
        ),
        if (result != null) ...[
          const SizedBox(height: 10),
          ToolResultList(
            title: _t('resultTitle'),
            values: [
              ToolValue(
                _level.name.toUpperCase(),
                toolStrF(kRaidCalcStrings, 'summary', [
                  input.disks,
                  '${_cap.text} ${_unit.name.toUpperCase()}',
                  result.arrayDisks,
                  result.spare,
                ]),
                note: result.leftoverDisks > 0
                    ? toolStrF(kRaidCalcStrings, 'leftover', [
                        result.leftoverDisks,
                      ])
                    : null,
              ),
              ToolValue(
                _t('usable'),
                toolStrF(kRaidCalcStrings, 'usableValue', [
                  formatRaidCapacity(result.usableGb),
                  formatRaidInt(result.usableGb),
                ]),
              ),
              ToolValue(
                _t('tib'),
                '${result.usableTib.toStringAsFixed(2)} TiB',
              ),
              ToolValue(_t('raw'), formatRaidCapacity(result.rawGb)),
              ToolValue(_t('overhead'), formatRaidCapacity(result.overheadGb)),
              ToolValue(_t('util'), formatRaidPercent(result.utilizationPct)),
              ToolValue(
                _t('parity'),
                toolStrF(kRaidCalcStrings, 'diskCount', [result.parityDisks]),
              ),
              ToolValue(
                _t('alloc'),
                toolStrF(kRaidCalcStrings, 'allocValue', [
                  result.dataDisks,
                  result.parityDisks,
                  result.spare,
                ]),
              ),
              ToolValue(
                _t('tolerance'),
                toolStrF(kRaidCalcStrings, 'toleranceValue', [
                  result.tolerance,
                ]),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ToolHint(_t('tibHint')),
        ],
        const SizedBox(height: 10),
        ToolTable(
          title: _t('compare'),
          icon: Icons.compare_arrows_rounded,
          headers: [
            _t('level'),
            _t('usable'),
            _t('util'),
            _t('tolerance'),
            _t('state'),
          ],
          flex: const [2, 3, 2, 3, 3],
          rows: compareRows,
        ),
        const SizedBox(height: 10),
        ToolTable(
          title: _t('infoTitle'),
          icon: Icons.table_chart_outlined,
          headers: [
            _t('level'),
            _t('minDisks'),
            _t('formula'),
            _t('tol'),
            _t('scene'),
          ],
          flex: const [2, 1, 4, 4, 4],
          rows: [
            for (final lv in RaidLevel.values)
              [
                ToolCell(
                  lv.name.toUpperCase(),
                  mono: true,
                  color: AppColors.primary,
                ),
                ToolCell('${kRaidLevelInfo[lv]!.minDisks}', mono: true),
                ToolCell(kRaidLevelInfo[lv]!.formula, mono: true),
                ToolCell(_t(kRaidLevelInfo[lv]!.toleranceKey)),
                ToolCell(_t(kRaidLevelInfo[lv]!.scenarioKey)),
              ],
          ],
        ),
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
}
