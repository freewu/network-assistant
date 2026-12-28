import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_select.dart';
import 'firewall_generator.dart';
import 'firewall_generator_lang.dart';
import 'firewall_generator_strings.dart';

/// 「防火墙规则生成器」。
class FirewallGeneratorPage extends StatefulWidget {
  const FirewallGeneratorPage({super.key});

  @override
  State<FirewallGeneratorPage> createState() => _FirewallGeneratorPageState();
}

class _RuleControllers {
  _RuleControllers(AllowRule r)
    : port = TextEditingController(text: r.port),
      source = TextEditingController(text: r.source),
      note = TextEditingController(text: r.note);

  final TextEditingController port;
  final TextEditingController source;
  final TextEditingController note;

  void dispose() {
    port.dispose();
    source.dispose();
    note.dispose();
  }
}

class _FirewallGeneratorPageState extends State<FirewallGeneratorPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('firewall_generator');

  late final TextEditingController _sshPort = _draft.controller(
    'sshPort',
    kDefaultFwConfig.sshPort,
  );
  late final TextEditingController _rate = _draft.controller(
    'sshRatePerMinute',
    _fmtNum(kDefaultFwConfig.sshRatePerMinute),
  );

  late FirewallBackend _backend =
      _draft.enumOf('backend', FirewallBackend.values) ??
      kDefaultFwConfig.backend;
  late DefaultPolicy _policy =
      _draft.enumOf('policy', DefaultPolicy.values) ??
      kDefaultFwConfig.defaultPolicy;
  late bool _sshRateLimit = _draft.flag(
    'sshRateLimit',
    fallback: kDefaultFwConfig.sshRateLimit,
  );
  late bool _allowIcmp = _draft.flag(
    'allowIcmp',
    fallback: kDefaultFwConfig.allowIcmp,
  );
  late bool _logDropped = _draft.flag(
    'logDropped',
    fallback: kDefaultFwConfig.logDropped,
  );
  late bool _loopback = _draft.flag(
    'loopback',
    fallback: kDefaultFwConfig.loopback,
  );
  late bool _established = _draft.flag(
    'established',
    fallback: kDefaultFwConfig.established,
  );

  late List<AllowRule> _rules;
  final Map<String, _RuleControllers> _ctrls = {};

  String _t(String key) => toolStr(kFirewallGeneratorStrings, key);

  String _tf(String key, List<Object?> args) =>
      toolStrF(kFirewallGeneratorStrings, key, args);

  static String _fmtNum(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : '$v';

  double _rateValue() => double.tryParse(_rate.text.trim()) ?? 0;

  @override
  void initState() {
    super.initState();
    _rules = _loadRules();
    _ctrls.addAll({for (final r in _rules) r.id: _RuleControllers(r)});
  }

  List<AllowRule> _loadRules() {
    final raw = _draft.text('rules');
    if (raw == null || raw.isEmpty) return [...kDefaultFwConfig.rules];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        final list = decoded
            .map(AllowRule.fromJson)
            .whereType<AllowRule>()
            .toList();
        return list;
      }
    } catch (_) {
      // 忽略损坏的草稿，回落默认规则
    }
    return [...kDefaultFwConfig.rules];
  }

  @override
  void dispose() {
    _sshPort.dispose();
    _rate.dispose();
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _saveRules() {
    _draft.set('rules', jsonEncode(_rules.map((r) => r.toJson()).toList()));
  }

  void _replaceRules(List<AllowRule> next) {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    _ctrls.clear();
    for (final r in next) {
      _ctrls[r.id] = _RuleControllers(r);
    }
    setState(() => _rules = next);
    _saveRules();
  }

  void _patchRule(String id, AllowRule Function(AllowRule r) patch) {
    final next = _rules.map((r) => r.id == id ? patch(r) : r).toList();
    setState(() => _rules = next);
    _saveRules();
  }

  void _addRule() {
    var id = nextRuleId();
    while (_rules.any((r) => r.id == id)) {
      id = nextRuleId();
    }
    final next = [..._rules, AllowRule(id: id)];
    _ctrls[id] = _RuleControllers(AllowRule(id: id));
    setState(() => _rules = next);
    _saveRules();
  }

  void _removeRule(String id) {
    _ctrls.remove(id)?.dispose();
    final next = _rules.where((r) => r.id != id).toList();
    setState(() => _rules = next);
    _saveRules();
  }

  void _applyPreset(FirewallPreset p) {
    final c = p.config;
    _sshPort.text = c.sshPort;
    _rate.text = _fmtNum(c.sshRatePerMinute);
    _draft.set('sshPort', c.sshPort);
    _draft.set('sshRatePerMinute', _fmtNum(c.sshRatePerMinute));
    _draft.setEnum('policy', c.defaultPolicy);
    _draft.setFlag('sshRateLimit', c.sshRateLimit);
    _draft.setFlag('allowIcmp', c.allowIcmp);
    _draft.setFlag('logDropped', c.logDropped);
    _draft.setFlag('loopback', c.loopback);
    _draft.setFlag('established', c.established);
    setState(() {
      _policy = c.defaultPolicy;
      _sshRateLimit = c.sshRateLimit;
      _allowIcmp = c.allowIcmp;
      _logDropped = c.logDropped;
      _loopback = c.loopback;
      _established = c.established;
    });
    _replaceRules([...c.rules]);
  }

  FirewallConfig get _cfg => FirewallConfig(
    backend: _backend,
    defaultPolicy: _policy,
    sshPort: _sshPort.text,
    sshRateLimit: _sshRateLimit,
    sshRatePerMinute: _rateValue(),
    allowIcmp: _allowIcmp,
    logDropped: _logDropped,
    loopback: _loopback,
    established: _established,
    rules: _rules,
  );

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

  Widget _switchRow(String label, bool value, ValueChanged<bool> onChanged) =>
      CheckboxListTile(
        value: value,
        onChanged: (v) => onChanged(v ?? false),
        title: Text(label, style: const TextStyle(fontSize: 12.5)),
        dense: true,
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        visualDensity: VisualDensity.compact,
      );

  Widget _ruleEditor(int index, AllowRule r) {
    final c = _ctrls[r.id]!;
    final portDisabled =
        r.protocol == RuleProtocol.icmp || r.protocol == RuleProtocol.all;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                '#${index + 1}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _removeRule(r.id),
                icon: const Icon(Icons.delete_outline_rounded, size: 16),
                label: Text(_t('delete')),
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SizedBox(
                width: 210,
                child: ToolTextField(
                  label: _t('portRange'),
                  controller: c.port,
                  hint: _t('portPlaceholder'),
                  enabled: !portDisabled,
                  onChanged: (v) =>
                      _patchRule(r.id, (x) => x.copyWith(port: v)),
                ),
              ),
              SizedBox(
                width: 160,
                child: ToolSelect<RuleProtocol>(
                  label: _t('protocol'),
                  value: r.protocol,
                  items: RuleProtocol.values,
                  labelOf: (p) => _t(p.labelKey),
                  onChanged: (v) =>
                      _patchRule(r.id, (x) => x.copyWith(protocol: v)),
                ),
              ),
              SizedBox(
                width: 210,
                child: ToolTextField(
                  label: _t('source'),
                  controller: c.source,
                  hint: '0.0.0.0/0',
                  onChanged: (v) =>
                      _patchRule(r.id, (x) => x.copyWith(source: v)),
                ),
              ),
              SizedBox(
                width: 240,
                child: ToolTextField(
                  label: _t('noteLabel'),
                  controller: c.note,
                  hint: _t('notePlaceholder'),
                  onChanged: (v) =>
                      _patchRule(r.id, (x) => x.copyWith(note: v)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cfg = _cfg;
    final errors = validateFirewall(cfg);
    final risks = checkFirewallRisks(cfg);
    final script = buildFirewallScript(cfg);
    final persistence = buildPersistenceCommands(cfg.backend);
    final level = overallFirewallRisk(risks);

    return ToolPage(
      title: toolText(kFirewallGeneratorLang).name,
      icon: Icons.local_fire_department_outlined,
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
              for (final p in kFirewallPresets)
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
          title: _t('backendTitle'),
          icon: Icons.shield_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _t('firewallBackend'),
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 5),
                      SegmentedButton<FirewallBackend>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: FirewallBackend.iptables,
                            label: Text('iptables'),
                          ),
                          ButtonSegment(
                            value: FirewallBackend.nftables,
                            label: Text('nftables'),
                          ),
                        ],
                        selected: {_backend},
                        onSelectionChanged: (s) {
                          if (s.isEmpty) return;
                          _draft.setEnum('backend', s.first);
                          setState(() => _backend = s.first);
                        },
                      ),
                    ],
                  ),
                  SizedBox(
                    width: 230,
                    child: ToolSelect<DefaultPolicy>(
                      label: _t('defaultPolicy'),
                      value: _policy,
                      items: DefaultPolicy.values,
                      labelOf: (p) => _t(
                        p == DefaultPolicy.drop ? 'policyDrop' : 'policyAccept',
                      ),
                      onChanged: (v) {
                        _draft.setEnum('policy', v);
                        setState(() => _policy = v);
                      },
                    ),
                  ),
                  SizedBox(
                    width: 120,
                    child: ToolTextField(
                      label: _t('sshPort'),
                      controller: _sshPort,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: _switchRow(
                      _t('sshRateLabel'),
                      _sshRateLimit,
                      (v) => setState(() {
                        _sshRateLimit = v;
                        _draft.setFlag('sshRateLimit', v);
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Opacity(
                    opacity: _sshRateLimit ? 1 : 0.45,
                    child: IgnorePointer(
                      ignoring: !_sshRateLimit,
                      child: SizedBox(
                        width: 130,
                        child: ToolNumberField(
                          controller: _rate,
                          suffix: '/min',
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 16,
                children: [
                  SizedBox(
                    width: 170,
                    child: _switchRow(
                      _t('allowIcmp'),
                      _allowIcmp,
                      (v) => setState(() {
                        _allowIcmp = v;
                        _draft.setFlag('allowIcmp', v);
                      }),
                    ),
                  ),
                  SizedBox(
                    width: 190,
                    child: _switchRow(
                      _t('logDropped'),
                      _logDropped,
                      (v) => setState(() {
                        _logDropped = v;
                        _draft.setFlag('logDropped', v);
                      }),
                    ),
                  ),
                  SizedBox(
                    width: 150,
                    child: _switchRow(
                      _t('loopback'),
                      _loopback,
                      (v) => setState(() {
                        _loopback = v;
                        _draft.setFlag('loopback', v);
                      }),
                    ),
                  ),
                  SizedBox(
                    width: 280,
                    child: _switchRow(
                      _t('established'),
                      _established,
                      (v) => setState(() {
                        _established = v;
                        _draft.setFlag('established', v);
                      }),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('rulesTitle'),
          icon: Icons.list_alt_rounded,
          trailing: TextButton.icon(
            onPressed: _addRule,
            icon: const Icon(Icons.add_rounded, size: 16),
            label: Text(_t('addRule')),
          ),
          child: _rules.isEmpty
              ? Text(
                  _t('noRules'),
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < _rules.length; i++)
                      _ruleEditor(i, _rules[i]),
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
                    child: ToolHint(
                      '· ${_tf(e.key, e.args)}',
                      tone: ToolHintTone.error,
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        ToolSection(
          title: _tf('scriptTitle', [_backend.name]),
          icon: Icons.description_outlined,
          trailing: TextButton.icon(
            onPressed: () => copyToolText(context, script, _t('copied')),
            icon: const Icon(Icons.copy_rounded, size: 15),
            label: Text(_t('copyScript')),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${_t('policyLabel')}: ',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      _badge(
                        _policy.value,
                        _policy == DefaultPolicy.drop
                            ? AppColors.tertiary
                            : AppColors.error,
                      ),
                    ],
                  ),
                  Text(
                    _tf('rulesSummary', [
                      cfg.rules.length,
                      cfg.sshPort.isEmpty ? '22' : cfg.sshPort,
                    ]),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    cfg.sshRateLimit
                        ? _tf('sshRateSummary', [_fmtNum(cfg.sshRatePerMinute)])
                        : _t('sshNoRate'),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SelectableText(
                script,
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.45,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('persistenceTitle'),
          icon: Icons.terminal_rounded,
          trailing: TextButton.icon(
            onPressed: () => copyToolText(context, persistence, _t('copied')),
            icon: const Icon(Icons.copy_rounded, size: 15),
            label: Text(_t('copyCommands')),
          ),
          child: SelectableText(
            persistence,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.5,
              color: AppColors.textPrimary,
            ),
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
              for (final r in risks)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _badge(_t(_riskKey(r.level)), _riskColor(r.level)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          r.key == 'riskOpenAll'
                              ? _tf(r.key, [
                                  r.args.isNotEmpty &&
                                          '${r.args.first}'.isNotEmpty
                                      ? '${r.args.first}'
                                      : _t('protoAll'),
                                ])
                              : _t(r.key),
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
          title: _t('tipsTitle'),
          icon: Icons.notes_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 1; i <= 6; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text(
                    '· ${_t('tip$i')}',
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
