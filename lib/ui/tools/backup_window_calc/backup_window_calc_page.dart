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
import 'backup_window_calc.dart';
import 'backup_window_calc_lang.dart';
import 'backup_window_calc_strings.dart';

/// 「备份窗口与 RPO/RTO 计算器」。
class BackupWindowCalcPage extends StatefulWidget {
  const BackupWindowCalcPage({super.key});

  @override
  State<BackupWindowCalcPage> createState() => _BackupWindowCalcPageState();
}

class _BackupWindowCalcPageState extends State<BackupWindowCalcPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('backup_window_calc');

  late final Map<String, TextEditingController> _c = {
    'dataTb': _draft.controller('dataTb', '1'),
    'compressRatio': _draft.controller('compressRatio', '2'),
    'dedupPct': _draft.controller('dedupPct', '20'),
    'freqPerDay': _draft.controller('freqPerDay', '1'),
    'fullCycleDays': _draft.controller('fullCycleDays', '7'),
    'dailyChangePct': _draft.controller('dailyChangePct', '5'),
    'retentionDays': _draft.controller('retentionDays', '30'),
    'windowHours': _draft.controller('windowHours', '8'),
    'backupBandwidthMbps': _draft.controller('backupBandwidthMbps', '200'),
    'fixedOverheadMin': _draft.controller('fixedOverheadMin', '15'),
    'restoreSpeedMbps': _draft.controller('restoreSpeedMbps', '300'),
    'restoreOverheadMin': _draft.controller('restoreOverheadMin', '30'),
    'targetRpoHours': _draft.controller('targetRpoHours', '24'),
    'targetRtoHours': _draft.controller('targetRtoHours', '4'),
  };

  late BackupMode _mode =
      _draft.enumOf('mode', BackupMode.values) ?? BackupMode.incremental;
  late bool _copies3 = _draft.flag('copies3', fallback: true);
  late bool _media2 = _draft.flag('media2', fallback: true);
  late bool _offsite1 = _draft.flag('offsite1', fallback: false);

  String _t(String key) => toolStr(kBackupWindowCalcStrings, key);

  String _tf(String key, List<Object?> args) =>
      toolStrF(kBackupWindowCalcStrings, key, args);

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  double _v(String key) => double.tryParse(_c[key]!.text.trim()) ?? 0;

  BackupInput get _input => BackupInput(
    dataTb: _v('dataTb'),
    compressRatio: _v('compressRatio'),
    dedupPct: _v('dedupPct'),
    mode: _mode,
    freqPerDay: _v('freqPerDay'),
    fullCycleDays: _v('fullCycleDays'),
    dailyChangePct: _v('dailyChangePct'),
    retentionDays: _v('retentionDays'),
    windowHours: _v('windowHours'),
    backupBandwidthMbps: _v('backupBandwidthMbps'),
    fixedOverheadMin: _v('fixedOverheadMin'),
    restoreSpeedMbps: _v('restoreSpeedMbps'),
    restoreOverheadMin: _v('restoreOverheadMin'),
    targetRpoHours: _v('targetRpoHours'),
    targetRtoHours: _v('targetRtoHours'),
  );

  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : '$v';

  void _applyPreset(BackupPreset preset) {
    final i = preset.input;
    final values = {
      'dataTb': _fmt(i.dataTb),
      'compressRatio': _fmt(i.compressRatio),
      'dedupPct': _fmt(i.dedupPct),
      'freqPerDay': _fmt(i.freqPerDay),
      'fullCycleDays': _fmt(i.fullCycleDays),
      'dailyChangePct': _fmt(i.dailyChangePct),
      'retentionDays': _fmt(i.retentionDays),
      'windowHours': _fmt(i.windowHours),
      'backupBandwidthMbps': _fmt(i.backupBandwidthMbps),
      'fixedOverheadMin': _fmt(i.fixedOverheadMin),
      'restoreSpeedMbps': _fmt(i.restoreSpeedMbps),
      'restoreOverheadMin': _fmt(i.restoreOverheadMin),
      'targetRpoHours': _fmt(i.targetRpoHours),
      'targetRtoHours': _fmt(i.targetRtoHours),
    };
    values.forEach((key, value) => _c[key]!.text = value);
    _draft.setEnum('mode', i.mode);
    setState(() => _mode = i.mode);
  }

  Widget _numField(
    String key,
    String labelKey, {
    String suffix = '',
    double width = 180,
  }) => SizedBox(
    width: width,
    child: ToolNumberField(
      label: _t(labelKey),
      controller: _c[key]!,
      suffix: suffix,
      onChanged: (_) => setState(() {}),
    ),
  );

  Widget _check(
    String label, {
    String? tip,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => CheckboxListTile(
    value: value,
    onChanged: (v) => onChanged(v ?? false),
    title: Text(label, style: const TextStyle(fontSize: 12.5)),
    subtitle: tip == null
        ? null
        : Text(
            tip,
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
    dense: true,
    contentPadding: EdgeInsets.zero,
    controlAffinity: ListTileControlAffinity.leading,
    visualDensity: VisualDensity.compact,
  );

  Widget _resultRow(String label, String value, {String? note}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 126,
          child: Text(
            label,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(
                value,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (note != null)
                Text(
                  note,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _metric({
    required String label,
    required String value,
    required String badge,
    required bool ok,
    required String note,
  }) => SizedBox(
    width: 210,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 3),
        Row(
          children: [
            Flexible(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 6),
            _badge(badge, ok ? AppColors.tertiary : AppColors.error),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          note,
          style: TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
        ),
      ],
    ),
  );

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

  @override
  Widget build(BuildContext context) {
    final inp = _input;
    final errors = validateBackup(inp);
    final r = calcBackup(inp);
    final hourUnit = _t('uHour');
    final minuteUnit = _t('uMinute');
    final dayUnit = _t('uDay');

    final checklist = [
      (
        label: _t('copy3'),
        tip: _t('copy3Tip'),
        value: _copies3,
        onChanged: (bool v) {
          _draft.setFlag('copies3', v);
          setState(() => _copies3 = v);
        },
      ),
      (
        label: _t('media2'),
        tip: _t('media2Tip'),
        value: _media2,
        onChanged: (bool v) {
          _draft.setFlag('media2', v);
          setState(() => _media2 = v);
        },
      ),
      (
        label: _t('offsite1'),
        tip: _t('offsite1Tip'),
        value: _offsite1,
        onChanged: (bool v) {
          _draft.setFlag('offsite1', v);
          setState(() => _offsite1 = v);
        },
      ),
    ];

    final chainParts = <String>[];
    if (r.restoreChainFull > 0) {
      chainParts.add(_tf('chainFull', [r.restoreChainFull]));
    }
    if (r.restoreChainInc > 0) {
      chainParts.add(
        _tf(inp.mode == BackupMode.differential ? 'chainDiff' : 'chainInc', [
          r.restoreChainInc,
        ]),
      );
    }
    final chainText = _tf('describeChain', [
      chainParts.join(' + '),
      formatGb(r.restoreChainGb),
    ]);

    return ToolPage(
      title: toolText(kBackupWindowCalcLang).name,
      icon: Icons.backup_outlined,
      children: [
        ToolHint(_t('desc')),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('presets'),
          icon: Icons.auto_fix_high_rounded,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in kBackupPresets)
                OutlinedButton(
                  onPressed: () => _applyPreset(p),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _t(p.labelKey),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        _t(p.descKey),
                        style: TextStyle(
                          fontSize: 10.5,
                          color: AppColors.textSecondary,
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
          title: _t('secData'),
          icon: Icons.storage_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _numField('dataTb', 'dataTb', suffix: _t('uTb')),
                  _numField('compressRatio', 'compressRatio'),
                  _numField('dedupPct', 'dedupPct', suffix: _t('uPercent')),
                ],
              ),
              const SizedBox(height: 8),
              ToolHint(
                _tf('effectiveNote', [r.effectiveRatioPct.toStringAsFixed(0)]),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('secPolicy'),
          icon: Icons.schedule_rounded,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SizedBox(
                width: 190,
                child: ToolSelect<BackupMode>(
                  label: _t('mode'),
                  value: _mode,
                  items: BackupMode.values,
                  labelOf: (v) => _t(kBackupModeInfo[v]!.labelKey),
                  onChanged: (v) {
                    _draft.setEnum('mode', v);
                    setState(() => _mode = v);
                  },
                ),
              ),
              _numField('freqPerDay', 'freqPerDay', suffix: _t('uTimesPerDay')),
              _numField('fullCycleDays', 'fullCycleDays', suffix: _t('uDay')),
              _numField(
                'dailyChangePct',
                'dailyChangePct',
                suffix: _t('uPercent'),
              ),
              _numField('retentionDays', 'retentionDays', suffix: _t('uDay')),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('secWindow'),
          icon: Icons.tune_rounded,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _numField('windowHours', 'windowHours', suffix: _t('uHour')),
              _numField(
                'backupBandwidthMbps',
                'backupBandwidthMbps',
                suffix: _t('uMbPerSec'),
              ),
              _numField(
                'fixedOverheadMin',
                'fixedOverheadMin',
                suffix: _t('uMinute'),
              ),
              _numField(
                'restoreSpeedMbps',
                'restoreSpeedMbps',
                suffix: _t('uMbPerSec'),
              ),
              _numField(
                'restoreOverheadMin',
                'restoreOverheadMin',
                suffix: _t('uMinute'),
              ),
              _numField(
                'targetRpoHours',
                'targetRpoHours',
                suffix: _t('uHour'),
              ),
              _numField(
                'targetRtoHours',
                'targetRtoHours',
                suffix: _t('uHour'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('sec321'),
          icon: Icons.checklist_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final c in checklist)
                _check(
                  c.label,
                  tip: c.tip,
                  value: c.value,
                  onChanged: c.onChanged,
                ),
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
        ],
        const SizedBox(height: 10),
        ToolSection(
          title: _t('results'),
          icon: Icons.fact_check_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 18,
                runSpacing: 14,
                children: [
                  _metric(
                    label: _t('actualRpo'),
                    value: formatHours(
                      r.actualRpoHours,
                      hourUnit: hourUnit,
                      dayUnit: dayUnit,
                    ),
                    badge: r.rpoOk ? _t('ok') : _t('miss'),
                    ok: r.rpoOk,
                    note: _tf('targetRpoNote', [
                      _fmt(inp.targetRpoHours),
                      formatGb(r.maxDataLossGb),
                    ]),
                  ),
                  _metric(
                    label: _t('estRto'),
                    value: formatMinutes(
                      r.estimatedRtoMin,
                      hourUnit: hourUnit,
                      minuteUnit: minuteUnit,
                    ),
                    badge: r.rtoOk ? _t('ok') : _t('miss'),
                    ok: r.rtoOk,
                    note: _tf('targetRtoNote', [
                      _fmt(inp.targetRtoHours),
                      formatGb(r.restoreChainGb),
                    ]),
                  ),
                  _metric(
                    label: _t('backupWindow'),
                    value: r.windowOk
                        ? _tf('windowMet', [
                            r.windowUsagePct.toStringAsFixed(0),
                          ])
                        : _tf('windowExceeded', [
                            r.windowUsagePct.toStringAsFixed(0),
                          ]),
                    badge: r.windowOk ? _t('ok') : _t('miss'),
                    ok: r.windowOk,
                    note: _tf('minBwNote', [r.minBandwidthMbps.ceil()]),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(height: 1, color: AppColors.outline),
              const SizedBox(height: 8),
              _resultRow(_t('fullData'), formatGb(r.fullDataGb)),
              _resultRow(
                _t('fullDuration'),
                formatMinutes(
                  r.fullDurationMin,
                  hourUnit: hourUnit,
                  minuteUnit: minuteUnit,
                ),
              ),
              _resultRow(_t('incData'), formatGb(r.incDataGb)),
              _resultRow(
                _t('incDuration'),
                formatMinutes(
                  r.incDurationMin,
                  hourUnit: hourUnit,
                  minuteUnit: minuteUnit,
                ),
              ),
              _resultRow(_t('chainData'), formatGb(r.restoreChainGb)),
              _resultRow(
                _t('retention'),
                formatGb(r.retentionTotalGb),
                note: _tf('retentionInlineNote', [
                  r.retentionFullCount,
                  r.retentionIncCount,
                ]),
              ),
              _resultRow(
                _t('reserveBuffer'),
                formatGb(r.retentionWithBufferGb),
              ),
              _resultRow(
                _t('minBandwidth'),
                '${r.minBandwidthMbps.toStringAsFixed(1)} MB/s',
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('windowAssess'),
          icon: Icons.assessment_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _tf('windowSummary', [
                  formatGb(r.fullDataGb),
                  _fmt(inp.backupBandwidthMbps),
                  formatMinutes(
                    r.fullDurationMin,
                    hourUnit: hourUnit,
                    minuteUnit: minuteUnit,
                  ),
                  _fmt(inp.windowHours),
                  (inp.windowHours - r.fullDurationMin / 60 < 0
                          ? 0.0
                          : inp.windowHours - r.fullDurationMin / 60)
                      .toStringAsFixed(2),
                  formatGb(r.incDataGb),
                  formatMinutes(
                    r.incDurationMin,
                    hourUnit: hourUnit,
                    minuteUnit: minuteUnit,
                  ),
                ]),
                style: const TextStyle(fontSize: 12.5, height: 1.55),
              ),
              const SizedBox(height: 6),
              Text(
                '$chainText，${_tf('restoreSummary', [_fmt(inp.restoreSpeedMbps), formatMinutes(r.estimatedRtoMin, hourUnit: hourUnit, minuteUnit: minuteUnit), _fmt(inp.restoreOverheadMin)])}',
                style: const TextStyle(fontSize: 12.5, height: 1.55),
              ),
              const SizedBox(height: 6),
              Text(
                _tf('retentionSummary', [
                  _fmt(inp.retentionDays),
                  r.retentionFullCount,
                  r.retentionIncCount,
                  formatGb(r.retentionTotalGb),
                  formatGb(r.retentionWithBufferGb),
                ]),
                style: const TextStyle(fontSize: 12.5, height: 1.55),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('sec321Result'),
          icon: Icons.rule_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final c in checklist) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _badge(
                      c.value ? _t('met') : _t('missing'),
                      c.value ? AppColors.tertiary : AppColors.error,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.label, style: const TextStyle(fontSize: 12.5)),
                          Text(
                            c.value ? c.tip : _t('addAndRecheck'),
                            style: TextStyle(
                              fontSize: 10.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolTable(
          title: _t('secModeCompare'),
          icon: Icons.compare_arrows_rounded,
          headers: [
            _t('hMode'),
            _t('hData'),
            _t('hChain'),
            _t('hFeature'),
            _t('hScene'),
          ],
          rows: [
            for (final m in BackupMode.values)
              [
                ToolCell(
                  inp.mode == m
                      ? '${_t(kBackupModeInfo[m]!.labelKey)} · ${_t('current')}'
                      : _t(kBackupModeInfo[m]!.labelKey),
                  mono: true,
                ),
                ToolCell(
                  _t(switch (m) {
                    BackupMode.full => 'dataFull',
                    BackupMode.incremental => 'dataIncremental',
                    BackupMode.differential => 'dataDifferential',
                  }),
                ),
                ToolCell(_t(kBackupModeInfo[m]!.chainKey)),
                ToolCell(_t(kBackupModeInfo[m]!.featureKey)),
                ToolCell(_t(kBackupModeInfo[m]!.sceneKey)),
              ],
          ],
          flex: const [2, 3, 3, 3, 3],
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('secNotes'),
          icon: Icons.notes_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 1; i <= 6; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text(
                    '· ${_t('note$i')}',
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.55,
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
