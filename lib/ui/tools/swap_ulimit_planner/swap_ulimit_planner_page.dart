import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_select.dart';
import 'swap_ulimit_planner.dart';
import 'swap_ulimit_planner_lang.dart';
import 'swap_ulimit_planner_strings.dart';

/// 「Swap / ulimit 规划器」。
class SwapUlimitPlannerPage extends StatefulWidget {
  const SwapUlimitPlannerPage({super.key});

  @override
  State<SwapUlimitPlannerPage> createState() => _SwapUlimitPlannerPageState();
}

class _SwapUlimitPlannerPageState extends State<SwapUlimitPlannerPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('swap_ulimit_planner');
  late final TextEditingController _ram = _draft.controller('ram', '16');
  late final TextEditingController _swappiness = _draft.controller(
    'swappiness',
    '10',
  );
  late final TextEditingController _customSwap = _draft.controller(
    'customSwap',
    '0',
  );
  late final TextEditingController _currentSwap = _draft.controller(
    'currentSwap',
    '0',
  );
  late final TextEditingController _swapPath = _draft.controller(
    'swapPath',
    '/swapfile',
  );
  late final TextEditingController _concurrency = _draft.controller(
    'concurrency',
    '10000',
  );
  late final TextEditingController _fdPerConn = _draft.controller(
    'fdPerConn',
    '2',
  );
  late final TextEditingController _fdRedundancy = _draft.controller(
    'fdRedundancy',
    '20',
  );
  late final TextEditingController _nprocTarget = _draft.controller(
    'nprocTarget',
    '4096',
  );
  late final TextEditingController _limitsTarget = _draft.controller(
    'limitsTarget',
    '*',
  );
  late SwapScenario _scenario =
      _draft.enumOf('scenario', SwapScenario.values) ?? SwapScenario.general;
  late SwapKind _swapKind =
      _draft.enumOf('swapKind', SwapKind.values) ?? SwapKind.swapfile;
  late bool _enableSwap = _draft.flag('enableSwap');
  late bool _hibernate = _draft.flag('hibernate');
  late bool _memlock = _draft.flag('memlock');
  late String _tab = _draft.text('tab') ?? 'swap';

  String _t(String key) => toolStr(kSwapUlimitPlannerStrings, key);
  String _tf(String key, List<Object?> args) =>
      toolStrF(kSwapUlimitPlannerStrings, key, args);

  double _num(TextEditingController c, {double fallback = 0}) {
    final v = double.tryParse(c.text.trim());
    return v ?? fallback;
  }

  @override
  void dispose() {
    for (final c in [
      _ram,
      _swappiness,
      _customSwap,
      _currentSwap,
      _swapPath,
      _concurrency,
      _fdPerConn,
      _fdRedundancy,
      _nprocTarget,
      _limitsTarget,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _applyPreset(SwapPreset p) {
    final i = p.input;
    setState(() {
      _ram.text = _trimNum(i.ramGb);
      _scenario = i.scenario;
      _swappiness.text = '${i.swappiness}';
      _customSwap.text = _trimNum(i.customSwapGb);
      _currentSwap.text = _trimNum(i.currentSwapGb);
      _swapKind = i.swapKind;
      _swapPath.text = i.swapPath;
      _enableSwap = i.enableSwap;
      _hibernate = i.hibernate;
      _concurrency.text = '${i.concurrency}';
      _fdPerConn.text = _trimNum(i.fdPerConn);
      _fdRedundancy.text = _trimNum(i.fdRedundancy);
      _nprocTarget.text = '${i.nprocTarget}';
      _limitsTarget.text = i.limitsTarget;
      _memlock = i.memlockUnlimited;
      _draft.set('ram', _ram.text);
      _draft.set('scenario', i.scenario.name);
      _draft.set('swappiness', _swappiness.text);
      _draft.set('customSwap', _customSwap.text);
      _draft.set('currentSwap', _currentSwap.text);
      _draft.set('swapKind', i.swapKind.name);
      _draft.set('swapPath', i.swapPath);
      _draft.set('enableSwap', i.enableSwap);
      _draft.set('hibernate', i.hibernate);
      _draft.set('concurrency', _concurrency.text);
      _draft.set('fdPerConn', _fdPerConn.text);
      _draft.set('fdRedundancy', _fdRedundancy.text);
      _draft.set('nprocTarget', _nprocTarget.text);
      _draft.set('limitsTarget', i.limitsTarget);
      _draft.set('memlock', i.memlockUnlimited);
    });
  }

  String _trimNum(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toString();

  String _scenarioLabel(SwapScenario s) => switch (s) {
    SwapScenario.general => _t('scenarioGeneral'),
    SwapScenario.database => _t('scenarioDatabase'),
    SwapScenario.redis => _t('scenarioRedis'),
    SwapScenario.k8s => _t('scenarioK8s'),
    SwapScenario.desktop => _t('scenarioDesktop'),
  };

  String _kindLabel(SwapKind k) => switch (k) {
    SwapKind.swapfile => _t('kindSwapfile'),
    SwapKind.partition => _t('kindPartition'),
    SwapKind.lvm => _t('kindLvm'),
  };

  Color _riskColor(SwapRiskLevel l) => switch (l) {
    SwapRiskLevel.high => AppColors.error,
    SwapRiskLevel.medium => AppColors.warning,
    SwapRiskLevel.low => AppColors.tertiary,
  };

  String _riskLabel(SwapRiskLevel l) => switch (l) {
    SwapRiskLevel.high => _t('riskHigh'),
    SwapRiskLevel.medium => _t('riskMedium'),
    SwapRiskLevel.low => _t('riskLow'),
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

  Widget _pair(String label, String value) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        '$label：',
        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
      ),
      Text(
        value,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
    ],
  );

  Widget _check(String label, bool value, ValueChanged<bool> onChanged) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Switch(value: value, onChanged: onChanged),
      Flexible(child: Text(label, style: const TextStyle(fontSize: 12.5))),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final inp = SwapUlimitInput(
      ramGb: _num(_ram),
      scenario: _scenario,
      swappiness: int.tryParse(_swappiness.text.trim()) ?? -1,
      customSwapGb: _num(_customSwap),
      currentSwapGb: _num(_currentSwap),
      swapKind: _swapKind,
      swapPath: _swapPath.text,
      enableSwap: _enableSwap,
      hibernate: _hibernate,
      concurrency: int.tryParse(_concurrency.text.trim()) ?? 0,
      fdPerConn: _num(_fdPerConn),
      fdRedundancy: _num(_fdRedundancy),
      nprocTarget: int.tryParse(_nprocTarget.text.trim()) ?? 0,
      limitsTarget: _limitsTarget.text,
      memlockUnlimited: _memlock,
    );
    final errors = validateSwapInput(inp);
    final plan = calcSwapPlan(inp);
    final risks = checkSwapRisks(inp, plan);
    final level = overallSwapRisk(risks);
    final activeContent = switch (_tab) {
      'sysctl' => buildSwapSysctl(inp, plan),
      'limits' => buildSwapLimits(inp, plan),
      'systemd' => buildSwapSystemd(inp, plan),
      'deploy' => buildSwapDeploySteps(inp, plan),
      _ => buildSwapScript(inp, plan),
    };
    final pathLabel = switch (_swapKind) {
      SwapKind.swapfile => _t('pathSwapfile'),
      SwapKind.partition => _t('pathPartition'),
      SwapKind.lvm => _t('pathLvm'),
    };
    final pathHint = switch (_swapKind) {
      SwapKind.swapfile => '/swapfile',
      SwapKind.partition => '/dev/sdb1',
      SwapKind.lvm => '/dev/vg0/swap_lv',
    };
    final title = toolText(kSwapUlimitPlannerLang).name;
    return ToolPage(
      title: title,
      icon: Icons.memory_rounded,
      children: [
        ToolHint(_t('desc')),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('presetTitle'),
          icon: Icons.auto_awesome_outlined,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in kSwapPresets)
                Tooltip(
                  message: _t(p.descKey),
                  child: OutlinedButton(
                    onPressed: () => _applyPreset(p),
                    child: Text(_t(p.labelKey)),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('memTitle'),
          icon: Icons.memory_outlined,
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 150,
                child: ToolNumberField(
                  label: _t('ram'),
                  controller: _ram,
                  onChanged: (v) {
                    _draft.set('ram', v);
                    setState(() {});
                  },
                ),
              ),
              SizedBox(
                width: 280,
                child: ToolSelect<SwapScenario>(
                  label: _t('scenario'),
                  value: _scenario,
                  items: SwapScenario.values,
                  labelOf: _scenarioLabel,
                  onChanged: (s) {
                    _draft.set('scenario', s.name);
                    final sw = recommendSwappiness(s);
                    _swappiness.text = '$sw';
                    _draft.set('swappiness', '$sw');
                    setState(() => _scenario = s);
                  },
                ),
              ),
              SizedBox(
                width: 180,
                child: ToolNumberField(
                  label: _t('swappiness'),
                  controller: _swappiness,
                  onChanged: (v) {
                    _draft.set('swappiness', v);
                    setState(() {});
                  },
                ),
              ),
              SizedBox(
                width: 200,
                child: ToolNumberField(
                  label: _t('customSwap'),
                  controller: _customSwap,
                  suffix: 'GB',
                  onChanged: (v) {
                    _draft.set('customSwap', v);
                    setState(() {});
                  },
                ),
              ),
              SizedBox(
                width: 200,
                child: ToolNumberField(
                  label: _t('currentSwap'),
                  controller: _currentSwap,
                  suffix: 'GB',
                  onChanged: (v) {
                    _draft.set('currentSwap', v);
                    setState(() {});
                  },
                ),
              ),
              SizedBox(
                width: 190,
                child: ToolSelect<SwapKind>(
                  label: _t('swapKind'),
                  value: _swapKind,
                  items: SwapKind.values,
                  labelOf: _kindLabel,
                  onChanged: (k) {
                    final path = switch (k) {
                      SwapKind.swapfile => '/swapfile',
                      SwapKind.partition => '/dev/sdb1',
                      SwapKind.lvm => '/dev/vg0/swap_lv',
                    };
                    _swapPath.text = path;
                    _draft.set('swapKind', k.name);
                    _draft.set('swapPath', path);
                    setState(() => _swapKind = k);
                  },
                ),
              ),
              SizedBox(
                width: 240,
                child: ToolTextField(
                  label: pathLabel,
                  controller: _swapPath,
                  hint: pathHint,
                  onChanged: (v) {
                    _draft.set('swapPath', v);
                    setState(() {});
                  },
                ),
              ),
              _check(_t('enableSwap'), _enableSwap, (v) {
                _draft.set('enableSwap', v);
                setState(() => _enableSwap = v);
              }),
              _check(_t('hibernate'), _hibernate, (v) {
                _draft.set('hibernate', v);
                setState(() => _hibernate = v);
              }),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('ulimitTitle'),
          icon: Icons.tune_rounded,
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 170,
                child: ToolNumberField(
                  label: _t('concurrency'),
                  controller: _concurrency,
                  onChanged: (v) {
                    _draft.set('concurrency', v);
                    setState(() {});
                  },
                ),
              ),
              SizedBox(
                width: 160,
                child: ToolNumberField(
                  label: _t('fdPerConn'),
                  controller: _fdPerConn,
                  onChanged: (v) {
                    _draft.set('fdPerConn', v);
                    setState(() {});
                  },
                ),
              ),
              SizedBox(
                width: 160,
                child: ToolNumberField(
                  label: _t('fdRedundancy'),
                  controller: _fdRedundancy,
                  suffix: '%',
                  onChanged: (v) {
                    _draft.set('fdRedundancy', v);
                    setState(() {});
                  },
                ),
              ),
              SizedBox(
                width: 180,
                child: ToolNumberField(
                  label: _t('nprocTarget'),
                  controller: _nprocTarget,
                  onChanged: (v) {
                    _draft.set('nprocTarget', v);
                    setState(() {});
                  },
                ),
              ),
              SizedBox(
                width: 240,
                child: ToolTextField(
                  label: _t('limitsTarget'),
                  controller: _limitsTarget,
                  hint: '*',
                  monospace: false,
                  onChanged: (v) {
                    _draft.set('limitsTarget', v);
                    setState(() {});
                  },
                ),
              ),
              _check(_t('memlock'), _memlock, (v) {
                _draft.set('memlock', v);
                setState(() => _memlock = v);
              }),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _pair(_t('recommendedSwap'), fmtGb(plan.recommendedSwapGb)),
                    _pair(_t('plannedSwap'), fmtGb(plan.plannedSwapGb)),
                    if (plan.plannedSwapGb > 0)
                      _pair(
                        _t('plannedSwap'),
                        _tf('swapMbFmt', ['${plan.swapMb}']),
                      ),
                    _pair(_t('hibernateNeed'), fmtGb(plan.hibernateNeedGb)),
                    _pair(
                      _t('currentStatus'),
                      '${plan.currentSwapConfigured ? fmtGb(inp.currentSwapGb) : _t('notFilled')} / '
                      '${inp.hibernate ? _tf('hibernateNeedYes', [fmtGb(plan.hibernateNeedGb)]) : _t('hibernateNeedNo')}',
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _pair(_t('nofileSoft'), swapFmtInt(plan.nofileSoft)),
                    _pair(_t('nofileHard'), swapFmtInt(plan.nofileHard)),
                    _pair(_t('nprocSoft'), swapFmtInt(plan.nprocSoft)),
                    _pair(_t('nprocHard'), swapFmtInt(plan.nprocHard)),
                    _pair(_t('fsNrOpen'), swapFmtInt(plan.fsNrOpen)),
                    _pair(_t('fsFileMax'), swapFmtInt(plan.fsFileMax)),
                    _pair(_t('fdEstimate'), swapFmtInt(plan.fdTotal.ceil())),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      _t('riskTitle'),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _badge(_riskLabel(level), _riskColor(level)),
                  ],
                ),
                const SizedBox(height: 8),
                if (risks.isEmpty)
                  ToolHint(_t('noRisk'))
                else
                  for (final r in risks)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _badge(_riskLabel(r.level), _riskColor(r.level)),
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
                const SizedBox(height: 8),
                ToolHint(
                  plan.plannedSwapGb > 0
                      ? _tf('swapSummaryOn', [
                          fmtGb(plan.plannedSwapGb),
                          '${inp.swappiness}',
                        ])
                      : _tf('swapSummaryOff', ['${inp.swappiness}']),
                ),
                const SizedBox(height: 6),
                ToolHint(
                  _tf('ulimitSummary', [
                    swapFmtInt(plan.nofileSoft),
                    swapFmtInt(plan.nofileHard),
                    swapFmtInt(plan.nprocSoft),
                    swapFmtInt(plan.nprocHard),
                  ]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('configTitle'),
            icon: Icons.code_rounded,
            trailing: TextButton.icon(
              onPressed: () =>
                  copyToolText(context, activeContent, _t('copied')),
              icon: const Icon(Icons.copy_rounded, size: 15),
              label: Text(_t('copy')),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<String>(
                    segments: [
                      ButtonSegment(value: 'swap', label: Text(_t('tabSwap'))),
                      ButtonSegment(
                        value: 'sysctl',
                        label: Text(_t('tabSysctl')),
                      ),
                      ButtonSegment(
                        value: 'limits',
                        label: Text(_t('tabLimits')),
                      ),
                      ButtonSegment(
                        value: 'systemd',
                        label: Text(_t('tabSystemd')),
                      ),
                      ButtonSegment(
                        value: 'deploy',
                        label: Text(_t('tabDeploy')),
                      ),
                    ],
                    selected: {_tab},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) {
                      _draft.set('tab', s.first);
                      setState(() => _tab = s.first);
                    },
                  ),
                ),
                const SizedBox(height: 10),
                _codeBlock(activeContent),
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
