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
import 'lvm_calc.dart';
import 'lvm_calc_lang.dart';
import 'lvm_calc_strings.dart';

/// 「LVM 规划计算器」：规划 VG/LV 并生成 LVM 创建命令。
class LvmCalcPage extends StatefulWidget {
  const LvmCalcPage({super.key});

  @override
  State<LvmCalcPage> createState() => _LvmCalcPageState();
}

class _LvmCalcPageState extends State<LvmCalcPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('lvm_calc');
  late final TextEditingController _diskCount = _draft.controller(
    'diskCount',
    '${kDefaultLvmInput.diskCount}',
  );
  late final TextEditingController _diskSize = _draft.controller(
    'diskSize',
    '${kDefaultLvmInput.diskSize}',
  );
  late final TextEditingController _vgReserve = _draft.controller(
    'vgReserve',
    '${kDefaultLvmInput.vgReservePercent}',
  );
  late final TextEditingController _vgName = _draft.controller(
    'vgName',
    kDefaultLvmInput.vgName,
  );
  late final TextEditingController _fsOverhead = _draft.controller(
    'fsOverhead',
    '${kDefaultLvmInput.fsOverheadPercent}',
  );
  late final TextEditingController _lvs = _draft.controller(
    'lvs',
    serializeLvmSpecs(kDefaultLvmInput.lvs),
  );
  late DiskUnit _unit = _draft.text('unit') == 'gb' ? DiskUnit.gb : DiskUnit.tb;
  late int _peSize = int.tryParse(_draft.text('peSize') ?? '') ?? 4;

  String _t(String key) => toolStr(kLvmCalcStrings, key);

  @override
  void dispose() {
    _diskCount.dispose();
    _diskSize.dispose();
    _vgReserve.dispose();
    _vgName.dispose();
    _fsOverhead.dispose();
    _lvs.dispose();
    super.dispose();
  }

  LvmInput get _input => LvmInput(
    diskCount: int.tryParse(_diskCount.text.trim()) ?? 0,
    diskSize: double.tryParse(_diskSize.text.trim()) ?? 0,
    diskUnit: _unit,
    peSizeMb: _peSize,
    vgReservePercent: double.tryParse(_vgReserve.text.trim()) ?? 0,
    vgName: _vgName.text.trim(),
    fsOverheadPercent: double.tryParse(_fsOverhead.text.trim()) ?? 0,
    lvs: parseLvmSpecs(_lvs.text),
  );

  void _applyPreset(LvmPreset preset) {
    _lvs.text = serializeLvmSpecs(preset.lvs);
    _draft.set('lvs', _lvs.text);
    if (preset.vgReservePercent != null) {
      _vgReserve.text = '${preset.vgReservePercent}';
      _draft.set('vgReserve', _vgReserve.text);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final input = _input;
    final result = computeLvm(input);
    final commands = buildLvmCommands(input, result);
    return ToolPage(
      title: toolText(kLvmCalcLang).name,
      icon: Icons.sd_storage_outlined,
      children: [
        ToolSection(
          title: _t('vgPlan'),
          icon: Icons.tune_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: ToolNumberField(
                      label: _t('diskCount'),
                      controller: _diskCount,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ToolNumberField(
                      label: _t('diskSize'),
                      controller: _diskSize,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ToolSelect<DiskUnit>(
                      label: _t('diskSize'),
                      value: _unit,
                      items: DiskUnit.values,
                      labelOf: (v) => v.name.toUpperCase(),
                      onChanged: (value) {
                        _draft.set('unit', value.name);
                        setState(() => _unit = value);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ToolSelect<int>(
                      label: _t('peSize'),
                      value: _peSize,
                      items: kLvmPeOptions,
                      labelOf: (v) => '$v MB',
                      onChanged: (value) {
                        _draft.set('peSize', '$value');
                        setState(() => _peSize = value);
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
                      label: _t('vgReserve'),
                      controller: _vgReserve,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ToolNumberField(
                      label: _t('fsOverhead'),
                      controller: _fsOverhead,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ToolTextField(
                label: _t('vgName'),
                controller: _vgName,
                onChanged: (_) => setState(() {}),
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
                  for (final preset in kLvmPresets)
                    ActionChip(
                      label: Text(
                        _t(preset.labelKey),
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      onPressed: () => _applyPreset(preset),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('lvPlan'),
          icon: Icons.storage_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolTextArea(
                label: '',
                controller: _lvs,
                hint: _t('lvsHint'),
                minLines: 4,
                maxLines: 10,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 4),
              Text(
                _t('lvZeroHint'),
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (result.error != null) ...[
          const SizedBox(height: 10),
          ToolHint(result.error!, tone: ToolHintTone.error),
        ],
        const SizedBox(height: 10),
        ToolResultList(
          title: _t('resultTitle'),
          values: [
            ToolValue(_t('raw'), formatLvmGb(result.rawGb)),
            ToolValue(_t('reserve'), formatLvmGb(result.vgReserveGb)),
            ToolValue(
              _t('aligned'),
              formatLvmGb(result.peAlignedGb),
              note: toolStrF(kLvmCalcStrings, 'peInfo', [
                result.peCount,
                _peSize,
                (result.metadataGb * 1024).toStringAsFixed(2),
              ]),
            ),
            ToolValue(
              _t('allocated'),
              '${formatLvmGb(result.allocatedGb)} / ${formatLvmGb(result.peAlignedGb)}',
            ),
            ToolValue(_t('remaining'), formatLvmGb(result.remainingGb)),
            ToolValue(_t('fsOverheadGb'), formatLvmGb(result.fsOverheadGb)),
            ToolValue(_t('writable'), formatLvmGb(result.writableGb)),
            ToolValue(
              _t('usage'),
              '${result.usagePercent.toStringAsFixed(2)} %',
            ),
            ToolValue(
              _t('singleDisk'),
              formatLvmGb(diskUnitToGb(input.diskSize, input.diskUnit)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('commands'),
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
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _t('deviceHint'),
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
}
