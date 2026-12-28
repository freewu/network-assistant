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
import 'k8s_resource_calc.dart';
import 'k8s_resource_calc_lang.dart';
import 'k8s_resource_calc_strings.dart';

/// 「K8s 节点与 Pod 资源规划计算器」。
class K8sResourceCalcPage extends StatefulWidget {
  const K8sResourceCalcPage({super.key});

  @override
  State<K8sResourceCalcPage> createState() => _K8sResourceCalcPageState();
}

class _K8sResourceCalcPageState extends State<K8sResourceCalcPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('k8s_resource_calc');

  late final TextEditingController _nodes = _field('nodes', 3);
  late final TextEditingController _nodeCpu = _field('nodeCpu', 16);
  late final TextEditingController _nodeMem = _field('nodeMem', 64);
  late final TextEditingController _maxPods = _field('maxPods', 110);
  late final TextEditingController _cpuReservePct = _field('cpuReservePct', 10);
  late final TextEditingController _memReservePct = _field('memReservePct', 20);
  late final TextEditingController _dsCpu = _field('dsCpu', 0.5);
  late final TextEditingController _dsMem = _field('dsMem', 1);
  late final TextEditingController _reqCpu = _field('reqCpu', 0.5);
  late final TextEditingController _reqMem = _field('reqMem', 1);
  late final TextEditingController _limCpu = _field('limCpu', 1);
  late final TextEditingController _limMem = _field('limMem', 2);
  late final TextEditingController _targetPods = _field('targetPods', 30);
  late final TextEditingController _redundancy = _field('redundancy', 1);

  final List<TextEditingController> _all = [];

  TextEditingController _field(String key, double fallback) {
    final c = _draft.controller(key, _fmtNum(fallback));
    _all.add(c);
    return c;
  }

  String _t(String key) => toolStr(kK8sResourceCalcStrings, key);

  String _tf(String key, List<Object?> args) =>
      toolStrF(kK8sResourceCalcStrings, key, args);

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

  K8sInput get _inp => K8sInput(
    nodes: _val(_nodes),
    nodeCpu: _val(_nodeCpu),
    nodeMem: _val(_nodeMem),
    maxPods: _val(_maxPods),
    cpuReservePct: _val(_cpuReservePct),
    memReservePct: _val(_memReservePct),
    dsCpu: _val(_dsCpu),
    dsMem: _val(_dsMem),
    reqCpu: _val(_reqCpu),
    reqMem: _val(_reqMem),
    limCpu: _val(_limCpu),
    limMem: _val(_limMem),
    targetPods: _val(_targetPods),
    redundancy: _val(_redundancy),
  );

  void _applyPreset(K8sPreset p) {
    final v = p.input;
    final values = <TextEditingController, double>{
      _nodes: v.nodes,
      _nodeCpu: v.nodeCpu,
      _nodeMem: v.nodeMem,
      _maxPods: v.maxPods,
      _cpuReservePct: v.cpuReservePct,
      _memReservePct: v.memReservePct,
      _dsCpu: v.dsCpu,
      _dsMem: v.dsMem,
      _reqCpu: v.reqCpu,
      _reqMem: v.reqMem,
      _limCpu: v.limCpu,
      _limMem: v.limMem,
      _targetPods: v.targetPods,
      _redundancy: v.redundancy,
    };
    final keys = <String>[
      'nodes',
      'nodeCpu',
      'nodeMem',
      'maxPods',
      'cpuReservePct',
      'memReservePct',
      'dsCpu',
      'dsMem',
      'reqCpu',
      'reqMem',
      'limCpu',
      'limMem',
      'targetPods',
      'redundancy',
    ];
    var i = 0;
    for (final e in values.entries) {
      final s = _fmtNum(e.value);
      e.key.text = s;
      _draft.set(keys[i], s);
      i++;
    }
    setState(() {});
  }

  String _trim(double n, [int digits = 2]) {
    if (!n.isFinite) return _t('dash');
    final s = n.toStringAsFixed(digits);
    if (!s.contains('.')) return s;
    return s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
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

  String _bnKey(K8sBottleneck b) => switch (b) {
    K8sBottleneck.cpu => 'bnCpu',
    K8sBottleneck.mem => 'bnMem',
    K8sBottleneck.maxPods => 'bnMaxPods',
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
    double width = 220,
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

  @override
  Widget build(BuildContext context) {
    final inp = _inp;
    final errors = validateK8s(inp);
    final r = calcK8s(inp);
    final risks = checkK8sRisks(inp, r);
    final level = overallK8sRisk(risks);
    final yaml = buildDeploymentYaml(inp, r.qos);
    final bn = _t(_bnKey(r.bottleneck));

    return ToolPage(
      title: toolText(kK8sResourceCalcLang).name,
      icon: Icons.memory_rounded,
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
              for (final p in kK8sPresets)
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
          title: _t('nodeSpecTitle'),
          icon: Icons.dns_outlined,
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _numField(_t('nodeCount'), _nodes, width: 180),
              _numField(_t('nodeCpu'), _nodeCpu, width: 180),
              _numField(_t('nodeMem'), _nodeMem, width: 180),
              _numField(_t('maxPods'), _maxPods, width: 230),
              _numField(_t('cpuReserve'), _cpuReservePct, suffix: '%'),
              _numField(_t('memReserve'), _memReservePct, suffix: '%'),
              _numField(
                _t('dsCpu'),
                _dsCpu,
                width: 250,
                suffix: _t('unitCpuShort'),
              ),
              _numField(_t('dsMem'), _dsMem, width: 250),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('podSpecTitle'),
          icon: Icons.widgets_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _numField(_t('reqCpu'), _reqCpu, width: 200),
                  _numField(_t('reqMem'), _reqMem, width: 200),
                  _numField(_t('limCpu'), _limCpu, width: 200),
                  _numField(_t('limMem'), _limMem, width: 200),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _tf('oversellSummary', [
                  r.cpuOversell > 0 ? _trim(r.cpuOversell) : _t('dash'),
                  r.memOversell > 0 ? _trim(r.memOversell) : _t('dash'),
                ]),
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('workloadTitle'),
          icon: Icons.tune_rounded,
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _numField(_t('targetPods'), _targetPods, width: 240),
              _numField(_t('redundancy'), _redundancy, width: 240),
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
            title: _t('bigTitle'),
            icon: Icons.speed_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '${r.podsPerNode}',
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _t('unitPod'),
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    _badge(_tf('bottleneck', [bn]), AppColors.primary),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _tf('capacitySummary', [
                    _trim(inp.nodes),
                    _trim(r.capacity),
                    _trim(inp.targetPods),
                  ]),
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ToolResultList(
            title: _t('estimateTitle'),
            icon: Icons.insights_outlined,
            values: [
              ToolValue(
                _t('usableCpu'),
                _tf('unitCoresFmt', [_trim(r.usableCpuPerNode, 1)]),
              ),
              ToolValue(
                _t('usableMem'),
                _tf('unitGibFmt', [_trim(r.usableMemPerNode, 1)]),
              ),
              ToolValue(
                _t('minNodes'),
                _tf('unitNodesFmt', [_trim(r.minNodes)]),
              ),
              ToolValue(
                _tf('recLabel', [_trim(inp.redundancy)]),
                _tf('unitNodesFmt', [_trim(r.recommendedNodes)]),
              ),
              ToolValue(
                _t('totalReq'),
                _tf('pairFmt', [_trim(r.totalReqCpu), _trim(r.totalReqMem)]),
              ),
              ToolValue(
                _t('totalLim'),
                _tf('pairFmt', [_trim(r.totalLimCpu), _trim(r.totalLimMem)]),
              ),
              ToolValue(
                _t('oversellLabel'),
                _tf('oversellPair', [
                  r.cpuOversell > 0 ? _trim(r.cpuOversell) : _t('dash'),
                  r.memOversell > 0 ? _trim(r.memOversell) : _t('dash'),
                ]),
              ),
              ToolValue(_t('qosLabel'), r.qos.label),
            ],
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('breakdownTitle'),
            icon: Icons.account_tree_outlined,
            child: Text(
              _tf('breakdown', [
                _trim(inp.nodeCpu),
                _trim(inp.cpuReservePct),
                _trim(inp.dsCpu),
                _trim(r.usableCpuPerNode, 1),
                r.podsByCpu,
                _trim(inp.nodeMem),
                _trim(inp.memReservePct),
                _trim(inp.dsMem),
                _trim(r.usableMemPerNode, 1),
                r.podsByMem,
                _trim(inp.maxPods),
                r.podsPerNode,
                bn,
              ]),
              style: const TextStyle(fontSize: 12.5, height: 1.55),
            ),
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('clusterTitle'),
            icon: Icons.hub_outlined,
            child: Text(
              _tf('clusterSummary', [
                _trim(inp.nodes),
                _trim(r.clusterCpu, 1),
                _trim(r.clusterMem, 1),
                _trim(inp.targetPods),
                _trim(r.totalReqCpu),
                _trim(roundTo(r.cpuUtilPct, 1), 1),
                _trim(r.totalReqMem),
                _trim(roundTo(r.memUtilPct, 1), 1),
                _trim(roundTo(r.slotUtilPct, 1), 1),
                _trim(r.minNodes),
                _trim(inp.redundancy),
                _trim(r.recommendedNodes),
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
            title: _t('yamlTitle'),
            icon: Icons.description_outlined,
            trailing: TextButton.icon(
              onPressed: () => copyToolText(context, yaml, _t('copied')),
              icon: const Icon(Icons.copy_rounded, size: 15),
              label: Text(_t('copyYaml')),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _t('yamlNote'),
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                SelectableText(
                  yaml,
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.45,
                    color: AppColors.textPrimary,
                  ),
                ),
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
              ToolCell(_t('refReserve')),
              ToolCell(_t('refReserveAdvice')),
              ToolCell(_t('refReserveNote')),
            ],
            [
              ToolCell(_t('refReqLim')),
              ToolCell(_t('refReqLimAdvice')),
              ToolCell(_t('refReqLimNote')),
            ],
            [
              ToolCell(_t('refMemOver')),
              ToolCell(_t('refMemOverAdvice')),
              ToolCell(_t('refMemOverNote')),
            ],
            [
              ToolCell(_t('refCpuOver')),
              ToolCell(_t('refCpuOverAdvice')),
              ToolCell(_t('refCpuOverNote')),
            ],
            [
              ToolCell(_t('refMaxPods')),
              ToolCell(_t('refMaxPodsAdvice')),
              ToolCell(_t('refMaxPodsNote')),
            ],
            [
              ToolCell(_t('refQos')),
              ToolCell(_t('refQosAdvice')),
              ToolCell(_t('refQosNote')),
            ],
            [
              ToolCell(_t('refRedundancy')),
              ToolCell(_t('refRedundancyAdvice')),
              ToolCell(_t('refRedundancyNote')),
            ],
          ],
          flex: const [2, 3, 5],
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('calcNotesTitle'),
          icon: Icons.notes_rounded,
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
