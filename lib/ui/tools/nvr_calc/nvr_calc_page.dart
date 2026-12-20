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
import 'nvr_calc.dart';
import 'nvr_calc_lang.dart';
import 'nvr_calc_strings.dart';

/// 「NVR 存储计算器」：按码率估算录像容量与所需硬盘数量。
class NvrCalcPage extends StatefulWidget {
  const NvrCalcPage({super.key});

  @override
  State<NvrCalcPage> createState() => _NvrCalcPageState();
}

class _NvrCalcPageState extends State<NvrCalcPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('nvr_calc');
  late final TextEditingController _cameras = _draft.controller('cameras', '4');
  late final TextEditingController _bitrate = _draft.controller('bitrate', '4');
  late final TextEditingController _hours = _draft.controller('hours', '24');
  late final TextEditingController _days = _draft.controller('days', '30');
  late final TextEditingController _overhead = _draft.controller(
    'overhead',
    '10',
  );
  late int _diskTb = int.tryParse(_draft.text('diskTb') ?? '') ?? 4;

  String _t(String key) => toolStr(kNvrCalcStrings, key);

  @override
  void dispose() {
    _cameras.dispose();
    _bitrate.dispose();
    _hours.dispose();
    _days.dispose();
    _overhead.dispose();
    super.dispose();
  }

  NvrInput get _input => NvrInput(
    cameras: double.tryParse(_cameras.text.trim()) ?? 0,
    bitrateMbps: double.tryParse(_bitrate.text.trim()) ?? 0,
    hoursPerDay: double.tryParse(_hours.text.trim()) ?? 0,
    days: double.tryParse(_days.text.trim()) ?? 0,
    overheadPct: double.tryParse(_overhead.text.trim()) ?? 0,
  );

  void _setNum(TextEditingController c, String field, num value) {
    c.text = '$value';
    _draft.set(field, c.text);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final input = _input;
    final result = calcNvr(input);
    final disks = result == null
        ? 0
        : nvrDiskCount(result.gbTotal, _diskTb.toDouble());
    final diskTotalGb = disks * _diskTb * kNvrGbPerTb;
    final spareGb = diskTotalGb - (result?.gbTotal ?? 0);
    return ToolPage(
      title: toolText(kNvrCalcLang).name,
      icon: Icons.videocam_outlined,
      children: [
        ToolSection(
          title: _t('params'),
          icon: Icons.tune_rounded,
          trailing: TextButton(
            onPressed: () {
              _draft.set('cameras', '0');
              _draft.set('bitrate', '0');
              _draft.set('hours', '0');
              _draft.set('days', '0');
              _draft.set('overhead', '0');
              setState(() {
                _cameras.text = '0';
                _bitrate.text = '0';
                _hours.text = '0';
                _days.text = '0';
                _overhead.text = '0';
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
                    child: ToolNumberField(
                      label: _t('cameras'),
                      controller: _cameras,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ToolNumberField(
                      label: _t('bitrate'),
                      controller: _bitrate,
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
                      label: _t('hours'),
                      controller: _hours,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ToolNumberField(
                      label: _t('days'),
                      controller: _days,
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
                      label: _t('overhead'),
                      controller: _overhead,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ToolSelect<int>(
                      label: _t('diskCap'),
                      value: _diskTb,
                      items: kNvrDiskSizesTb,
                      labelOf: (v) => '$v TB',
                      onChanged: (value) {
                        _draft.set('diskTb', '$value');
                        setState(() => _diskTb = value);
                      },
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
                  for (final preset in kNvrPresets)
                    ActionChip(
                      label: Text(
                        _t(preset.labelKey),
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      onPressed: () {
                        _setNum(_cameras, 'cameras', preset.input.cameras);
                        _setNum(_bitrate, 'bitrate', preset.input.bitrateMbps);
                        _setNum(_hours, 'hours', preset.input.hoursPerDay);
                        _setNum(_days, 'days', preset.input.days);
                        _setNum(
                          _overhead,
                          'overhead',
                          preset.input.overheadPct,
                        );
                      },
                    ),
                ],
              ),
              if (result == null) ...[
                const SizedBox(height: 8),
                ToolHint(_t('invalid'), tone: ToolHintTone.error),
              ],
            ],
          ),
        ),
        if (result != null) ...[
          const SizedBox(height: 10),
          ToolResultList(
            title: _t('resultTitle'),
            values: [
              ToolValue(_t('hour'), formatNvrCapacity(result.gbPerCamPerHour)),
              ToolValue(_t('day'), formatNvrCapacity(result.gbPerCamPerDay)),
              ToolValue(_t('dayAll'), formatNvrCapacity(result.gbPerDayTotal)),
              ToolValue(_t('raw'), formatNvrCapacity(result.gbRaw)),
              ToolValue(_t('total'), formatNvrCapacity(result.gbTotal)),
              ToolValue(
                _t('tb'),
                '${nvrFormatInt(result.gbTotal)} GB / '
                '${result.tbTotal.toStringAsFixed(2)} TB',
              ),
              ToolValue(
                _t('disks'),
                toolStrF(kNvrCalcStrings, 'disksValue', [disks, _diskTb]),
              ),
              ToolValue(
                _t('diskTotal'),
                formatNvrCapacity(diskTotalGb.toDouble()),
                note: toolStrF(kNvrCalcStrings, 'diskSummary', [
                  disks,
                  _diskTb,
                  formatNvrCapacity(diskTotalGb.toDouble()),
                  formatNvrCapacity(result.gbTotal),
                ]),
              ),
              ToolValue(
                _t('spare'),
                formatNvrCapacity(spareGb > 0 ? spareGb.toDouble() : 0.0),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ToolHint(_t('spareHint')),
        ],
        const SizedBox(height: 10),
        ToolSection(
          title: _t('formula'),
          icon: Icons.functions_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SelectableText(
                _t('formulaText'),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _t('formulaHint'),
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
        ToolTable(
          title: _t('reference'),
          icon: Icons.table_chart_outlined,
          headers: [
            _t('resolution'),
            _t('pixels'),
            'H.264 (Mbps)',
            'H.265 (Mbps)',
          ],
          flex: const [2, 2, 2, 2],
          rows: [
            for (final row in kNvrBitrateReference)
              [
                ToolCell(row.name, mono: true),
                ToolCell(row.pixels),
                ToolCell('${row.h264}', mono: true),
                ToolCell('${row.h265}', mono: true),
              ],
          ],
        ),
      ],
    );
  }
}
