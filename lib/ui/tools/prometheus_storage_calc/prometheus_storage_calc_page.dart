import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'prometheus_storage_calc.dart';
import 'prometheus_storage_calc_lang.dart';
import 'prometheus_storage_calc_strings.dart';

enum _PromTab { args, alerts, analysis }

/// 「Prometheus 存储容量估算器」。
class PrometheusStorageCalcPage extends StatefulWidget {
  const PrometheusStorageCalcPage({super.key});

  @override
  State<PrometheusStorageCalcPage> createState() =>
      _PrometheusStorageCalcPageState();
}

class _PrometheusStorageCalcPageState extends State<PrometheusStorageCalcPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('prometheus_storage_calc');
  final PromStorageInput _inp = kDefaultPromStorageInput;

  late final TextEditingController _series = _draft.controller(
    'series',
    _fmtInp(_inp.series),
  );
  late final TextEditingController _interval = _draft.controller(
    'scrapeInterval',
    _fmtInp(_inp.scrapeInterval),
  );
  late final TextEditingController _bytes = _draft.controller(
    'bytesPerSample',
    _fmtInp(_inp.bytesPerSample),
  );
  late final TextEditingController _retention = _draft.controller(
    'retentionDays',
    _fmtInp(_inp.retentionDays),
  );
  late final TextEditingController _margin = _draft.controller(
    'diskMargin',
    _fmtInp(_inp.diskMargin),
  );
  late final TextEditingController _path = _draft.controller(
    'tsdbPath',
    _inp.tsdbPath,
  );
  late final TextEditingController _capacity = _draft.controller(
    'diskCapacityGb',
    _fmtInp(_inp.diskCapacityGb),
  );
  late final TextEditingController _instances = _draft.controller(
    'instances',
    _fmtInp(_inp.instances),
  );

  late _PromTab _tab = _draft.enumOf('tab', _PromTab.values) ?? _PromTab.args;

  static String _fmtInp(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : '$v';

  String _t(String key) => toolStr(kPrometheusStorageCalcStrings, key);

  String _tf(String key, List<Object?> args) =>
      toolStrF(kPrometheusStorageCalcStrings, key, args);

  @override
  void dispose() {
    for (final c in [
      _series,
      _interval,
      _bytes,
      _retention,
      _margin,
      _path,
      _capacity,
      _instances,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  double _num(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  PromStorageInput get _input => PromStorageInput(
    series: _num(_series),
    scrapeInterval: _num(_interval),
    bytesPerSample: _num(_bytes),
    retentionDays: _num(_retention),
    diskMargin: _num(_margin),
    tsdbPath: _path.text,
    diskCapacityGb: _num(_capacity),
    instances: _num(_instances),
  );

  void _applyPreset(PromStoragePreset p) {
    final v = p.input;
    _series.text = _fmtInp(v.series);
    _interval.text = _fmtInp(v.scrapeInterval);
    _bytes.text = _fmtInp(v.bytesPerSample);
    _retention.text = _fmtInp(v.retentionDays);
    _margin.text = _fmtInp(v.diskMargin);
    _path.text = v.tsdbPath;
    _capacity.text = _fmtInp(v.diskCapacityGb);
    _instances.text = _fmtInp(v.instances);
    setState(() {});
  }

  Color _levelColor(PromRiskLevel l) => switch (l) {
    PromRiskLevel.high => AppColors.error,
    PromRiskLevel.medium => AppColors.warning,
    PromRiskLevel.low => AppColors.tertiary,
  };

  String _levelKey(PromRiskLevel l) => switch (l) {
    PromRiskLevel.high => 'riskHigh',
    PromRiskLevel.medium => 'riskMedium',
    PromRiskLevel.low => 'riskLow',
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

  Widget _numField(
    String label,
    TextEditingController c, {
    double width = 180,
  }) => SizedBox(
    width: width,
    child: ToolNumberField(
      label: label,
      controller: c,
      onChanged: (_) => setState(() {}),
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
        fontFeatures: [FontFeature.tabularFigures()],
      ),
    ),
  );

  Widget _metric(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
      ),
      const SizedBox(height: 2),
      Text(
        value,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final inp = _input;
    final errors = validatePromStorage(inp);
    final result = calculatePromStorage(inp);
    final risks = checkPromStorageRisks(inp, result);
    final level = overallPromRisk(risks);
    final args = buildPromStartupArgs(inp, result);
    final alerts = buildPromAlertRules(inp, result);
    final analysis = buildPromAnalysisCommands(inp, result);
    final summary = buildPromSummary(inp, result);
    final activeConfig = switch (_tab) {
      _PromTab.args => args,
      _PromTab.alerts => alerts,
      _PromTab.analysis => analysis,
    };
    final usagePct = result.diskUsagePct.clamp(0, 100).toDouble();

    return ToolPage(
      title: toolText(kPrometheusStorageCalcLang).name,
      icon: Icons.stacked_line_chart_rounded,
      children: [
        ToolHint(_t('desc')),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('presetsTitle'),
          icon: Icons.auto_fix_high_rounded,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in kPromStoragePresets)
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
          title: _t('scaleTitle'),
          icon: Icons.tune_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _numField(_t('series'), _series),
                  _numField(_t('scrapeInterval'), _interval, width: 140),
                  _numField(_t('bytesPerSample'), _bytes, width: 210),
                  _numField(_t('retentionDays'), _retention, width: 140),
                  _numField(_t('diskMargin'), _margin, width: 160),
                  SizedBox(
                    width: 260,
                    child: ToolTextField(
                      label: _t('tsdbPath'),
                      controller: _path,
                      hint: '/var/lib/prometheus',
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ToolHint(_t('seriesHint')),
              const SizedBox(height: 4),
              ToolHint(_t('formulaHint')),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('diskTitle'),
          icon: Icons.storage_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _numField(_t('diskCapacityGb'), _capacity, width: 210),
                  _numField(_t('instances'), _instances, width: 230),
                ],
              ),
              const SizedBox(height: 8),
              ToolHint(_t('capacityHint')),
              const SizedBox(height: 4),
              ToolHint(_t('haHint')),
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
            title: _t('resultTitle'),
            icon: Icons.analytics_outlined,
            trailing: TextButton.icon(
              onPressed: () => copyToolText(context, summary, _t('copied')),
              icon: const Icon(Icons.copy_rounded, size: 15),
              label: Text(_t('copySummary')),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 20,
                  runSpacing: 12,
                  children: [
                    _metric(
                      _t('samplesPerSec'),
                      '${fmtSampleRate(result.samplesPerSec)} samples/s',
                    ),
                    _metric(
                      _t('dailySize'),
                      _tf('dailySizeFmt', [fmtDailySize(result.dailyGb)]),
                    ),
                    _metric(
                      _t('retentionData'),
                      '${result.retentionGb.toStringAsFixed(2)} GB',
                    ),
                    _metric(
                      _t('suggestedDisk'),
                      '${result.suggestedDiskGb.toStringAsFixed(1)} GB',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _t('diskUsage'),
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${result.suggestedDiskGb.toStringAsFixed(1)} GB / ${promFmtNumber(inp.diskCapacityGb)} GB  ${fmtPercent(result.diskUsagePct)} %',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: usagePct / 100,
                    minHeight: 6,
                    backgroundColor: AppColors.outline.withValues(alpha: 0.4),
                    color: usagePct > 85 ? AppColors.error : AppColors.primary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _tf('supportHint', [
                    result.supportDays.toStringAsFixed(1),
                    promFmtNumber(inp.retentionDays),
                    promFmtNumber(inp.diskMargin),
                    result.recommendedRetentionSizeGb,
                  ]),
                  style: const TextStyle(fontSize: 12, height: 1.5),
                ),
                const SizedBox(height: 12),
                Text(
                  _t('otherMetrics'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                ToolResultList(
                  title: _t('otherMetrics'),
                  values: [
                    ToolValue(
                      _t('dailySamples'),
                      promFmtNumber(result.dailySamples),
                    ),
                    ToolValue(
                      _t('writeRate'),
                      '${result.writeRateMBps.toStringAsFixed(2)} MB/s',
                    ),
                    ToolValue(
                      _t('monthlyYearly'),
                      '${result.monthlyGb.toStringAsFixed(2)} GB / ${result.yearlyGb.toStringAsFixed(2)} GB',
                    ),
                    ToolValue(
                      _tf('totalDiskFmt', [promFmtNumber(inp.instances)]),
                      '${result.totalDiskGb.toStringAsFixed(1)} GB',
                    ),
                    ToolValue(
                      _t('headMemory'),
                      '${result.headMemoryMb.toStringAsFixed(1)} MB',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('riskTitle'),
            icon: Icons.health_and_safety_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      '${_t('riskLevel')}：',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    _badge(_t(_levelKey(level)), _levelColor(level)),
                  ],
                ),
                if (risks.isNotEmpty) const SizedBox(height: 8),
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
            title: _t('configTitle'),
            icon: Icons.terminal_rounded,
            trailing: TextButton.icon(
              onPressed: () =>
                  copyToolText(context, activeConfig, _t('copied')),
              icon: const Icon(Icons.copy_rounded, size: 15),
              label: Text(_t('copy')),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    for (final t in _PromTab.values)
                      ChoiceChip(
                        label: Text(
                          _t(switch (t) {
                            _PromTab.args => 'tabArgs',
                            _PromTab.alerts => 'tabAlerts',
                            _PromTab.analysis => 'tabAnalysis',
                          }),
                          style: const TextStyle(fontSize: 12),
                        ),
                        selected: _tab == t,
                        onSelected: (_) {
                          _draft.setEnum('tab', t);
                          setState(() => _tab = t);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                _codeBlock(activeConfig),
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
}
