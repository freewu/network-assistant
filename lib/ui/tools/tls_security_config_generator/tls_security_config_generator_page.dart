import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_select.dart';
import 'tls_security_config_generator.dart';
import 'tls_security_config_generator_lang.dart';
import 'tls_security_config_generator_strings.dart';

class TlsSecurityConfigGeneratorPage extends StatefulWidget {
  const TlsSecurityConfigGeneratorPage({super.key});
  @override
  State<TlsSecurityConfigGeneratorPage> createState() =>
      _TlsSecurityConfigGeneratorPageState();
}

class _TlsSecurityConfigGeneratorPageState
    extends State<TlsSecurityConfigGeneratorPage>
    with AppAppearanceAware {
  final ToolDraft _draft = ToolDraft('tls_security_config_generator');
  late final Map<String, TextEditingController> _ctrls;
  late TlsProfile _profile;
  late bool _redirect80;
  late bool _http2;
  late bool _hstsEnabled;
  late bool _hstsSubdomains;
  late bool _hstsPreload;
  late bool _ocsp;
  late bool _mtls;
  String _tab = 'nginx';

  String _t(String key) => toolStr(kTlsSecurityConfigGeneratorStrings, key);

  @override
  void initState() {
    super.initState();
    final d = kDefaultTlsInput;
    _ctrls = {
      for (final e in <(String, String)>[
        ('domains', d.domains),
        ('port', d.port),
        ('certPath', d.certPath),
        ('keyPath', d.keyPath),
        ('chainPath', d.chainPath),
        ('hstsMaxAge', d.hstsMaxAge),
        ('resolver', d.resolver),
        ('mtlsCa', d.mtlsCa),
      ])
        e.$1: _draft.controller(e.$1, e.$2),
    };
    _profile = TlsProfile.values.firstWhere(
      (p) => p.name == _draft.text('profile'),
      orElse: () => d.profile,
    );
    _redirect80 = _draft.flag('redirect80', fallback: true);
    _http2 = _draft.flag('http2', fallback: true);
    _hstsEnabled = _draft.flag('hstsEnabled', fallback: true);
    _hstsSubdomains = _draft.flag('hstsSubdomains');
    _hstsPreload = _draft.flag('hstsPreload');
    _ocsp = _draft.flag('ocsp', fallback: true);
    _mtls = _draft.flag('mtls');
    _tab = _draft.text('tab') ?? 'nginx';
  }

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  TlsInput _input() => TlsInput(
    domains: _ctrls['domains']!.text,
    port: _ctrls['port']!.text,
    profile: _profile,
    certPath: _ctrls['certPath']!.text,
    keyPath: _ctrls['keyPath']!.text,
    chainPath: _ctrls['chainPath']!.text,
    redirect80: _redirect80,
    http2: _http2,
    hstsEnabled: _hstsEnabled,
    hstsMaxAge: _ctrls['hstsMaxAge']!.text,
    hstsSubdomains: _hstsSubdomains,
    hstsPreload: _hstsPreload,
    ocsp: _ocsp,
    resolver: _ctrls['resolver']!.text,
    mtls: _mtls,
    mtlsCa: _ctrls['mtlsCa']!.text,
  );

  void _applyPreset(TlsPreset p) {
    final i = p.input;
    setState(() {
      _ctrls['domains']!.text = i.domains;
      _ctrls['port']!.text = i.port;
      _ctrls['certPath']!.text = i.certPath;
      _ctrls['keyPath']!.text = i.keyPath;
      _ctrls['chainPath']!.text = i.chainPath;
      _ctrls['hstsMaxAge']!.text = i.hstsMaxAge;
      _ctrls['resolver']!.text = i.resolver;
      _ctrls['mtlsCa']!.text = i.mtlsCa;
      _profile = i.profile;
      _redirect80 = i.redirect80;
      _http2 = i.http2;
      _hstsEnabled = i.hstsEnabled;
      _hstsSubdomains = i.hstsSubdomains;
      _hstsPreload = i.hstsPreload;
      _ocsp = i.ocsp;
      _mtls = i.mtls;
    });
    _draft.set('profile', i.profile.name);
    for (final e in {
      'redirect80': i.redirect80,
      'http2': i.http2,
      'hstsEnabled': i.hstsEnabled,
      'hstsSubdomains': i.hstsSubdomains,
      'hstsPreload': i.hstsPreload,
      'ocsp': i.ocsp,
      'mtls': i.mtls,
    }.entries) {
      _draft.set(e.key, e.value);
    }
  }

  Widget _switch(String label, bool value, ValueChanged<bool> onChanged) =>
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        title: Text(label, style: const TextStyle(fontSize: 13)),
        value: value,
        onChanged: (v) => setState(() => onChanged(v)),
      );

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

  Color _riskColor(TlsRiskLevel l) => switch (l) {
    TlsRiskLevel.high => AppColors.error,
    TlsRiskLevel.medium => AppColors.warning,
    _ => AppColors.primary,
  };

  String _riskLabel(TlsRiskLevel l) => switch (l) {
    TlsRiskLevel.high => _t('riskHigh'),
    TlsRiskLevel.medium => _t('riskMedium'),
    _ => _t('riskLow'),
  };

  @override
  Widget build(BuildContext context) {
    final inp = _input();
    final errors = validateTlsInput(inp);
    final risks = checkTlsRisks(inp);
    final level = overallTlsRisk(risks);
    final nginx = buildTlsNginxConfig(inp);
    final apache = buildTlsApacheConfig(inp);
    final verify = buildTlsVerifyCommands(inp);
    final content = _tab == 'nginx'
        ? nginx
        : (_tab == 'apache' ? apache : verify);

    return ToolPage(
      title: toolText(kTlsSecurityConfigGeneratorLang).name,
      icon: Icons.verified_user_rounded,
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
              for (final p in kTlsPresets)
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
          title: _t('basicTitle'),
          icon: Icons.lock_outline_rounded,
          child: Column(
            children: [
              ToolTextField(
                label: _t('domains'),
                controller: _ctrls['domains']!,
              ),
              const SizedBox(height: 10),
              ToolTextField(label: _t('port'), controller: _ctrls['port']!),
              const SizedBox(height: 10),
              ToolSelect<TlsProfile>(
                label: _t('profile'),
                value: _profile,
                items: TlsProfile.values,
                labelOf: (p) => _t(tlsProfileLabelKey(p)),
                onChanged: (v) {
                  _draft.set('profile', v.name);
                  setState(() => _profile = v);
                },
              ),
              const SizedBox(height: 10),
              ToolTextField(
                label: _t('certPath'),
                controller: _ctrls['certPath']!,
              ),
              const SizedBox(height: 10),
              ToolTextField(
                label: _t('keyPath'),
                controller: _ctrls['keyPath']!,
              ),
              const SizedBox(height: 10),
              ToolTextField(
                label: _t('chainPath'),
                controller: _ctrls['chainPath']!,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('hstsTitle'),
          icon: Icons.security_rounded,
          child: Column(
            children: [
              _switch(_t('redirect80'), _redirect80, (v) {
                _redirect80 = v;
                _draft.set('redirect80', v);
              }),
              _switch(_t('http2'), _http2, (v) {
                _http2 = v;
                _draft.set('http2', v);
              }),
              _switch(_t('hstsEnabled'), _hstsEnabled, (v) {
                _hstsEnabled = v;
                _draft.set('hstsEnabled', v);
              }),
              const SizedBox(height: 8),
              ToolTextField(
                label: _t('hstsMaxAge'),
                controller: _ctrls['hstsMaxAge']!,
              ),
              _switch(_t('hstsSubdomains'), _hstsSubdomains, (v) {
                _hstsSubdomains = v;
                _draft.set('hstsSubdomains', v);
              }),
              _switch(_t('hstsPreload'), _hstsPreload, (v) {
                _hstsPreload = v;
                _draft.set('hstsPreload', v);
              }),
              _switch(_t('ocsp'), _ocsp, (v) {
                _ocsp = v;
                _draft.set('ocsp', v);
              }),
              const SizedBox(height: 8),
              ToolTextField(
                label: _t('resolver'),
                controller: _ctrls['resolver']!,
              ),
              _switch(_t('mtls'), _mtls, (v) {
                _mtls = v;
                _draft.set('mtls', v);
              }),
              const SizedBox(height: 8),
              ToolTextField(label: _t('mtlsCa'), controller: _ctrls['mtlsCa']!),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (errors.isNotEmpty)
          ToolSection(
            title: _t('errorsTitle'),
            icon: Icons.error_outline_rounded,
            child: Column(
              children: [
                for (final e in errors.toSet())
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: ToolHint(_t(e), tone: ToolHintTone.error),
                  ),
              ],
            ),
          )
        else ...[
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
                        value: 'nginx',
                        label: Text(_t('tabNginx')),
                      ),
                      ButtonSegment(
                        value: 'apache',
                        label: Text(_t('tabApache')),
                      ),
                      ButtonSegment(
                        value: 'verify',
                        label: Text(_t('tabVerify')),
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
