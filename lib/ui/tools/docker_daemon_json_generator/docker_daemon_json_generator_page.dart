import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';

import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import '../widgets/tool_select.dart';
import 'docker_daemon_json_generator.dart';
import 'docker_daemon_json_generator_lang.dart';
import 'docker_daemon_json_generator_strings.dart';

class DockerDaemonJsonGeneratorPage extends StatefulWidget {
  const DockerDaemonJsonGeneratorPage({super.key});

  @override
  State<DockerDaemonJsonGeneratorPage> createState() =>
      _DockerDaemonJsonGeneratorPageState();
}

class _DockerDaemonJsonGeneratorPageState
    extends State<DockerDaemonJsonGeneratorPage>
    with AppAppearanceAware {
  final ToolDraft _draft = ToolDraft('docker_daemon_json_generator');
  int _tab = 0;
  late final Map<String, TextEditingController> _ctrls;

  String _s(String field, String fallback) => _draft.text(field) ?? fallback;

  String _t(String key) => toolStr(kDockerDaemonJsonGeneratorStrings, key);
  String _tf(String key, List<Object?> args) =>
      toolStrF(kDockerDaemonJsonGeneratorStrings, key, args);

  @override
  void initState() {
    super.initState();
    _tab = _draft.integer('tab') ?? 0;
    _ctrls = {
      for (final e in <(String, String)>[
        ('dataRoot', kDefaultDockerInput.dataRoot),
        ('maxSize', kDefaultDockerInput.maxSize),
        ('maxFile', kDefaultDockerInput.maxFile),
        ('bip', ''),
        ('fixedCidr', ''),
        ('addressPoolBase', ''),
        ('addressPoolSize', ''),
        ('registryMirrors', ''),
        ('insecureRegistries', ''),
        ('dns', ''),
        ('dnsSearch', ''),
        ('maxConcurrentDownloads', ''),
        ('maxConcurrentUploads', ''),
        ('metricsAddr', ''),
        ('ulimits', kDefaultDockerInput.ulimits),
      ])
        e.$1: _draft.controller(e.$1, e.$2),
    };
  }

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  DockerDaemonInput _input() => DockerDaemonInput(
    dataRoot: _ctrls['dataRoot']!.text,
    storageDriver: _s('storageDriver', kDefaultDockerInput.storageDriver),
    cgroupDriver: _s('cgroupDriver', kDefaultDockerInput.cgroupDriver),
    logDriver: _s('logDriver', kDefaultDockerInput.logDriver),
    maxSize: _ctrls['maxSize']!.text,
    maxFile: _ctrls['maxFile']!.text,
    liveRestore: _draft.flag('liveRestore', fallback: true),
    bip: _ctrls['bip']!.text,
    fixedCidr: _ctrls['fixedCidr']!.text,
    addressPoolBase: _ctrls['addressPoolBase']!.text,
    addressPoolSize: _ctrls['addressPoolSize']!.text,
    disableBridge: _draft.flag('disableBridge'),
    iptables: _draft.flag('iptables', fallback: true),
    ipForward: _draft.flag('ipForward', fallback: true),
    ipMasq: _draft.flag('ipMasq', fallback: true),
    userlandProxy: _draft.flag('userlandProxy', fallback: true),
    registryMirrors: _ctrls['registryMirrors']!.text,
    insecureRegistries: _ctrls['insecureRegistries']!.text,
    dns: _ctrls['dns']!.text,
    dnsSearch: _ctrls['dnsSearch']!.text,
    maxConcurrentDownloads: _ctrls['maxConcurrentDownloads']!.text,
    maxConcurrentUploads: _ctrls['maxConcurrentUploads']!.text,
    metricsAddr: _ctrls['metricsAddr']!.text,
    noNewPrivileges: _draft.flag('noNewPrivileges'),
    enableUlimits: _draft.flag('enableUlimits'),
    ulimits: _ctrls['ulimits']!.text,
    experimental: _draft.flag('experimental'),
  );

  void _applyPreset(DockerPreset preset) {
    final i = preset.input;
    void put(String key, Object value) {
      _draft.set(key, value);
      final c = _ctrls[key];
      if (c != null) c.text = '$value';
    }

    setState(() {
      put('dataRoot', i.dataRoot);
      put('storageDriver', i.storageDriver);
      put('cgroupDriver', i.cgroupDriver);
      put('logDriver', i.logDriver);
      put('maxSize', i.maxSize);
      put('maxFile', i.maxFile);
      _draft.setFlag('liveRestore', i.liveRestore);
      put('bip', i.bip);
      put('fixedCidr', i.fixedCidr);
      put('addressPoolBase', i.addressPoolBase);
      put('addressPoolSize', i.addressPoolSize);
      _draft.setFlag('disableBridge', i.disableBridge);
      _draft.setFlag('iptables', i.iptables);
      _draft.setFlag('ipForward', i.ipForward);
      _draft.setFlag('ipMasq', i.ipMasq);
      _draft.setFlag('userlandProxy', i.userlandProxy);
      put('registryMirrors', i.registryMirrors);
      put('insecureRegistries', i.insecureRegistries);
      put('dns', i.dns);
      put('dnsSearch', i.dnsSearch);
      put('maxConcurrentDownloads', i.maxConcurrentDownloads);
      put('maxConcurrentUploads', i.maxConcurrentUploads);
      put('metricsAddr', i.metricsAddr);
      _draft.setFlag('noNewPrivileges', i.noNewPrivileges);
      _draft.setFlag('enableUlimits', i.enableUlimits);
      put('ulimits', i.ulimits);
      _draft.setFlag('experimental', i.experimental);
    });
  }

  Widget _switchTile(String label, String key, {bool fallback = false}) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      value: _draft.flag(key, fallback: fallback),
      onChanged: (v) {
        setState(() => _draft.setFlag(key, v));
      },
    );
  }

  Color _riskColor(DockerRiskLevel level) => switch (level) {
    DockerRiskLevel.high => AppColors.error,
    DockerRiskLevel.medium => AppColors.warning,
    DockerRiskLevel.low => AppColors.primary,
  };

  String _riskLabel(DockerRiskLevel level) => switch (level) {
    DockerRiskLevel.high => _t('riskHigh'),
    DockerRiskLevel.medium => _t('riskMedium'),
    DockerRiskLevel.low => _t('riskLow'),
  };

  Widget _badge(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(label, style: TextStyle(color: color, fontSize: 11)),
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

  @override
  Widget build(BuildContext context) {
    final inp = _input();
    final errors = validateDockerDaemon(inp);
    final risks = checkDockerRisks(inp);
    final level = overallDockerRisk(risks);
    final json = buildDockerDaemonJson(inp);
    final deploy = buildDockerDeployCommands(inp);
    final check = buildDockerCheckCommands(inp);
    final content = switch (_tab) {
      0 => json,
      1 => deploy,
      _ => check,
    };
    final title = toolText(kDockerDaemonJsonGeneratorLang).name;

    return ToolPage(
      title: title,
      icon: Icons.settings_applications_rounded,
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
              for (final p in kDockerPresets)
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
          title: _t('logTitle'),
          icon: Icons.storage_rounded,
          child: Column(
            children: [
              ToolTextField(
                label: _t('dataRoot'),
                controller: _ctrls['dataRoot']!,
              ),
              const SizedBox(height: 10),
              ToolSelect<String>(
                label: _t('storageDriver'),
                value: _s('storageDriver', kDefaultDockerInput.storageDriver),
                items: kStorageDrivers,
                labelOf: (v) => switch (v) {
                  '' => _t('storageDefault'),
                  'overlay2' => _t('storageOverlay2'),
                  'btrfs' => _t('storageBtrfs'),
                  'zfs' => _t('storageZfs'),
                  _ => _t('storageVfs'),
                },
                onChanged: (v) =>
                    setState(() => _draft.set('storageDriver', v)),
              ),
              const SizedBox(height: 10),
              ToolSelect<String>(
                label: _t('cgroupDriver'),
                value: _s('cgroupDriver', kDefaultDockerInput.cgroupDriver),
                items: kCgroupDrivers,
                labelOf: (v) => switch (v) {
                  '' => _t('cgroupDefault'),
                  'systemd' => _t('cgroupSystemd'),
                  _ => _t('cgroupCgroupfs'),
                },
                onChanged: (v) => setState(() => _draft.set('cgroupDriver', v)),
              ),
              const SizedBox(height: 10),
              ToolSelect<String>(
                label: _t('logDriver'),
                value: _s('logDriver', kDefaultDockerInput.logDriver),
                items: kLogDrivers,
                labelOf: (v) => switch (v) {
                  'json-file' => _t('logJsonFile'),
                  'local' => _t('logLocal'),
                  'journald' => _t('logJournald'),
                  'syslog' => _t('logSyslog'),
                  _ => _t('logNone'),
                },
                onChanged: (v) => setState(() => _draft.set('logDriver', v)),
              ),
              const SizedBox(height: 10),
              ToolTextField(
                label: _t('maxSize'),
                controller: _ctrls['maxSize']!,
              ),
              const SizedBox(height: 10),
              ToolTextField(
                label: _t('maxFile'),
                controller: _ctrls['maxFile']!,
              ),
              _switchTile(_t('liveRestore'), 'liveRestore', fallback: true),
              ToolHint(_t('logHint')),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('netTitle'),
          icon: Icons.lan_rounded,
          child: Column(
            children: [
              ToolTextField(label: _t('bip'), controller: _ctrls['bip']!),
              const SizedBox(height: 10),
              ToolTextField(
                label: _t('fixedCidr'),
                controller: _ctrls['fixedCidr']!,
              ),
              const SizedBox(height: 10),
              ToolTextField(
                label: _t('poolBase'),
                controller: _ctrls['addressPoolBase']!,
              ),
              const SizedBox(height: 10),
              ToolTextField(
                label: _t('poolSize'),
                controller: _ctrls['addressPoolSize']!,
              ),
              _switchTile(_t('disableBridge'), 'disableBridge'),
              _switchTile(_t('iptables'), 'iptables', fallback: true),
              _switchTile(_t('ipForward'), 'ipForward', fallback: true),
              _switchTile(_t('ipMasq'), 'ipMasq', fallback: true),
              _switchTile(_t('userlandProxy'), 'userlandProxy', fallback: true),
              const SizedBox(height: 10),
              ToolTextArea(
                label: _t('registryMirrors'),
                controller: _ctrls['registryMirrors']!,
              ),
              const SizedBox(height: 10),
              ToolTextArea(
                label: _t('insecureRegistries'),
                controller: _ctrls['insecureRegistries']!,
              ),
              const SizedBox(height: 10),
              ToolTextField(label: _t('dns'), controller: _ctrls['dns']!),
              const SizedBox(height: 10),
              ToolTextField(
                label: _t('dnsSearch'),
                controller: _ctrls['dnsSearch']!,
              ),
              const SizedBox(height: 10),
              ToolHint(_t('netHint')),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('resourceTitle'),
          icon: Icons.tune_rounded,
          child: Column(
            children: [
              ToolTextField(
                label: _t('maxDownloads'),
                controller: _ctrls['maxConcurrentDownloads']!,
              ),
              const SizedBox(height: 10),
              ToolTextField(
                label: _t('maxUploads'),
                controller: _ctrls['maxConcurrentUploads']!,
              ),
              const SizedBox(height: 10),
              ToolTextField(
                label: _t('metricsAddr'),
                controller: _ctrls['metricsAddr']!,
              ),
              _switchTile(_t('noNewPrivileges'), 'noNewPrivileges'),
              _switchTile(_t('enableUlimits'), 'enableUlimits'),
              ToolTextField(
                label: 'default-ulimits (Soft:Hard)',
                controller: _ctrls['ulimits']!,
              ),
              _switchTile(_t('experimental'), 'experimental'),
              const SizedBox(height: 8),
              ToolHint(_t('resourceHint1')),
              const SizedBox(height: 6),
              ToolHint(_t('resourceHint2')),
              const SizedBox(height: 6),
              ToolHint(_t('resourceHint3')),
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
              label: Text(_tab == 0 ? _t('copyConfig') : _t('copyCommands')),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<int>(
                    segments: [
                      ButtonSegment(value: 0, label: Text(_t('tabJson'))),
                      ButtonSegment(value: 1, label: Text(_t('tabDeploy'))),
                      ButtonSegment(value: 2, label: Text(_t('tabCheck'))),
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
                if (_tab == 0) ...[
                  const SizedBox(height: 8),
                  ToolResultList(
                    title: _t('saveTo'),
                    values: [ToolValue(_t('saveTo'), content)],
                    copyMessage: _t('copied'),
                  ),
                  const SizedBox(height: 8),
                  ToolHint(_t('jsonHint')),
                ],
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
                    _badge(_riskLabel(level), _riskColor(level)),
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
                          _badge(_riskLabel(r.level), _riskColor(r.level)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              r.args.isEmpty ? _t(r.key) : _tf(r.key, r.args),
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
