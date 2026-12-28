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
import 'log_capacity_calc.dart';
import 'log_capacity_calc_lang.dart';
import 'log_capacity_calc_strings.dart';

/// 「日志容量与保留估算器」。
class LogCapacityCalcPage extends StatefulWidget {
  const LogCapacityCalcPage({super.key});

  @override
  State<LogCapacityCalcPage> createState() => _LogCapacityCalcPageState();
}

class _LogCapacityCalcPageState extends State<LogCapacityCalcPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('log_capacity_calc');

  late final TextEditingController _daily = _field('singleHostDailyGb', 5);
  late final TextEditingController _hosts = _field('hosts', 10);
  late final TextEditingController _compression = _field('compressionRatio', 4);
  late final TextEditingController _replicas = _field('replicas', 2);
  late final TextEditingController _overhead = _field('overheadPct', 10);
  late final TextEditingController _retention = _field('retentionDays', 30);
  late final TextEditingController _nodeDiskTb = _field('nodeDiskTb', 4);
  late final TextEditingController _nodeDiskCount = _field('nodeDiskCount', 1);
  late final TextEditingController _watermark = _field('watermarkPct', 85);
  late final TextEditingController _shardTarget = _field('shardTargetGb', 30);
  late final TextEditingController _localRetention = _field(
    'localRetentionDays',
    7,
  );
  late final TextEditingController _rotateSize = _field('rotateSizeMb', 1000);

  final List<TextEditingController> _all = [];

  TextEditingController _field(String key, double fallback) {
    final c = _draft.controller(key, _fmtNum(fallback));
    _all.add(c);
    return c;
  }

  String _t(String key) => toolStr(kLogCapacityCalcStrings, key);

  String _tf(String key, List<Object?> args) =>
      toolStrF(kLogCapacityCalcStrings, key, args);

  static String _fmtNum(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : '$v';

  double _val(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  @override
  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  LogCapacityInput get _inp => LogCapacityInput(
    singleHostDailyGb: _val(_daily),
    hosts: _val(_hosts),
    compressionRatio: _val(_compression),
    replicas: _val(_replicas),
    overheadPct: _val(_overhead),
    retentionDays: _val(_retention),
    nodeDiskTb: _val(_nodeDiskTb),
    nodeDiskCount: _val(_nodeDiskCount),
    watermarkPct: _val(_watermark),
    shardTargetGb: _val(_shardTarget),
    localRetentionDays: _val(_localRetention),
    rotateSizeMb: _val(_rotateSize),
  );

  void _applyPreset(LogCapacityPreset p) {
    final v = p.input;
    final map = <String, (TextEditingController, double)>{
      'singleHostDailyGb': (_daily, v.singleHostDailyGb),
      'hosts': (_hosts, v.hosts),
      'compressionRatio': (_compression, v.compressionRatio),
      'replicas': (_replicas, v.replicas),
      'overheadPct': (_overhead, v.overheadPct),
      'retentionDays': (_retention, v.retentionDays),
      'nodeDiskTb': (_nodeDiskTb, v.nodeDiskTb),
      'nodeDiskCount': (_nodeDiskCount, v.nodeDiskCount),
      'watermarkPct': (_watermark, v.watermarkPct),
      'shardTargetGb': (_shardTarget, v.shardTargetGb),
      'localRetentionDays': (_localRetention, v.localRetentionDays),
      'rotateSizeMb': (_rotateSize, v.rotateSizeMb),
    };
    for (final e in map.entries) {
      final s = _fmtNum(e.value.$2);
      e.value.$1.text = s;
      _draft.set(e.key, s);
    }
    setState(() {});
  }

  Color _riskColor(RiskLevel l) => switch (l) {
    RiskLevel.high => AppColors.error,
    RiskLevel.medium => AppColors.warning,
    RiskLevel.low => AppColors.tertiary,
  };

  String _riskKey(RiskLevel l) => switch (l) {
    RiskLevel.high => 'riskHigh',
    RiskLevel.medium => 'riskMedium',
    RiskLevel.low => 'riskLow',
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
    double width = 200,
    String suffix = '',
  }) => SizedBox(
    width: width,
    child: ToolNumberField(
      label: label,
      controller: c,
      suffix: suffix,
      onChanged: (_) => setState(() {}),
    ),
  );

  Widget _configBlock(String title, String text) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: () => copyToolText(context, text, _t('copied')),
            icon: const Icon(Icons.copy_rounded, size: 15),
            label: Text(_t('copy')),
          ),
        ],
      ),
      const SizedBox(height: 4),
      SelectableText(
        text,
        style: TextStyle(
          fontSize: 11.5,
          height: 1.45,
          color: AppColors.textPrimary,
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final inp = _inp;
    final errors = validateLogCapacity(inp);
    final r = calcLogCapacity(inp);
    final risks = checkLogRisks(inp, r);
    final level = overallLogRisk(risks);
    final ilm = buildEsIlm(inp);
    final logrotate = buildLogrotate(inp, r.rotateFiles);
    final loki = buildLokiConfig(inp, inp.replicas);
    final allConfig =
        '$ilm\n\n# /etc/logrotate.d/app\n$logrotate\n\n# loki.yaml\n$loki';

    return ToolPage(
      title: toolText(kLogCapacityCalcLang).name,
      icon: Icons.inventory_2_outlined,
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
              for (final p in kLogCapacityPresets)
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
          title: _t('genTitle'),
          icon: Icons.storage_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _numField(_t('dailyPerHost'), _daily, suffix: 'GB'),
                  _numField(_t('hosts'), _hosts),
                  _numField(_t('compression'), _compression, suffix: ': 1'),
                  _numField(_t('replicas'), _replicas),
                  _numField(_t('overhead'), _overhead, suffix: '%'),
                  _numField(_t('retention'), _retention),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _t('storageFormula'),
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('capacityTitle'),
          icon: Icons.dns_outlined,
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _numField(_t('nodeDiskTb'), _nodeDiskTb, suffix: 'TB'),
              _numField(_t('nodeDiskCount'), _nodeDiskCount),
              _numField(_t('watermark'), _watermark, suffix: '%'),
              _numField(_t('shardTarget'), _shardTarget, suffix: 'GB'),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('rotateTitle'),
          icon: Icons.history_rounded,
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _numField(_t('localRetention'), _localRetention),
              _numField(_t('rotateSize'), _rotateSize, suffix: 'MB'),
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
            icon: Icons.calculate_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tf('retentionLabel', [_fmtNum(inp.retentionDays)]),
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formatGb(r.storageGb),
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _tf('rawSummary', [
                    formatGb(r.totalRawGb),
                    logTrim(r.effectiveRatio, 1),
                    _fmtNum(inp.replicas),
                    logTrim(inp.overheadPct, 1),
                  ]),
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
          ToolResultList(
            title: _t('copyResultTitle'),
            icon: Icons.fact_check_outlined,
            copyMessage: _t('copied'),
            values: [
              ToolValue(
                _t('dailyRaw'),
                _tf('perDayFmt', [formatGb(r.dailyRawGb)]),
              ),
              ToolValue(
                _t('dailyStored'),
                _tf('perDayFmt', [formatGb(r.dailyTotalGb)]),
              ),
              ToolValue(_t('dailyRate'), formatRate(r.avgWriteMbps)),
              ToolValue(_t('monthlyStorage'), formatGb(r.monthlyGb)),
              ToolValue(_t('minNodes'), _tf('countFmt', [_fmtNum(r.minNodes)])),
              ToolValue(
                _t('shardsPerDay'),
                _tf('countFmt', [_fmtNum(r.shardsPerDay)]),
              ),
              ToolValue(
                _t('primaryShards'),
                _tf('countFmt', [_fmtNum(r.primaryShardsTotal)]),
              ),
              ToolValue(
                _t('totalShards'),
                _tf('countFmt', [_fmtNum(r.totalShardsWithReplicas)]),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('clusterTitle'),
            icon: Icons.hub_outlined,
            child: Text(
              _tf('clusterSummary', [
                logTrim(r.nodeBareTb, 2),
                logTrim(inp.watermarkPct, 1),
                logTrim(r.nodeEffectiveTb, 2),
                _fmtNum(r.minNodes),
                logTrim(r.clusterBareTb, 2),
                logTrim(r.clusterEffectiveTb, 2),
                logTrim(r.clusterUsagePct, 1),
              ]),
              style: const TextStyle(fontSize: 12.5, height: 1.55),
            ),
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('esTitle'),
            icon: Icons.layers_outlined,
            child: Text(
              _tf('esSummary', [
                _fmtNum(r.shardsPerDay),
                logTrim(r.avgShardGb, 2),
                logTrim(inp.shardTargetGb, 1),
                _fmtNum(inp.replicas),
                _fmtNum(r.totalShardsWithReplicas),
                _fmtNum(inp.retentionDays * 24),
              ]),
              style: const TextStyle(fontSize: 12.5, height: 1.55),
            ),
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('rotateEvalTitle'),
            icon: Icons.autorenew_rounded,
            child: Text(
              _tf('rotateEval', [
                logTrim(inp.singleHostDailyGb, 2),
                logTrim(inp.rotateSizeMb, 0),
                _fmtNum(r.rotatePerDay),
                _fmtNum(inp.localRetentionDays),
                _fmtNum(r.rotateFiles),
                formatGb(r.localDiskGb),
              ]),
              style: const TextStyle(fontSize: 12.5, height: 1.55),
            ),
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('archiveTitle'),
            icon: Icons.archive_outlined,
            child: Text(
              _tf('archiveNote', [
                _fmtNum(inp.retentionDays),
                formatGb(r.storageGb),
              ]),
              style: const TextStyle(fontSize: 12.5, height: 1.55),
            ),
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('riskTitle'),
            icon: Icons.report_problem_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${_t('riskLevel')}：',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    _badge(_t(_riskKey(level)), _riskColor(level)),
                  ],
                ),
                const SizedBox(height: 6),
                if (risks.isEmpty)
                  Text(
                    _t('noRisks'),
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                for (final x in risks)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _badge(_t(_riskKey(x.level)), _riskColor(x.level)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _t(x.key),
                            style: const TextStyle(fontSize: 12, height: 1.45),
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
            icon: Icons.code_rounded,
            trailing: TextButton.icon(
              onPressed: () => copyToolText(context, allConfig, _t('copied')),
              icon: const Icon(Icons.copy_rounded, size: 15),
              label: Text(_t('copyConfig')),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _t('configNote'),
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                _configBlock(_t('ilmTitle'), ilm),
                const SizedBox(height: 10),
                _configBlock(_t('logrotateTitle'), logrotate),
                const SizedBox(height: 10),
                _configBlock(_t('lokiTitle'), loki),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        ToolTable(
          title: _t('refTitle'),
          icon: Icons.table_chart_outlined,
          headers: [_t('refItem'), _t('refAdvice'), _t('refNote')],
          rows: [
            [
              ToolCell(_t('refComp')),
              ToolCell(_t('refCompAdvice')),
              ToolCell(_t('refCompNote')),
            ],
            [
              ToolCell(_t('refRep')),
              ToolCell(_t('refRepAdvice')),
              ToolCell(_t('refRepNote')),
            ],
            [
              ToolCell(_t('refOverhead')),
              ToolCell(_t('refOverheadAdvice')),
              ToolCell(_t('refOverheadNote')),
            ],
            [
              ToolCell(_t('refWatermark')),
              ToolCell(_t('refWatermarkAdvice')),
              ToolCell(_t('refWatermarkNote')),
            ],
            [
              ToolCell(_t('refShard')),
              ToolCell(_t('refShardAdvice')),
              ToolCell(_t('refShardNote')),
            ],
            [
              ToolCell(_t('refBuffer')),
              ToolCell(_t('refBufferAdvice')),
              ToolCell(_t('refBufferNote')),
            ],
            [
              ToolCell(_t('refArchive')),
              ToolCell(_t('refArchiveAdvice')),
              ToolCell(_t('refArchiveNote')),
            ],
            [
              ToolCell(_t('refLogrotate')),
              ToolCell(_t('refLogrotateAdvice')),
              ToolCell(_t('refLogrotateNote')),
            ],
          ],
          flex: const [2, 3, 5],
        ),
      ],
    );
  }
}
