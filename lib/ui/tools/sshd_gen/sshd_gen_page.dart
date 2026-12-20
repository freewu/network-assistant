import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_select.dart';
import 'sshd_gen.dart';
import 'sshd_gen_lang.dart';
import 'sshd_gen_strings.dart';

/// 「sshd_config 生成器」：按安全基线生成配置片段。
class SshdGenPage extends StatefulWidget {
  const SshdGenPage({super.key});

  @override
  State<SshdGenPage> createState() => _SshdGenPageState();
}

class _SshdGenPageState extends State<SshdGenPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('sshd_gen');
  late final TextEditingController _port = _draft.controller('port', '22');
  late final TextEditingController _listen = _draft.controller('listen', '');
  late final TextEditingController _grace = _draft.controller('grace', '30s');
  late final TextEditingController _authorizedKeys = _draft.controller(
    'authorizedKeys',
    '.ssh/authorized_keys',
  );
  late final TextEditingController _maxAuthTries = _draft.controller(
    'maxAuthTries',
    '3',
  );
  late final TextEditingController _maxSessions = _draft.controller(
    'maxSessions',
    '10',
  );
  late final TextEditingController _aliveInterval = _draft.controller(
    'aliveInterval',
    '300',
  );
  late final TextEditingController _aliveCount = _draft.controller(
    'aliveCount',
    '3',
  );
  late final TextEditingController _allowUsers = _draft.controller(
    'allowUsers',
    '',
  );
  late final TextEditingController _allowGroups = _draft.controller(
    'allowGroups',
    '',
  );
  late final TextEditingController _denyUsers = _draft.controller(
    'denyUsers',
    '',
  );
  late final TextEditingController _banner = _draft.controller('banner', '');

  late PermitRootLogin _permitRootLogin = _enumOf(
    PermitRootLogin.values,
    _draft.text('permitRootLogin'),
    PermitRootLogin.prohibitPassword,
  );
  late ForwardMode _forwardMode = _enumOf(
    ForwardMode.values,
    _draft.text('forwardMode'),
    ForwardMode.no,
  );
  late SshdLogLevel _logLevel = _enumOf(
    SshdLogLevel.values,
    _draft.text('logLevel'),
    SshdLogLevel.info,
  );
  late SftpSubsystem _sftp = _enumOf(
    SftpSubsystem.values,
    _draft.text('sftp'),
    SftpSubsystem.internalSftp,
  );
  late bool _pubkey = _draft.flag('pubkey', fallback: true);
  late bool _password = _draft.flag('password', fallback: false);
  late bool _keyboard = _draft.flag('keyboard', fallback: false);
  late bool _emptyPassword = _draft.flag('emptyPassword', fallback: false);
  late bool _usePam = _draft.flag('usePam', fallback: true);
  late bool _x11 = _draft.flag('x11', fallback: false);
  late bool _agentForward = _draft.flag('agentForward', fallback: false);
  late bool _useDns = _draft.flag('useDns', fallback: false);
  late bool _gssapi = _draft.flag('gssapi', fallback: false);
  late bool _printMotd = _draft.flag('printMotd', fallback: false);

  static T _enumOf<T extends Enum>(List<T> values, String? name, T fallback) {
    for (final v in values) {
      if (v.name == name) return v;
    }
    return fallback;
  }

  String _t(String key) => toolStr(kSshdGenStrings, key);

  @override
  void dispose() {
    for (final c in [
      _port,
      _listen,
      _grace,
      _authorizedKeys,
      _maxAuthTries,
      _maxSessions,
      _aliveInterval,
      _aliveCount,
      _allowUsers,
      _allowGroups,
      _denyUsers,
      _banner,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  SshdConfig get _cfg => SshdConfig(
    port: int.tryParse(_port.text.trim()) ?? 0,
    listenAddress: _listen.text,
    permitRootLogin: _permitRootLogin,
    passwordAuthentication: _password,
    pubkeyAuthentication: _pubkey,
    kbdInteractiveAuthentication: _keyboard,
    permitEmptyPasswords: _emptyPassword,
    usePAM: _usePam,
    maxAuthTries: int.tryParse(_maxAuthTries.text.trim()) ?? 0,
    maxSessions: int.tryParse(_maxSessions.text.trim()) ?? 0,
    loginGraceTime: _grace.text,
    clientAliveInterval: int.tryParse(_aliveInterval.text.trim()) ?? -1,
    clientAliveCountMax: int.tryParse(_aliveCount.text.trim()) ?? -1,
    authorizedKeysFile: _authorizedKeys.text,
    subsystemSftp: _sftp,
    allowUsers: _allowUsers.text,
    allowGroups: _allowGroups.text,
    denyUsers: _denyUsers.text,
    x11Forwarding: _x11,
    allowTcpForwarding: _forwardMode,
    allowAgentForwarding: _agentForward,
    useDNS: _useDns,
    gssapiAuthentication: _gssapi,
    printMotd: _printMotd,
    banner: _banner.text,
    logLevel: _logLevel,
  );

  void _applyPreset(SshdPreset preset) {
    final next = preset.patch(_cfg);
    _port.text = '${next.port}';
    _listen.text = next.listenAddress;
    _grace.text = next.loginGraceTime;
    _authorizedKeys.text = next.authorizedKeysFile;
    _maxAuthTries.text = '${next.maxAuthTries}';
    _maxSessions.text = '${next.maxSessions}';
    _aliveInterval.text = '${next.clientAliveInterval}';
    _aliveCount.text = '${next.clientAliveCountMax}';
    _allowUsers.text = next.allowUsers;
    _allowGroups.text = next.allowGroups;
    _denyUsers.text = next.denyUsers;
    _banner.text = next.banner;
    _draft.set('port', _port.text);
    _draft.set('grace', _grace.text);
    _draft.set('maxAuthTries', _maxAuthTries.text);
    _draft.set('maxSessions', _maxSessions.text);
    _draft.set('permitRootLogin', next.permitRootLogin.name);
    _draft.set('forwardMode', next.allowTcpForwarding.name);
    _draft.set('logLevel', next.logLevel.name);
    _draft.setFlag('password', next.passwordAuthentication);
    _draft.setFlag('pubkey', next.pubkeyAuthentication);
    _draft.setFlag('keyboard', next.kbdInteractiveAuthentication);
    _draft.setFlag('emptyPassword', next.permitEmptyPasswords);
    _draft.setFlag('x11', next.x11Forwarding);
    _draft.setFlag('agentForward', next.allowAgentForwarding);
    _draft.setFlag('useDns', next.useDNS);
    _draft.setFlag('gssapi', next.gssapiAuthentication);
    _draft.setFlag('printMotd', next.printMotd);
    setState(() {
      _permitRootLogin = next.permitRootLogin;
      _forwardMode = next.allowTcpForwarding;
      _logLevel = next.logLevel;
      _password = next.passwordAuthentication;
      _pubkey = next.pubkeyAuthentication;
      _keyboard = next.kbdInteractiveAuthentication;
      _emptyPassword = next.permitEmptyPasswords;
      _x11 = next.x11Forwarding;
      _agentForward = next.allowAgentForwarding;
      _useDns = next.useDNS;
      _gssapi = next.gssapiAuthentication;
      _printMotd = next.printMotd;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cfg = _cfg;
    final configText = buildSshdConfig(cfg);
    final commands = buildSshdTestCommands(cfg);
    final issues = validateSshd(cfg);
    final errors = issues.where((i) => i.level == 'error').toList();
    final warnings = issues.where((i) => i.level == 'warning').toList();

    return ToolPage(
      title: toolText(kSshdGenLang).name,
      icon: Icons.security_outlined,
      children: [
        ToolSection(
          title: _t('presets'),
          icon: Icons.auto_fix_high_rounded,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in kSshdPresets)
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
          title: _t('tabAuth'),
          icon: Icons.tune_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SizedBox(
                    width: 130,
                    child: ToolNumberField(
                      label: 'Port',
                      controller: _port,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  SizedBox(
                    width: 190,
                    child: ToolTextField(
                      label: 'ListenAddress',
                      controller: _listen,
                      hint: '0.0.0.0',
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ToolSelect<PermitRootLogin>(
                label: 'PermitRootLogin',
                value: _permitRootLogin,
                items: PermitRootLogin.values,
                labelOf: (v) => '${v.value} — ${_t(v.labelKey)}',
                onChanged: (v) {
                  _draft.set('permitRootLogin', v.name);
                  setState(() => _permitRootLogin = v);
                },
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 4,
                runSpacing: 0,
                children: [
                  _check('pubkeyAuth', _pubkey, (v) {
                    _draft.setFlag('pubkey', v);
                    setState(() => _pubkey = v);
                  }),
                  _check('passwordAuth', _password, (v) {
                    _draft.setFlag('password', v);
                    setState(() => _password = v);
                  }),
                  _check('kbdInteractive', _keyboard, (v) {
                    _draft.setFlag('keyboard', v);
                    setState(() => _keyboard = v);
                  }),
                  _check('emptyPasswords', _emptyPassword, (v) {
                    _draft.setFlag('emptyPassword', v);
                    setState(() => _emptyPassword = v);
                  }),
                  _check('usePAM', _usePam, (v) {
                    _draft.setFlag('usePam', v);
                    setState(() => _usePam = v);
                  }),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SizedBox(
                    width: 130,
                    child: ToolNumberField(
                      label: 'MaxAuthTries',
                      controller: _maxAuthTries,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  SizedBox(
                    width: 130,
                    child: ToolTextField(
                      label: _t('loginGraceTime'),
                      controller: _grace,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  SizedBox(
                    width: 160,
                    child: ToolSelect<SshdLogLevel>(
                      label: 'LogLevel',
                      value: _logLevel,
                      items: SshdLogLevel.values,
                      labelOf: (v) => v.value,
                      onChanged: (v) {
                        _draft.set('logLevel', v.name);
                        setState(() => _logLevel = v);
                      },
                    ),
                  ),
                  SizedBox(
                    width: 220,
                    child: ToolTextField(
                      label: _t('authorizedKeysFile'),
                      controller: _authorizedKeys,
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
          title: _t('tabKeepalive'),
          icon: Icons.timer_outlined,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SizedBox(
                width: 150,
                child: ToolNumberField(
                  label: 'ClientAliveInterval',
                  controller: _aliveInterval,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              SizedBox(
                width: 150,
                child: ToolNumberField(
                  label: 'ClientAliveCountMax',
                  controller: _aliveCount,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              SizedBox(
                width: 130,
                child: ToolNumberField(
                  label: 'MaxSessions',
                  controller: _maxSessions,
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('tabAccess'),
          icon: Icons.group_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SizedBox(
                    width: 220,
                    child: ToolTextField(
                      label: 'AllowUsers',
                      controller: _allowUsers,
                      hint: _t('allowUsersHint'),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  SizedBox(
                    width: 200,
                    child: ToolTextField(
                      label: 'AllowGroups',
                      controller: _allowGroups,
                      hint: _t('allowGroupsHint'),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  SizedBox(
                    width: 200,
                    child: ToolTextField(
                      label: 'DenyUsers',
                      controller: _denyUsers,
                      hint: _t('denyUsersHint'),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                _t('accessNote'),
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
          title: _t('tabForward'),
          icon: Icons.swap_horiz_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 4,
                runSpacing: 0,
                children: [
                  _check('x11Forwarding', _x11, (v) {
                    _draft.setFlag('x11', v);
                    setState(() => _x11 = v);
                  }),
                  _check('agentForwarding', _agentForward, (v) {
                    _draft.setFlag('agentForward', v);
                    setState(() => _agentForward = v);
                  }),
                  _check('useDNS', _useDns, (v) {
                    _draft.setFlag('useDns', v);
                    setState(() => _useDns = v);
                  }),
                  _check('gssapi', _gssapi, (v) {
                    _draft.setFlag('gssapi', v);
                    setState(() => _gssapi = v);
                  }),
                  _check('printMotd', _printMotd, (v) {
                    _draft.setFlag('printMotd', v);
                    setState(() => _printMotd = v);
                  }),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SizedBox(
                    width: 150,
                    child: ToolSelect<ForwardMode>(
                      label: _t('allowTcpForwarding'),
                      value: _forwardMode,
                      items: ForwardMode.values,
                      labelOf: (v) => v.value,
                      onChanged: (v) {
                        _draft.set('forwardMode', v.name);
                        setState(() => _forwardMode = v);
                      },
                    ),
                  ),
                  SizedBox(
                    width: 300,
                    child: ToolSelect<SftpSubsystem>(
                      label: _t('subsystemSftp'),
                      value: _sftp,
                      items: SftpSubsystem.values,
                      labelOf: (v) => v.value,
                      onChanged: (v) {
                        _draft.set('sftp', v.name);
                        setState(() => _sftp = v);
                      },
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    child: ToolTextField(
                      label: _t('banner'),
                      controller: _banner,
                      hint: _t('bannerHint'),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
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
                    child: ToolHint(
                      '· ${_t(e.code)}',
                      tone: ToolHintTone.error,
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (warnings.isNotEmpty) ...[
          const SizedBox(height: 10),
          ToolSection(
            title: _t('warningsTitle'),
            icon: Icons.warning_amber_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final w in warnings)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '· ${_t(w.code)}',
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.5,
                        color: AppColors.warning,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        ToolSection(
          title: _t('configTitle'),
          icon: Icons.description_outlined,
          trailing: TextButton.icon(
            onPressed: () => copyToolText(context, configText, _t('copied')),
            icon: const Icon(Icons.copy_rounded, size: 15),
            label: Text(_t('copyConfig')),
          ),
          child: SelectableText(
            configText,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.45,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('commandsTitle'),
          icon: Icons.terminal_rounded,
          trailing: TextButton.icon(
            onPressed: () => copyToolText(context, commands, _t('copied')),
            icon: const Icon(Icons.copy_rounded, size: 15),
            label: Text(_t('copyCommands')),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SelectableText(
                commands,
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.5,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _t('commandsHint'),
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _check(String key, bool value, ValueChanged<bool> onChanged) =>
      CheckboxListTile(
        value: value,
        onChanged: (v) => onChanged(v ?? false),
        title: Text(_t(key), style: const TextStyle(fontSize: 12.5)),
        dense: true,
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        visualDensity: VisualDensity.compact,
      );
}
