import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'server_concurrency_calc.dart';
import 'server_concurrency_calc_lang.dart';
import 'server_concurrency_calc_strings.dart';

enum _CapTab { nginx, tomcat, benchmark }

/// 「服务器并发与带宽估算器」。
class ServerConcurrencyCalcPage extends StatefulWidget {
  const ServerConcurrencyCalcPage({super.key});

  @override
  State<ServerConcurrencyCalcPage> createState() =>
      _ServerConcurrencyCalcPageState();
}

class _ServerConcurrencyCalcPageState extends State<ServerConcurrencyCalcPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('server_concurrency_calc');
  final CapacityInput _def = kDefaultCapacityInput;

  late final TextEditingController _dailyPv = _draft.controller(
    'dailyPv',
    _f(_def.dailyPv),
  );
  late final TextEditingController _peakFactor = _draft.controller(
    'peakFactor',
    _f(_def.peakFactor),
  );
  late final TextEditingController _respTime = _draft.controller(
    'responseTimeMs',
    _f(_def.responseTimeMs),
  );
  late final TextEditingController _respSize = _draft.controller(
    'responseSizeKb',
    _f(_def.responseSizeKb),
  );
  late final TextEditingController _reqBody = _draft.controller(
    'requestBodyKb',
    _f(_def.requestBodyKb),
  );
  late final TextEditingController _kaTimeout = _draft.controller(
    'keepAliveTimeoutSec',
    _f(_def.keepAliveTimeoutSec),
  );
  late final TextEditingController _reqPerConn = _draft.controller(
    'requestsPerConnection',
    _f(_def.requestsPerConnection),
  );
  late final TextEditingController _margin = _draft.controller(
    'safetyMarginPct',
    _f(_def.safetyMarginPct),
  );
  late final TextEditingController _maxConn = _draft.controller(
    'instanceMaxConnections',
    _f(_def.instanceMaxConnections),
  );
  late final TextEditingController _nic = _draft.controller(
    'nicBandwidthMbps',
    _f(_def.nicBandwidthMbps),
  );
  late final TextEditingController _util = _draft.controller(
    'targetUtilizationPct',
    _f(_def.targetUtilizationPct),
  );
  late final TextEditingController _cores = _draft.controller(
    'cpuCores',
    _f(_def.cpuCores),
  );

  late bool _keepAlive = _draft.flag('keepAlive', fallback: _def.keepAlive);
  late bool _ha = _draft.flag(
    'highAvailability',
    fallback: _def.highAvailability,
  );
  late _CapTab _tab = _draft.enumOf('tab', _CapTab.values) ?? _CapTab.nginx;

  static String _f(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : '$v';

  String _t(String key) => toolStr(kServerConcurrencyCalcStrings, key);
  String _tf(String key, List<Object?> args) =>
      toolStrF(kServerConcurrencyCalcStrings, key, args);

  @override
  void dispose() {
    for (final c in [
      _dailyPv,
      _peakFactor,
      _respTime,
      _respSize,
      _reqBody,
      _kaTimeout,
      _reqPerConn,
      _margin,
      _maxConn,
      _nic,
      _util,
      _cores,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  double _n(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  CapacityInput get _inp => CapacityInput(
    dailyPv: _n(_dailyPv),
    peakFactor: _n(_peakFactor),
    responseTimeMs: _n(_respTime),
    responseSizeKb: _n(_respSize),
    requestBodyKb: _n(_reqBody),
    keepAlive: _keepAlive,
    keepAliveTimeoutSec: _n(_kaTimeout),
    requestsPerConnection: _n(_reqPerConn),
    safetyMarginPct: _n(_margin),
    instanceMaxConnections: _n(_maxConn),
    nicBandwidthMbps: _n(_nic),
    targetUtilizationPct: _n(_util),
    cpuCores: _n(_cores),
    highAvailability: _ha,
  );

  void _apply(CapacityPreset p) {
    final v = p.patch;
    _dailyPv.text = _f(v.dailyPv);
    _peakFactor.text = _f(v.peakFactor);
    _respTime.text = _f(v.responseTimeMs);
    _respSize.text = _f(v.responseSizeKb);
    _reqBody.text = _f(v.requestBodyKb);
    _kaTimeout.text = _f(v.keepAliveTimeoutSec);
    _reqPerConn.text = _f(v.requestsPerConnection);
    _margin.text = _f(v.safetyMarginPct);
    _maxConn.text = _f(v.instanceMaxConnections);
    _nic.text = _f(v.nicBandwidthMbps);
    _util.text = _f(v.targetUtilizationPct);
    _cores.text = _f(v.cpuCores);
    _keepAlive = v.keepAlive;
    _ha = v.highAvailability;
    _draft.setFlag('keepAlive', _keepAlive);
    _draft.setFlag('highAvailability', _ha);
    setState(() {});
  }

  Color _levelColor(CapacityRiskLevel l) => switch (l) {
    CapacityRiskLevel.high => AppColors.error,
    CapacityRiskLevel.medium => AppColors.warning,
    CapacityRiskLevel.low => AppColors.tertiary,
  };

  String _levelKey(CapacityRiskLevel l) => switch (l) {
    CapacityRiskLevel.high => 'riskHigh',
    CapacityRiskLevel.medium => 'riskMedium',
    CapacityRiskLevel.low => 'riskLow',
  };

  Widget _field(String label, TextEditingController c, {double w = 190}) =>
      SizedBox(
        width: w,
        child: ToolNumberField(
          label: label,
          controller: c,
          onChanged: (_) => setState(() {}),
        ),
      );

  Widget _metric(String title, String value, [String? sub]) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: AppColors.surfaceHigher.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        if (sub != null)
          Text(
            sub,
            style: TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
          ),
      ],
    ),
  );

  Widget _meter(String title, double pct, String desc) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('$title  $desc', style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct.clamp(0, 100).toDouble() / 100,
            minHeight: 6,
            backgroundColor: AppColors.outline.withValues(alpha: 0.4),
            color: pct > 80 ? AppColors.error : AppColors.primary,
          ),
        ),
      ],
    ),
  );

  Widget _checkRow(String label, bool value, ValueChanged<bool> onChanged) =>
      InkWell(
        onTap: () {
          onChanged(!value);
          setState(() {});
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(
              value: value,
              onChanged: (v) {
                onChanged(v ?? false);
                setState(() {});
              },
            ),
            Flexible(
              child: Text(label, style: const TextStyle(fontSize: 12.5)),
            ),
          ],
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
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final inp = _inp;
    final errors = validateCapacity(inp);
    final r = calculateCapacity(inp);
    final risks = checkCapacityRisks(inp, r);
    final nginx = buildCapacityNginxConfig(inp, r);
    final tomcat = buildCapacityTomcatConfig(inp, r);
    final bench = buildCapacityBenchmarkCommands(inp, r);
    final bottleneckText = _t(capacityBottleneckKey(r.bottleneck));
    final summary = buildCapacitySummary(inp, r, bottleneckText);
    final activeConfig = switch (_tab) {
      _CapTab.nginx => nginx,
      _CapTab.tomcat => tomcat,
      _CapTab.benchmark => bench,
    };

    return ToolPage(
      title: toolText(kServerConcurrencyCalcLang).name,
      icon: Icons.speed_rounded,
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
              for (final p in kCapacityPresets)
                OutlinedButton(
                  onPressed: () => _apply(p),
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
          title: _t('trafficTitle'),
          icon: Icons.traffic_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _field(_t('dailyPv'), _dailyPv, w: 200),
                  _field(_t('peakFactor'), _peakFactor, w: 220),
                  _field(_t('responseTimeMs'), _respTime),
                  _field(_t('responseSizeKb'), _respSize),
                  _field(_t('requestBodyKb'), _reqBody),
                ],
              ),
              const SizedBox(height: 6),
              _checkRow(_t('keepAlive'), _keepAlive, (v) {
                _keepAlive = v;
                _draft.setFlag('keepAlive', v);
              }),
              if (_keepAlive)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _field(_t('keepAliveTimeout'), _kaTimeout, w: 220),
                    _field(_t('reqPerConn'), _reqPerConn, w: 200),
                  ],
                ),
              const SizedBox(height: 8),
              ToolHint(_t('trafficHint')),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('capacityTitle'),
          icon: Icons.dns_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _field(_t('safetyMargin'), _margin, w: 150),
                  _field(_t('maxConn'), _maxConn, w: 220),
                  _field(_t('nicBw'), _nic, w: 190),
                  _field(_t('targetUtil'), _util, w: 180),
                  _field(_t('cpuCores'), _cores, w: 240),
                ],
              ),
              const SizedBox(height: 6),
              _checkRow(_t('haToggle'), _ha, (v) {
                _ha = v;
                _draft.setFlag('highAvailability', v);
              }),
              const SizedBox(height: 8),
              ToolHint(_t('capacityHint')),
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
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _metric(
                      _t('peakQps'),
                      capFmtNum(r.peakQps),
                      _tf('avgQpsFmt', [capFmtNum(r.avgQps)]),
                    ),
                    _metric(
                      _t('activeConc'),
                      capFmtNum(r.activeConcurrency),
                      _tf('respTimeFmt', [
                        capFmtNum(inp.responseTimeMs, digits: 0),
                      ]),
                    ),
                    _metric(
                      _t('peakTotalConn'),
                      capFmtInt(r.totalConnections),
                      _tf('idleKaFmt', [capFmtInt(r.idleConnections)]),
                    ),
                    _metric(
                      _t('peakBw'),
                      '${capFmtNum(r.totalMbps)} Mbps',
                      _tf('outInFmt', [
                        capFmtNum(r.outboundMbps),
                        capFmtNum(r.inboundMbps),
                      ]),
                    ),
                    _metric(
                      _t('servers'),
                      '${r.servers} ${_t('serverUnit')}',
                      _tf('minServersFmt', [r.minServers, bottleneckText]),
                    ),
                    _metric(
                      _t('perServer'),
                      '${capFmtInt(r.perServerConnections)} / ${capFmtNum(r.perServerMbps)} Mbps',
                      _tf('perServerQpsFmt', [capFmtNum(r.perServerPeakQps)]),
                    ),
                    _metric(
                      _t('maxQpsPerInstance'),
                      capFmtInt(r.maxQpsPerInstance),
                      _tf('maxQpsSub', [
                        capFmtInt(inp.instanceMaxConnections),
                        capFmtNum(inp.responseTimeMs, digits: 0),
                      ]),
                    ),
                    _metric(
                      _t('monthlyTraffic'),
                      '${capFmtNum(r.monthlyTotalTb, digits: 2)} TB',
                      _tf('outInTbFmt', [
                        capFmtNum(r.monthlyOutTb, digits: 2),
                        capFmtNum(r.monthlyInTb, digits: 2),
                      ]),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _t('utilizationTitle'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                _meter(
                  _t('connUtil'),
                  r.connUtilPct,
                  '${capFmtInt(r.perServerConnections)} / ${capFmtInt(inp.instanceMaxConnections)}（${capFmtNum(r.connUtilPct)}%）',
                ),
                _meter(
                  _t('bwUtil'),
                  r.bwUtilPct,
                  '${capFmtNum(r.perServerMbps)} / ${capFmtInt(inp.nicBandwidthMbps)} Mbps（${capFmtNum(r.bwUtilPct)}%，${_tf('targetMaxFmt', [capFmtNum(inp.targetUtilizationPct, digits: 0)])}）',
                ),
                const SizedBox(height: 10),
                Text(
                  _tf('dailySummaryFmt', [
                    capFmtNum(r.dailyTotalGb),
                    capFmtNum(inp.safetyMarginPct, digits: 0),
                    capFmtNum(r.plannedConnections, digits: 0),
                    capFmtNum(r.plannedMbps),
                  ]),
                  style: const TextStyle(fontSize: 12, height: 1.5),
                ),
                const SizedBox(height: 10),
                ToolResultList(
                  title: _t('processTitle'),
                  values: [
                    ToolValue(
                      _t('avgPeakQps'),
                      '${capFmtNum(r.avgQps, digits: 2)} / ${capFmtNum(r.peakQps, digits: 2)}',
                    ),
                    ToolValue(
                      _t('activeFormula'),
                      '${capFmtNum(r.peakQps, digits: 2)} × ${capFmtNum(inp.responseTimeMs / 1000, digits: 2)} s = ${capFmtNum(r.activeConcurrency, digits: 2)}',
                    ),
                    ToolValue(
                      _t('connBwNeed'),
                      _tf('serversFmt', [r.connServers, r.bwServers]),
                    ),
                    ToolValue(
                      _t('effectiveBw'),
                      '${capFmtNum(r.effectiveBandwidthMbps)} Mbps',
                    ),
                    ToolValue(
                      _t('haAtLeast2'),
                      inp.highAvailability ? _t('yes') : _t('no'),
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
            child: risks.isEmpty
                ? Text(
                    _t('noRisk'),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final x in risks)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _levelColor(
                                    x.level,
                                  ).withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  _t(_levelKey(x.level)),
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: _levelColor(x.level),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _tf(x.key, x.args),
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
                    for (final t in _CapTab.values)
                      ChoiceChip(
                        label: Text(
                          _t(switch (t) {
                            _CapTab.nginx => 'tabNginx',
                            _CapTab.tomcat => 'tabTomcat',
                            _CapTab.benchmark => 'tabBenchmark',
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
                const SizedBox(height: 8),
                ToolHint(_t('configWarn'), tone: ToolHintTone.warning),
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
              for (var i = 1; i <= 8; i++)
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
