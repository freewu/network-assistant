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
import 'fail2ban_generator.dart';
import 'fail2ban_generator_lang.dart';
import 'fail2ban_generator_strings.dart';

/// 「fail2ban 配置生成器」。
class Fail2banGeneratorPage extends StatefulWidget {
  const Fail2banGeneratorPage({super.key});

  @override
  State<Fail2banGeneratorPage> createState() => _Fail2banGeneratorPageState();
}

class _Fail2banGeneratorPageState extends State<Fail2banGeneratorPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('fail2ban_generator');

  late final TextEditingController _ignoreip = _draft.controller(
    'ignoreip',
    kDefaultF2bConfig.ignoreip,
  );
  late final TextEditingController _sshPort = _draft.controller(
    'sshPort',
    kDefaultF2bConfig.sshPort,
  );
  late final TextEditingController _webPort = _draft.controller(
    'webPort',
    kDefaultF2bConfig.webPort,
  );
  late final TextEditingController _customJails = _draft.controller(
    'customJails',
    kDefaultF2bConfig.customJails,
  );
  late final TextEditingController _bantimeValue = _draft.controller(
    'bantimeValue',
    '1',
  );
  late final TextEditingController _findtimeValue = _draft.controller(
    'findtimeValue',
    '10',
  );
  late final TextEditingController _maxretry = _draft.controller(
    'maxretry',
    '5',
  );

  late BreakTimeUnit _bantimeUnit =
      _draft.enumOf('bantimeUnit', BreakTimeUnit.values) ?? BreakTimeUnit.h;
  late BreakTimeUnit _findtimeUnit =
      _draft.enumOf('findtimeUnit', BreakTimeUnit.values) ?? BreakTimeUnit.m;
  late BanAction _banaction =
      _draft.enumOf('banaction', BanAction.values) ??
      BanAction.iptablesMultiport;
  late SshLogPreset _sshLogPreset =
      _draft.enumOf('sshLogPreset', SshLogPreset.values) ?? SshLogPreset.debian;
  late bool _increment = _draft.flag('increment');
  late Fail2banJails _jails = Fail2banJails(
    sshd: _draft.flag('jail_sshd', fallback: true),
    nginxHttpAuth: _draft.flag('jail_nginxHttpAuth'),
    nginxLimitReq: _draft.flag('jail_nginxLimitReq'),
    nginxBotsearch: _draft.flag('jail_nginxBotsearch'),
  );

  String _t(String key) => toolStr(kFail2banGeneratorStrings, key);

  String _tf(String key, List<Object?> args) =>
      toolStrF(kFail2banGeneratorStrings, key, args);

  @override
  void dispose() {
    for (final c in [
      _ignoreip,
      _sshPort,
      _webPort,
      _customJails,
      _bantimeValue,
      _findtimeValue,
      _maxretry,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  double _num(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  Fail2banConfig get _cfg => Fail2banConfig(
    ignoreip: _ignoreip.text,
    bantimeValue: _num(_bantimeValue),
    bantimeUnit: _bantimeUnit,
    findtimeValue: _num(_findtimeValue),
    findtimeUnit: _findtimeUnit,
    maxretry: _num(_maxretry),
    banaction: _banaction,
    increment: _increment,
    sshLogPreset: _sshLogPreset,
    sshPort: _sshPort.text,
    webPort: _webPort.text,
    jails: _jails,
    customJails: _customJails.text,
  );

  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : '$v';

  void _applyPreset(F2bPreset p) {
    final c = p.config;
    _ignoreip.text = c.ignoreip;
    _sshPort.text = c.sshPort;
    _webPort.text = c.webPort;
    _customJails.text = c.customJails;
    _bantimeValue.text = _fmt(c.bantimeValue);
    _findtimeValue.text = _fmt(c.findtimeValue);
    _maxretry.text = _fmt(c.maxretry);
    _draft.setEnum('bantimeUnit', c.bantimeUnit);
    _draft.setEnum('findtimeUnit', c.findtimeUnit);
    _draft.setEnum('banaction', c.banaction);
    _draft.setEnum('sshLogPreset', c.sshLogPreset);
    _draft.setFlag('increment', c.increment);
    _draft.setFlag('jail_sshd', c.jails.sshd);
    _draft.setFlag('jail_nginxHttpAuth', c.jails.nginxHttpAuth);
    _draft.setFlag('jail_nginxLimitReq', c.jails.nginxLimitReq);
    _draft.setFlag('jail_nginxBotsearch', c.jails.nginxBotsearch);
    setState(() {
      _bantimeUnit = c.bantimeUnit;
      _findtimeUnit = c.findtimeUnit;
      _banaction = c.banaction;
      _sshLogPreset = c.sshLogPreset;
      _increment = c.increment;
      _jails = c.jails;
    });
  }

  String _unitKey(String unit) => switch (unit) {
    's' => 'unitS',
    'm' => 'unitM',
    'h' => 'unitH',
    'd' => 'unitD',
    _ => 'unitW',
  };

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

  bool _jailOn(String key) => switch (key) {
    'sshd' => _jails.sshd,
    'nginxHttpAuth' => _jails.nginxHttpAuth,
    'nginxLimitReq' => _jails.nginxLimitReq,
    _ => _jails.nginxBotsearch,
  };

  void _setJail(String key, bool v) {
    _draft.setFlag('jail_$key', v);
    setState(() {
      _jails = switch (key) {
        'sshd' => _jails.copyWith(sshd: v),
        'nginxHttpAuth' => _jails.copyWith(nginxHttpAuth: v),
        'nginxLimitReq' => _jails.copyWith(nginxLimitReq: v),
        _ => _jails.copyWith(nginxBotsearch: v),
      };
    });
  }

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
    double width = 130,
  }) => SizedBox(
    width: width,
    child: ToolNumberField(
      label: label,
      controller: c,
      onChanged: (_) => setState(() {}),
    ),
  );

  Widget _unitField(
    BreakTimeUnit value,
    ValueChanged<BreakTimeUnit> onChanged,
  ) => SizedBox(
    width: 110,
    child: ToolSelect<BreakTimeUnit>(
      label: '',
      value: value,
      items: BreakTimeUnit.values,
      labelOf: (u) => _t(_unitKey(u.name)),
      onChanged: onChanged,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final cfg = _cfg;
    final configText = buildJailLocal(cfg);
    final commandText = buildF2bCommands(cfg);
    final errors = validateF2b(cfg);
    final risks = checkF2bRisks(cfg);
    final jailNames = enabledJailNames(cfg);
    final level = overallRisk(risks);

    return ToolPage(
      title: toolText(kFail2banGeneratorLang).name,
      icon: Icons.gpp_maybe_outlined,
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
              for (final p in kF2bPresets)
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
          title: _t('globalPolicy'),
          icon: Icons.shield_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SizedBox(
                    width: 360,
                    child: ToolTextField(
                      label: _t('ignoreip'),
                      controller: _ignoreip,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  _numField(_t('bantime'), _bantimeValue),
                  _unitField(_bantimeUnit, (v) {
                    _draft.setEnum('bantimeUnit', v);
                    setState(() => _bantimeUnit = v);
                  }),
                  _numField(_t('findtime'), _findtimeValue),
                  _unitField(_findtimeUnit, (v) {
                    _draft.setEnum('findtimeUnit', v);
                    setState(() => _findtimeUnit = v);
                  }),
                  _numField(_t('maxretry'), _maxretry),
                  SizedBox(
                    width: 300,
                    child: ToolSelect<BanAction>(
                      label: _t('banaction'),
                      value: _banaction,
                      items: BanAction.values,
                      labelOf: (a) {
                        final desc = kBanActions
                            .firstWhere((x) => x.value == a)
                            .descKey;
                        return '${a.value} — ${_t(desc)}';
                      },
                      onChanged: (v) {
                        _draft.setEnum('banaction', v);
                        setState(() => _banaction = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              CheckboxListTile(
                value: _increment,
                onChanged: (v) {
                  final next = v ?? false;
                  _draft.setFlag('increment', next);
                  setState(() => _increment = next);
                },
                title: Text(
                  _t('increment'),
                  style: const TextStyle(fontSize: 12.5),
                ),
                subtitle: Text(
                  _t('incrementTip'),
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('systemPorts'),
          icon: Icons.settings_ethernet_rounded,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SizedBox(
                width: 340,
                child: ToolSelect<SshLogPreset>(
                  label: _t('sshLogPath'),
                  value: _sshLogPreset,
                  items: SshLogPreset.values,
                  labelOf: (v) => _t(
                    kSshLogPresets.firstWhere((x) => x.value == v).labelKey,
                  ),
                  onChanged: (v) {
                    _draft.setEnum('sshLogPreset', v);
                    setState(() => _sshLogPreset = v);
                  },
                ),
              ),
              SizedBox(
                width: 220,
                child: ToolTextField(
                  label: _t('sshPort'),
                  controller: _sshPort,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              SizedBox(
                width: 180,
                child: ToolTextField(
                  label: _t('webPort'),
                  controller: _webPort,
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('jailsTitle'),
          icon: Icons.rule_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final j in kJails)
                CheckboxListTile(
                  value: _jailOn(j.key),
                  onChanged: (v) => _setJail(j.key, v ?? false),
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            _t(j.labelKey),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '[${j.configSection}]',
                            style: TextStyle(
                              fontSize: 11,
                              fontFamily: 'monospace',
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        _t(j.descKey),
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  visualDensity: VisualDensity.compact,
                ),
              const SizedBox(height: 6),
              ToolTextArea(
                label: _t('customJails'),
                controller: _customJails,
                hint: _t('customJailsPlaceholder'),
                onChanged: (_) => setState(() {}),
                minLines: 2,
              ),
              const SizedBox(height: 4),
              Text(
                _t('customJailsTip'),
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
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
          title: _t('resultConfigTitle'),
          icon: Icons.description_outlined,
          trailing: TextButton.icon(
            onPressed: () => copyToolText(context, configText, _t('copied')),
            icon: const Icon(Icons.copy_rounded, size: 15),
            label: Text(_t('copyConfig')),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  Text(
                    '${_t('targetFile')}: /etc/fail2ban/jail.local',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    _tf('jailCount', [jailNames.length]),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    _tf('bantimeStat', [
                      formatDuration(
                        toSeconds(cfg.bantimeValue, cfg.bantimeUnit),
                      ),
                    ]),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    _tf('windowStat', [
                      formatDuration(
                        toSeconds(cfg.findtimeValue, cfg.findtimeUnit),
                      ),
                      _fmt(cfg.maxretry),
                    ]),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    _tf('banactionStat', [cfg.banaction.value]),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SelectableText(
                configText,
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
                          _t(r.key),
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
          title: _t('commandsTitle'),
          icon: Icons.terminal_rounded,
          trailing: TextButton.icon(
            onPressed: () => copyToolText(context, commandText, _t('copied')),
            icon: const Icon(Icons.copy_rounded, size: 15),
            label: Text(_t('copyCommands')),
          ),
          child: SelectableText(
            commandText,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.5,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 10),
        ToolTable(
          title: _t('jailsRefTitle'),
          icon: Icons.table_chart_outlined,
          headers: [_t('hJail'), _t('hLog'), _t('hBehavior'), _t('hNote')],
          rows: [
            for (final j in kJails)
              [
                ToolCell(j.configSection, mono: true),
                ToolCell(j.logPath, mono: true),
                ToolCell(_t(j.behaviorKey)),
                ToolCell(_t(j.noteKey)),
              ],
          ],
          flex: const [3, 4, 3, 4],
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('tipsTitle'),
          icon: Icons.notes_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 1; i <= 5; i++)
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
