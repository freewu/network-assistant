import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_table.dart';
import 'sudoers_generator.dart';
import 'sudoers_generator_lang.dart';
import 'sudoers_generator_strings.dart';

/// 「sudoers 配置生成器」。
class SudoersGeneratorPage extends StatefulWidget {
  const SudoersGeneratorPage({super.key});

  @override
  State<SudoersGeneratorPage> createState() => _SudoersGeneratorPageState();
}

class _SudoersGeneratorPageState extends State<SudoersGeneratorPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('sudoers_generator');

  late final TextEditingController _target = _draft.controller(
    'target',
    kDefaultSudoersInput.target,
  );
  late final TextEditingController _runas = _draft.controller(
    'runas',
    kDefaultSudoersInput.runas,
  );
  late final TextEditingController _hosts = _draft.controller(
    'hosts',
    kDefaultSudoersInput.hosts,
  );
  late final TextEditingController _policyName = _draft.controller(
    'policyName',
    kDefaultSudoersInput.policyName,
  );
  late final TextEditingController _comment = _draft.controller(
    'comment',
    kDefaultSudoersInput.comment,
  );
  late final TextEditingController _commands = _draft.controller(
    'commands',
    kDefaultSudoersInput.commands,
  );

  late SudoTargetType _targetType =
      _draft.enumOf('targetType', SudoTargetType.values) ??
      kDefaultSudoersInput.targetType;
  late SudoCommandMode _mode =
      _draft.enumOf('mode', SudoCommandMode.values) ??
      kDefaultSudoersInput.mode;
  late bool _nopasswd = _draft.flag(
    'nopasswd',
    fallback: kDefaultSudoersInput.nopasswd,
  );
  late bool _noexec = _draft.flag(
    'noexec',
    fallback: kDefaultSudoersInput.noexec,
  );
  late bool _setenv = _draft.flag(
    'setenv',
    fallback: kDefaultSudoersInput.setenv,
  );
  late bool _logIo = _draft.flag('logIo', fallback: kDefaultSudoersInput.logIo);

  String _t(String key) => toolStr(kSudoersGeneratorStrings, key);

  String _tf(String key, List<Object?> args) =>
      toolStrF(kSudoersGeneratorStrings, key, args);

  @override
  void dispose() {
    _target.dispose();
    _runas.dispose();
    _hosts.dispose();
    _policyName.dispose();
    _comment.dispose();
    _commands.dispose();
    super.dispose();
  }

  SudoersInput get _inp => SudoersInput(
    targetType: _targetType,
    target: _target.text,
    runas: _runas.text,
    hosts: _hosts.text,
    policyName: _policyName.text,
    comment: _comment.text,
    mode: _mode,
    commands: _commands.text,
    nopasswd: _nopasswd,
    noexec: _noexec,
    setenv: _setenv,
    logIo: _logIo,
  );

  void _applyPreset(SudoersPreset p) {
    final v = p.input;
    void setText(TextEditingController c, String field, String value) {
      c.text = value;
      _draft.set(field, value);
    }

    setText(_target, 'target', v.target);
    setText(_runas, 'runas', v.runas);
    setText(_hosts, 'hosts', v.hosts);
    setText(_policyName, 'policyName', v.policyName);
    setText(_comment, 'comment', v.comment);
    setText(_commands, 'commands', v.commands);
    _targetType = v.targetType;
    _mode = v.mode;
    _nopasswd = v.nopasswd;
    _noexec = v.noexec;
    _setenv = v.setenv;
    _logIo = v.logIo;
    _draft.setEnum('targetType', _targetType);
    _draft.setEnum('mode', _mode);
    _draft.setFlag('nopasswd', _nopasswd);
    _draft.setFlag('noexec', _noexec);
    _draft.setFlag('setenv', _setenv);
    _draft.setFlag('logIo', _logIo);
    setState(() {});
  }

  Color _riskColor(SudoRiskLevel l) => switch (l) {
    SudoRiskLevel.high => AppColors.error,
    SudoRiskLevel.medium => AppColors.warning,
    SudoRiskLevel.low => AppColors.tertiary,
  };

  String _riskKey(SudoRiskLevel l) => switch (l) {
    SudoRiskLevel.high => 'riskHigh',
    SudoRiskLevel.medium => 'riskMedium',
    SudoRiskLevel.low => 'riskLow',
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

  Widget _switchRow(
    String label,
    String desc,
    bool value,
    ValueChanged<bool> onChanged,
  ) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Switch(value: value, onChanged: onChanged),
      const SizedBox(width: 6),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              desc,
              style: TextStyle(
                fontSize: 11,
                height: 1.4,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _codeBox(String text) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: AppColors.surfaceHigh,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: AppColors.outline),
    ),
    child: SelectableText(
      text,
      style: TextStyle(
        fontSize: 11.5,
        height: 1.45,
        color: AppColors.textPrimary,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final inp = _inp;
    final errors = validateSudoers(inp);
    final config = buildSudoers(inp);
    final deploy = buildSudoersCommands(inp);
    final risks = checkSudoRisks(inp);
    final level = overallSudoRisk(risks);
    final hosts = parseSudoHosts(inp.hosts);
    final cmds = parseSudoCommands(inp.commands).commands;
    final hostCountText = hosts.isAll
        ? _t('allHosts')
        : _tf('hostCountFmt', [hosts.lines.length]);
    final scopeText = inp.mode == SudoCommandMode.all
        ? _t('modeAll')
        : _tf('allowCountFmt', [cmds.length]);
    final account = inp.targetType == SudoTargetType.group
        ? '%${inp.target.trim()}'
        : inp.target.trim();
    final policy = inp.policyName.trim();

    return ToolPage(
      title: toolText(kSudoersGeneratorLang).name,
      icon: Icons.admin_panel_settings_outlined,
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
              for (final p in kSudoersPresets)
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
          title: _t('targetTitle'),
          icon: Icons.person_outline_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _t('targetType'),
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SegmentedButton<SudoTargetType>(
                        segments: [
                          ButtonSegment(
                            value: SudoTargetType.user,
                            label: Text(_t('user')),
                          ),
                          ButtonSegment(
                            value: SudoTargetType.group,
                            label: Text(_t('group')),
                          ),
                        ],
                        selected: <SudoTargetType>{_targetType},
                        onSelectionChanged: (s) {
                          setState(() {
                            _targetType = s.first;
                            _draft.setEnum('targetType', _targetType);
                          });
                        },
                      ),
                    ],
                  ),
                  SizedBox(
                    width: 180,
                    child: ToolTextField(
                      label: _targetType == SudoTargetType.group
                          ? _t('groupname')
                          : _t('username'),
                      controller: _target,
                      hint: _targetType == SudoTargetType.group
                          ? 'ops'
                          : 'deploy',
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  SizedBox(
                    width: 160,
                    child: ToolTextField(
                      label: _t('runas'),
                      controller: _runas,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  SizedBox(
                    width: 180,
                    child: ToolTextField(
                      label: _t('policyName'),
                      controller: _policyName,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  SizedBox(
                    width: 420,
                    child: ToolTextField(
                      label: _t('hosts'),
                      controller: _hosts,
                      hint: 'web01, web02',
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  SizedBox(
                    width: 420,
                    child: ToolTextField(
                      label: _t('comment'),
                      controller: _comment,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('cmdTitle'),
          icon: Icons.terminal_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<SudoCommandMode>(
                segments: [
                  ButtonSegment(
                    value: SudoCommandMode.whitelist,
                    label: Text(_t('modeWhitelist')),
                  ),
                  ButtonSegment(
                    value: SudoCommandMode.all,
                    label: Text(_t('modeAll')),
                  ),
                ],
                selected: <SudoCommandMode>{_mode},
                onSelectionChanged: (s) {
                  setState(() {
                    _mode = s.first;
                    _draft.setEnum('mode', _mode);
                  });
                },
              ),
              if (_mode == SudoCommandMode.whitelist) ...[
                const SizedBox(height: 10),
                ToolTextArea(
                  label: _t('commandsLabel'),
                  controller: _commands,
                  hint:
                      '/bin/systemctl status nginx\n/bin/systemctl restart nginx',
                  minLines: 6,
                  maxLines: 12,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 6),
                Text(
                  _t('commandsHint'),
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.45,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              _switchRow(_t('nopasswd'), _t('nopasswdDesc'), _nopasswd, (v) {
                setState(() {
                  _nopasswd = v;
                  _draft.setFlag('nopasswd', v);
                });
              }),
              _switchRow(_t('noexec'), _t('noexecDesc'), _noexec, (v) {
                setState(() {
                  _noexec = v;
                  _draft.setFlag('noexec', v);
                });
              }),
              _switchRow(_t('setenv'), _t('setenvDesc'), _setenv, (v) {
                setState(() {
                  _setenv = v;
                  _draft.setFlag('setenv', v);
                });
              }),
              _switchRow(_t('logIo'), _t('logIoDesc'), _logIo, (v) {
                setState(() {
                  _logIo = v;
                  _draft.setFlag('logIo', v);
                });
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
            title: _tf('configTitle', [policy]),
            icon: Icons.description_outlined,
            trailing: TextButton.icon(
              onPressed: () => copyToolText(context, config, _t('copied')),
              icon: const Icon(Icons.copy_rounded, size: 15),
              label: Text(_t('copyConfig')),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                    children: [
                      TextSpan(text: '${_t('permAdvice')} '),
                      TextSpan(
                        text: 'visudo -cf /etc/sudoers.d/$policy',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          color: AppColors.textPrimary,
                        ),
                      ),
                      TextSpan(text: ' ${_t('validate')}'),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                _codeBox(config),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 18,
                  runSpacing: 6,
                  children: [
                    _metaPair(_t('targetAccount'), account),
                    _metaPair(_t('hostsLabel'), hostCountText),
                    _metaPair(_t('scopeLabel'), scopeText),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${_t('riskLevel')}: ',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        _badge(_t(_riskKey(level)), _riskColor(level)),
                      ],
                    ),
                  ],
                ),
              ],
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
                            x.arg == null ? _t(x.key) : _tf(x.key, [x.arg!]),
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
          ToolHint(
            '${_t('warnHost')}\n${_t('warnPath')}\n${_t('warnSession')}',
            tone: ToolHintTone.warning,
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('deployTitle'),
            icon: Icons.rocket_launch_outlined,
            trailing: TextButton.icon(
              onPressed: () => copyToolText(context, deploy, _t('copied')),
              icon: const Icon(Icons.copy_rounded, size: 15),
              label: Text(_t('copyCommands')),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _t('deployNote'),
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.45,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                _codeBox(deploy),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        ToolTable(
          title: _t('refTitle'),
          icon: Icons.table_chart_outlined,
          headers: [_t('refScene'), _t('refSyntax'), _t('refNote')],
          rows: [
            [
              ToolCell(_t('refSvc')),
              ToolCell(_t('refSvcExample'), mono: true),
              ToolCell(_t('refSvcNote')),
            ],
            [
              ToolCell(_t('refLog')),
              ToolCell(_t('refLogExample'), mono: true),
              ToolCell(_t('refLogNote')),
            ],
            [
              ToolCell(_t('refScript')),
              ToolCell(_t('refScriptExample'), mono: true),
              ToolCell(_t('refScriptNote')),
            ],
            [
              ToolCell(_t('refGroup')),
              ToolCell(_t('refGroupExample'), mono: true),
              ToolCell(_t('refGroupNote')),
            ],
            [
              ToolCell(_t('refDeny')),
              ToolCell(_t('refDenyExample'), mono: true),
              ToolCell(_t('refDenyNote')),
            ],
            [
              ToolCell(_t('refNopasswd')),
              ToolCell(_t('refNopasswdExample'), mono: true),
              ToolCell(_t('refNopasswdNote')),
            ],
          ],
          flex: const [2, 3, 5],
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

  Widget _metaPair(String label, String value) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        '$label: ',
        style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
      ),
      Text(
        value,
        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
      ),
    ],
  );
}
