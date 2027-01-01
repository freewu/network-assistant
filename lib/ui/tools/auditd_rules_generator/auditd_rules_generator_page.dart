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
import 'auditd_rules_generator.dart';
import 'auditd_rules_generator_lang.dart';
import 'auditd_rules_generator_strings.dart';

class AuditdRulesGeneratorPage extends StatefulWidget {
  const AuditdRulesGeneratorPage({super.key});
  @override
  State<AuditdRulesGeneratorPage> createState() =>
      _AuditdRulesGeneratorPageState();
}

class _AuditdRulesGeneratorPageState extends State<AuditdRulesGeneratorPage>
    with AppAppearanceAware {
  final ToolDraft _draft = ToolDraft('auditd_rules_generator');
  late final TextEditingController _backlog;
  late final TextEditingController _failureMode;
  late final TextEditingController _rateLimit;
  late final TextEditingController _backlogWait;
  late final TextEditingController _privPaths;
  late final TextEditingController _customRules;
  late final TextEditingController _cwPath;
  late final TextEditingController _cwPerm;
  late final TextEditingController _cwKey;
  late final TextEditingController _customWatchJson;
  late AuditArch _arch;
  late bool _clearRules;
  late bool _loginUid;
  late bool _lockRules;
  late Set<String> _watchIds;
  late Set<String> _syscallIds;
  late List<CustomAuditWatch> _customWatches;
  String _tab = 'rules';

  String _t(String key) => toolStr(kAuditdRulesGeneratorStrings, key);
  String _tf(String key, List<Object?> args) =>
      toolStrF(kAuditdRulesGeneratorStrings, key, args);

  @override
  void initState() {
    super.initState();
    final d = kDefaultAuditInput;
    _backlog = _draft.controller('backlog', '${d.backlog}');
    _failureMode = _draft.controller('failureMode', '${d.failureMode}');
    _rateLimit = _draft.controller('rateLimit', '${d.rateLimit}');
    _backlogWait = _draft.controller('backlogWait', '${d.backlogWait}');
    _privPaths = _draft.controller('privilegedPaths', d.privilegedPaths);
    _customRules = _draft.controller('customRules', '');
    _cwPath = _draft.controller('cwPath', '');
    _cwPerm = _draft.controller('cwPerm', 'wa');
    _cwKey = _draft.controller('cwKey', 'custom');
    _customWatchJson = _draft.controller('customWatches', '[]');
    _arch = AuditArch.values.firstWhere(
      (a) => a.name == _draft.text('arch'),
      orElse: () => d.arch,
    );
    _clearRules = _draft.flag('clearRules', fallback: true);
    _loginUid = _draft.flag('loginuidImmutable', fallback: true);
    _lockRules = _draft.flag('lockRules');
    _watchIds = _draft.text('watchIds') == null
        ? d.watchIds.toSet()
        : (_draft.text('watchIds')!.isEmpty
              ? <String>{}
              : _draft.text('watchIds')!.split(',').toSet());
    _syscallIds = _draft.text('syscallIds') == null
        ? d.syscallIds.toSet()
        : (_draft.text('syscallIds')!.isEmpty
              ? <String>{}
              : _draft.text('syscallIds')!.split(',').toSet());
    try {
      final raw = jsonDecode(_customWatchJson.text);
      _customWatches = (raw as List)
          .map(
            (e) =>
                CustomAuditWatch.fromJson(Map<String, Object?>.from(e as Map)),
          )
          .toList();
    } catch (_) {
      _customWatches = [];
    }
    _tab = _draft.text('tab') ?? 'rules';
  }

  @override
  void dispose() {
    for (final c in [
      _backlog,
      _failureMode,
      _rateLimit,
      _backlogWait,
      _privPaths,
      _customRules,
      _cwPath,
      _cwPerm,
      _cwKey,
      _customWatchJson,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  AuditInput _input() => AuditInput(
    arch: _arch,
    backlog: int.tryParse(_backlog.text.trim()) ?? 0,
    failureMode: int.tryParse(_failureMode.text.trim()) ?? 0,
    rateLimit: int.tryParse(_rateLimit.text.trim()) ?? -1,
    backlogWait: int.tryParse(_backlogWait.text.trim()) ?? -1,
    clearRules: _clearRules,
    loginuidImmutable: _loginUid,
    lockRules: _lockRules,
    watchIds: _watchIds.toList(),
    customWatches: _customWatches,
    syscallIds: _syscallIds.toList(),
    privilegedPaths: _privPaths.text,
    customRules: _customRules.text,
  );

  void _applyPreset(AuditPreset p) {
    final i = p.patch;
    setState(() {
      _backlog.text = '${i.backlog}';
      _failureMode.text = '${i.failureMode}';
      _rateLimit.text = '${i.rateLimit}';
      _backlogWait.text = '${i.backlogWait}';
      _privPaths.text = i.privilegedPaths;
      _customRules.text = i.customRules;
      _arch = i.arch;
      _clearRules = i.clearRules;
      _loginUid = i.loginuidImmutable;
      _lockRules = i.lockRules;
      _watchIds = i.watchIds.toSet();
      _syscallIds = i.syscallIds.toSet();
      _customWatches = [];
      _customWatchJson.text = '[]';
    });
    _draft.set('arch', i.arch.name);
    _draft.set('clearRules', i.clearRules);
    _draft.set('loginuidImmutable', i.loginuidImmutable);
    _draft.set('lockRules', i.lockRules);
    _draft.set('watchIds', i.watchIds.join(','));
    _draft.set('syscallIds', i.syscallIds.join(','));
  }

  Widget _codeBlock(String text) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.surfaceHigher,
      borderRadius: BorderRadius.circular(10),
    ),
    child: SelectableText(
      text,
      style: const TextStyle(
        fontSize: 11.5,
        height: 1.55,
        fontFamily: 'monospace',
      ),
    ),
  );

  Color _riskColor(AuditRiskLevel l) => switch (l) {
    AuditRiskLevel.high => AppColors.error,
    AuditRiskLevel.medium => AppColors.warning,
    _ => AppColors.primary,
  };

  String _riskLabel(AuditRiskLevel l) => switch (l) {
    AuditRiskLevel.high => _t('riskHigh'),
    AuditRiskLevel.medium => _t('riskMedium'),
    _ => _t('riskLow'),
  };

  String _syscallLabel(String id) => switch (id) {
    'time' => _t('sysTime'),
    'locale' => _t('sysLocale'),
    'identity' => _t('sysIdentity'),
    'perm' => _t('sysPerm'),
    'delete' => _t('sysDelete'),
    'privileged' => _t('sysPrivileged'),
    'modules' => _t('sysModules'),
    'mount' => _t('sysMount'),
    _ => _t('sysPtrace'),
  };

  String _groupLabel(String g) => switch (g) {
    'identity' => _t('grpIdentity'),
    'remote' => _t('grpRemote'),
    'scheduled' => _t('grpScheduled'),
    'boot' => _t('grpBoot'),
    'audit' => _t('grpAudit'),
    'logins' => _t('grpLogins'),
    _ => _t('grpContainer'),
  };

  Widget _switchTile(String label, bool value, ValueChanged<bool> onChanged) =>
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        title: Text(label, style: const TextStyle(fontSize: 13)),
        value: value,
        onChanged: (v) => setState(() => onChanged(v)),
      );

  @override
  Widget build(BuildContext context) {
    final inp = _input();
    final issues = validateAuditInput(inp);
    final errors = issues.where((i) => i.isError).toList();
    final warnings = issues.where((i) => !i.isError).toList();
    final risks = checkAuditRisks(inp);
    final level = overallAuditRisk(risks);
    final rules = buildAuditRules(inp);
    final deploy = buildAuditDeployCommands(inp);
    final query = buildAuditQueryCommands(inp);
    final content = _tab == 'rules'
        ? rules
        : (_tab == 'deploy' ? deploy : query);

    return ToolPage(
      title: toolText(kAuditdRulesGeneratorLang).name,
      icon: Icons.policy_rounded,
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
              for (final p in kAuditPresets)
                OutlinedButton(
                  onPressed: () => _applyPreset(p),
                  child: Text(_t(p.labelKey)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('globalTitle'),
          icon: Icons.tune_rounded,
          child: Column(
            children: [
              ToolSelect<AuditArch>(
                label: _t('arch'),
                value: _arch,
                items: AuditArch.values,
                labelOf: (a) => _t(auditArchLabelKey(a)),
                onChanged: (v) {
                  _draft.set('arch', v.name);
                  setState(() => _arch = v);
                },
              ),
              const SizedBox(height: 10),
              ToolNumberField(label: _t('backlog'), controller: _backlog),
              const SizedBox(height: 8),
              ToolNumberField(
                label: _t('failureMode'),
                controller: _failureMode,
              ),
              const SizedBox(height: 8),
              ToolNumberField(label: _t('rateLimit'), controller: _rateLimit),
              const SizedBox(height: 8),
              ToolNumberField(
                label: _t('backlogWait'),
                controller: _backlogWait,
              ),
              _switchTile(_t('clearRules'), _clearRules, (v) {
                _clearRules = v;
                _draft.set('clearRules', v);
              }),
              _switchTile(_t('loginUid'), _loginUid, (v) {
                _loginUid = v;
                _draft.set('loginuidImmutable', v);
              }),
              _switchTile(_t('lockRules'), _lockRules, (v) {
                _lockRules = v;
                _draft.set('lockRules', v);
              }),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('watchTitle'),
          icon: Icons.visibility_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final g in kWatchGroups) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 6, bottom: 4),
                  child: Text(
                    _groupLabel(g),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final w in kWatches.where((w) => w.group == g))
                      FilterChip(
                        label: Text(w.path),
                        selected: _watchIds.contains(w.id),
                        onSelected: (v) => setState(() {
                          if (v) {
                            _watchIds.add(w.id);
                          } else {
                            _watchIds.remove(w.id);
                          }
                          _draft.set('watchIds', _watchIds.join(','));
                        }),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              Text(
                _t('customWatchTitle'),
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11.5,
                ),
              ),
              const SizedBox(height: 6),
              ToolTextField(label: _t('customWatchPath'), controller: _cwPath),
              const SizedBox(height: 8),
              ToolTextField(label: _t('customWatchPerm'), controller: _cwPerm),
              const SizedBox(height: 8),
              ToolTextField(label: _t('customWatchKey'), controller: _cwKey),
              const SizedBox(height: 8),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: () => setState(() {
                      _customWatches = [
                        ..._customWatches,
                        CustomAuditWatch(
                          _cwPath.text,
                          _cwPerm.text,
                          _cwKey.text,
                        ),
                      ];
                      final list = _customWatches
                          .map((e) => e.toJson())
                          .toList();
                      final txt = jsonEncode(list);
                      _customWatchJson.text = txt;
                      _draft.set('customWatches', txt);
                      _cwPath.clear();
                    }),
                    child: Text(_t('addWatch')),
                  ),
                ],
              ),
              for (final (idx, w) in _customWatches.indexed)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text('${w.path}  -p ${w.perm} -k ${w.key}'),
                  trailing: IconButton(
                    tooltip: _t('remove'),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    onPressed: () => setState(() {
                      final next = [..._customWatches]..removeAt(idx);
                      _customWatches = next;
                      final txt = jsonEncode(
                        next.map((e) => e.toJson()).toList(),
                      );
                      _customWatchJson.text = txt;
                      _draft.set('customWatches', txt);
                    }),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('syscallTitle'),
          icon: Icons.memory_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final g in kSyscallGroups)
                    FilterChip(
                      label: Text(_syscallLabel(g.id)),
                      selected: _syscallIds.contains(g.id),
                      onSelected: (v) => setState(() {
                        if (v) {
                          _syscallIds.add(g.id);
                        } else {
                          _syscallIds.remove(g.id);
                        }
                        _draft.set('syscallIds', _syscallIds.join(','));
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (_syscallIds.contains('privileged')) ...[
                ToolTextArea(
                  label: _t('privPaths'),
                  controller: _privPaths,
                  minLines: 5,
                  maxLines: 14,
                ),
                const SizedBox(height: 10),
              ],
              ToolTextArea(
                label: _t('customRules'),
                controller: _customRules,
                minLines: 3,
                maxLines: 8,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (issues.isNotEmpty)
          ToolSection(
            title: _t('errorsTitle'),
            icon: Icons.rule_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final e in errors)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: ToolHint(
                      e.args.isEmpty ? _t(e.key) : _tf(e.key, e.args),
                      tone: ToolHintTone.error,
                    ),
                  ),
                for (final w in warnings)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: ToolHint(
                      w.args.isEmpty ? _t(w.key) : _tf(w.key, w.args),
                      tone: ToolHintTone.warning,
                    ),
                  ),
              ],
            ),
          ),
        if (errors.isEmpty) ...[
          ToolHint(_t('okText'), tone: ToolHintTone.warning),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('resultTitle'),
            icon: Icons.code_rounded,
            trailing: TextButton.icon(
              onPressed: () => copyToolText(context, content, _t('copied')),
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
                      ButtonSegment(
                        value: 'rules',
                        label: Text(_t('tabRules')),
                      ),
                      ButtonSegment(
                        value: 'deploy',
                        label: Text(_t('tabDeploy')),
                      ),
                      ButtonSegment(
                        value: 'query',
                        label: Text(_t('tabQuery')),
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
                _codeBlock(content),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('riskTitle'),
            icon: Icons.shield_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(_t('riskLevel')),
                    const SizedBox(width: 8),
                    Chip(
                      label: Text(_riskLabel(level)),
                      backgroundColor: _riskColor(
                        level,
                      ).withValues(alpha: 0.15),
                      labelStyle: TextStyle(color: _riskColor(level)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (risks.isEmpty)
                  ToolHint(_t('noRisk'))
                else
                  for (final r in risks)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Chip(
                            label: Text(_riskLabel(r.level)),
                            backgroundColor: _riskColor(
                              r.level,
                            ).withValues(alpha: 0.15),
                            labelStyle: TextStyle(color: _riskColor(r.level)),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _t(r.key),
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
        ],
        const SizedBox(height: 10),
        ToolSection(
          title: _t('notesTitle'),
          icon: Icons.notes_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 1; i <= 7; i++)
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
