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
import 'disk_watermark.dart';
import 'disk_watermark_lang.dart';
import 'disk_watermark_strings.dart';

/// 「磁盘水位预估」：按当前使用量与日均增长推算水位和写满时间。
class DiskWatermarkPage extends StatefulWidget {
  const DiskWatermarkPage({super.key});

  @override
  State<DiskWatermarkPage> createState() => _DiskWatermarkPageState();
}

class _DiskWatermarkPageState extends State<DiskWatermarkPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('disk_watermark');
  late final TextEditingController _total = _draft.controller(
    'total',
    '${kDiskDefaultTotalGB.toInt()}',
  );
  late final TextEditingController _usedValue = _draft.controller(
    'usedValue',
    '${kDiskDefaultUsedValue.toInt()}',
  );
  late final TextEditingController _rateValue = _draft.controller(
    'rateValue',
    '${kDiskDefaultRateValue.toInt()}',
  );
  late final TextEditingController _baseDate = _draft.controller(
    'baseDate',
    '',
  );
  late UsedMode _usedMode = (_draft.text('usedMode') ?? 'percent') == 'capacity'
      ? UsedMode.capacity
      : UsedMode.percent;
  late String _rateUnit = _draft.text('rateUnit') ?? 'GB/day';
  late int _threshold =
      int.tryParse(_draft.text('threshold') ?? '85') ??
      kDiskDefaultThresholdPercent;

  String _t(String key) => toolStr(kDiskWatermarkStrings, key);

  @override
  void dispose() {
    _total.dispose();
    _usedValue.dispose();
    _rateValue.dispose();
    _baseDate.dispose();
    super.dispose();
  }

  String _durationText(double? days) {
    if (days == null) return _t('noTime');
    final d = splitDiskDuration(days);
    if (d.months.isEmpty) return '${d.days} ${_t('dayUnit')}';
    return '${d.months} ${_t('monthUnit')} (${d.days} ${_t('dayUnit')})';
  }

  @override
  Widget build(BuildContext context) {
    final input = DiskInput(
      totalGB: double.tryParse(_total.text.trim()) ?? 0,
      usedMode: _usedMode,
      usedValue: double.tryParse(_usedValue.text.trim()) ?? 0,
      rateUnit: _rateUnit,
      rateValue: double.tryParse(_rateValue.text.trim()) ?? 0,
      thresholdPercent: _threshold,
      sustainDays: kDiskDefaultSustainDays,
      baseDate: _baseDate.text,
    );
    final r = computeDiskWatermark(input);
    final progress = (r.usedPercent.clamp(0, 100)) / 100;
    final over = r.usedPercent >= _threshold;
    return ToolPage(
      title: toolText(kDiskWatermarkLang).name,
      icon: Icons.storage_outlined,
      children: [
        ToolSection(
          title: _t('capacitySection'),
          icon: Icons.tune_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolNumberField(
                label: _t('total'),
                controller: _total,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ToolSelect<UsedMode>(
                      label: _t('used'),
                      value: _usedMode,
                      items: const [UsedMode.percent, UsedMode.capacity],
                      labelOf: (mode) => mode == UsedMode.percent
                          ? _t('byPercent')
                          : _t('byCapacity'),
                      onChanged: (value) {
                        _draft.set(
                          'usedMode',
                          value == UsedMode.percent ? 'percent' : 'capacity',
                        );
                        setState(() => _usedMode = value);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ToolNumberField(
                      label: _usedMode == UsedMode.percent ? '%' : 'GB',
                      controller: _usedValue,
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
                      label: _t('rate'),
                      controller: _rateValue,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ToolSelect<String>(
                      label: _t('rate'),
                      value: _rateUnit,
                      items: kDiskRateUnits,
                      labelOf: (unit) => unit,
                      onChanged: (value) {
                        _draft.set('rateUnit', value);
                        setState(() => _rateUnit = value);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _t('thresholdPercent'),
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                children: [
                  for (final value in kDiskThresholds)
                    ChoiceChip(
                      label: Text('$value%'),
                      selected: _threshold == value,
                      onSelected: (_) {
                        _draft.set('threshold', '$value');
                        setState(() => _threshold = value);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 8),
              ToolTextField(
                label: _t('baseDate'),
                controller: _baseDate,
                hint: '2026-01-01',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Text(
                _t('rateHint'),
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
          icon: Icons.timelapse_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolResultList(
                title: toolStrF(kDiskWatermarkStrings, 'toThreshold', [
                  _threshold,
                ]),
                values: [
                  ToolValue(
                    toolStrF(kDiskWatermarkStrings, 'toThreshold', [
                      _threshold,
                    ]),
                    r.thresholdDate.isEmpty
                        ? _durationText(r.daysToThreshold)
                        : '${_durationText(r.daysToThreshold)}  (${r.thresholdDate})',
                  ),
                  ToolValue(
                    _t('toFull'),
                    r.fullDate.isEmpty
                        ? _durationText(r.daysToFull)
                        : '${_durationText(r.daysToFull)}  (${r.fullDate})',
                  ),
                  ToolValue(
                    _t('current'),
                    '${r.usedPercent.toStringAsFixed(2)}% '
                    '(${formatCapacity(r.usedGB)} / '
                    '${formatCapacity(r.totalGB)})',
                  ),
                  ToolValue(_t('remaining'), formatCapacity(r.remainingGB)),
                  ToolValue(_t('daily'), formatCapacity(r.dailyGB)),
                  ToolValue(_t('monthly'), formatCapacity(r.monthlyGB)),
                  ToolValue(_t('yearly'), formatCapacity(r.yearlyGB)),
                  ToolValue(_t('threshold'), formatCapacity(r.thresholdGB)),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: AppColors.surfaceHigh,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    over ? AppColors.error : AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('budget'),
          icon: Icons.account_balance_wallet_outlined,
          child: ToolResultList(
            title: _t('budget'),
            values: [
              ToolValue(
                toolStrF(kDiskWatermarkStrings, 'maxDaily', [
                  kDiskDefaultSustainDays,
                ]),
                formatCapacity(r.maxDailyToSustain),
                note:
                    '${formatCapacity(r.dailyGB)}'
                    '${r.overBudget ? _t('overBudget') : _t('withinBudget')}',
              ),
              ToolValue(
                toolStrF(kDiskWatermarkStrings, 'suggested', [
                  kDiskDefaultSustainDays,
                ]),
                formatCapacity(r.suggestedTotalGB),
              ),
              ToolValue(
                toolStrF(kDiskWatermarkStrings, 'extra', [
                  formatCapacity(r.extraGB),
                  kDiskDefaultSustainDays,
                  _threshold,
                ]),
                formatCapacity(r.extraGB),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('commands'),
          icon: Icons.terminal_rounded,
          trailing: TextButton.icon(
            onPressed: () => copyToolText(context, kDiskCommands, _t('copied')),
            icon: const Icon(Icons.copy_rounded, size: 15),
            label: Text(_t('copy')),
          ),
          child: SelectableText(
            kDiskCommands,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.5,
              color: AppColors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
