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
import 'systemd_gen.dart';
import 'systemd_gen_lang.dart';
import 'systemd_gen_strings.dart';

/// 「Systemd Unit 生成器」：按表单生成 unit 文件与安装命令。
class SystemdGenPage extends StatefulWidget {
  const SystemdGenPage({super.key});

  @override
  State<SystemdGenPage> createState() => _SystemdGenPageState();
}

class _SystemdGenPageState extends State<SystemdGenPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('systemd_gen');
  final Map<String, TextEditingController> _c = {};

  String _t(String key) => toolStr(kSystemdGenStrings, key);

  TextEditingController _ctl(String field, String fallback) => _c.putIfAbsent(
    field,
    () => _draft.controller(field, _draft.text(field) ?? fallback),
  );

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _get(String field, String fallback) => _draft.text(field) ?? fallback;

  void _set(String field, String value) {
    _draft.set(field, value);
    setState(() {});
  }

  SystemdConfig _current() => SystemdConfig(
    name: _get('name', kDefaultSystemdConfig.name),
    description: _get('description', kDefaultSystemdConfig.description),
    type: _get('type', kDefaultSystemdConfig.type),
    user: _get('user', kDefaultSystemdConfig.user),
    group: _get('group', kDefaultSystemdConfig.group),
    workdir: _get('workdir', kDefaultSystemdConfig.workdir),
    execStart: _get('execStart', kDefaultSystemdConfig.execStart),
    execStop: _get('execStop', kDefaultSystemdConfig.execStop),
    execReload: _get('execReload', kDefaultSystemdConfig.execReload),
    envFile: _get('envFile', kDefaultSystemdConfig.envFile),
    after: _get('after', kDefaultSystemdConfig.after),
    env: _get('env', kDefaultSystemdConfig.env),
    restart: _get('restart', kDefaultSystemdConfig.restart),
    restartSec: _get('restartSec', kDefaultSystemdConfig.restartSec),
    timeoutStopSec: _get(
      'timeoutStopSec',
      kDefaultSystemdConfig.timeoutStopSec,
    ),
    limitNofile: _get('limitNofile', kDefaultSystemdConfig.limitNofile),
    wantedBy: _get('wantedBy', kDefaultSystemdConfig.wantedBy),
  );

  String _typeLabel(String type) {
    switch (type) {
      case 'forking':
        return _t('typeForking');
      case 'oneshot':
        return _t('typeOneshot');
      case 'notify':
        return _t('typeNotify');
      case 'idle':
        return _t('typeIdle');
      default:
        return _t('typeSimple');
    }
  }

  void _applyTemplate(SystemdTemplate tpl) {
    final p = tpl.patch;
    final values = <String, String>{
      'name': p.name,
      'description': p.description,
      'type': p.type,
      'user': p.user,
      'group': p.group,
      'workdir': p.workdir,
      'execStart': p.execStart,
      'execStop': p.execStop,
      'execReload': p.execReload,
      'envFile': p.envFile,
      'after': p.after,
      'env': p.env,
      'restart': p.restart,
      'restartSec': p.restartSec,
      'timeoutStopSec': p.timeoutStopSec,
      'limitNofile': p.limitNofile,
      'wantedBy': p.wantedBy,
    };
    setState(() {
      for (final entry in values.entries) {
        _draft.set(entry.key, entry.value);
        _c[entry.key]?.text = entry.value;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cfg = _current();
    final errors = validateSystemd(cfg);
    final unitText = buildSystemdUnitFile(cfg);
    final installText = buildSystemdInstallCommands(cfg);
    return ToolPage(
      title: toolText(kSystemdGenLang).name,
      icon: Icons.settings_suggest_outlined,
      children: [
        ToolSection(
          title: _t('templates'),
          icon: Icons.dashboard_customize_outlined,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tpl in kSystemdTemplates)
                ActionChip(
                  label: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _t(tpl.labelKey),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        _t(tpl.descKey),
                        style: TextStyle(
                          fontSize: 10.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  onPressed: () => _applyTemplate(tpl),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('basics'),
          icon: Icons.edit_document,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _field('name', kDefaultSystemdConfig.name, _t('serviceName')),
              const SizedBox(height: 8),
              _field(
                'description',
                kDefaultSystemdConfig.description,
                'Description',
              ),
              const SizedBox(height: 8),
              ToolSelect<String>(
                label: 'Type',
                value: kSystemdTypes.contains(cfg.type) ? cfg.type : 'simple',
                items: kSystemdTypes,
                labelOf: _typeLabel,
                onChanged: (v) => _set('type', v),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _field('user', kDefaultSystemdConfig.user, 'User'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field(
                      'group',
                      kDefaultSystemdConfig.group,
                      'Group',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _field(
                'workdir',
                kDefaultSystemdConfig.workdir,
                'WorkingDirectory',
              ),
              const SizedBox(height: 8),
              _field(
                'execStart',
                kDefaultSystemdConfig.execStart,
                _t('execStart'),
              ),
              const SizedBox(height: 8),
              _field(
                'execStop',
                kDefaultSystemdConfig.execStop,
                _t('execStop'),
              ),
              const SizedBox(height: 8),
              _field(
                'execReload',
                kDefaultSystemdConfig.execReload,
                _t('execReload'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('envPolicy'),
          icon: Icons.tune_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _field('envFile', kDefaultSystemdConfig.envFile, _t('envFile')),
              const SizedBox(height: 8),
              _field('after', kDefaultSystemdConfig.after, _t('after')),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ToolSelect<String>(
                      label: 'Restart',
                      value: kSystemdRestarts.contains(cfg.restart)
                          ? cfg.restart
                          : 'on-failure',
                      items: kSystemdRestarts,
                      labelOf: (v) => v,
                      onChanged: (v) => _set('restart', v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field(
                      'restartSec',
                      kDefaultSystemdConfig.restartSec,
                      'RestartSec',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _field(
                      'timeoutStopSec',
                      kDefaultSystemdConfig.timeoutStopSec,
                      'TimeoutStopSec',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field(
                      'limitNofile',
                      kDefaultSystemdConfig.limitNofile,
                      'LimitNOFILE',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ToolSelect<String>(
                label: 'WantedBy',
                value: kSystemdWantedBy.contains(cfg.wantedBy)
                    ? cfg.wantedBy
                    : 'multi-user.target',
                items: kSystemdWantedBy,
                labelOf: (v) => v,
                onChanged: (v) => _set('wantedBy', v),
              ),
              const SizedBox(height: 8),
              ToolTextArea(
                label: _t('env'),
                controller: _ctl('env', kDefaultSystemdConfig.env),
                minLines: 3,
                maxLines: 6,
                onChanged: (v) => _set('env', v),
              ),
            ],
          ),
        ),
        if (errors.isNotEmpty) ...[
          const SizedBox(height: 10),
          ToolHint(
            [_t('errors'), ...errors.map((code) => '· ${_t(code)}')].join('\n'),
            tone: ToolHintTone.error,
          ),
        ],
        const SizedBox(height: 10),
        ToolSection(
          title: _t('unitFile'),
          icon: Icons.description_outlined,
          trailing: TextButton.icon(
            onPressed: () => copyToolText(context, unitText, _t('copied')),
            icon: const Icon(Icons.copy_rounded, size: 15),
            label: Text(_t('copy')),
          ),
          child: SelectableText(
            unitText,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.5,
              color: AppColors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('installCommands'),
          icon: Icons.terminal_rounded,
          trailing: TextButton.icon(
            onPressed: () => copyToolText(context, installText, _t('copied')),
            icon: const Icon(Icons.copy_rounded, size: 15),
            label: Text(_t('copy')),
          ),
          child: SelectableText(
            installText,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.5,
              color: AppColors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('usage'),
          icon: Icons.info_outline_rounded,
          child: ToolResultList(
            title: _t('usage'),
            values: [for (var i = 1; i <= 6; i++) ToolValue('·', _t('tip$i'))],
          ),
        ),
      ],
    );
  }

  Widget _field(String field, String fallback, String label) {
    return ToolTextField(
      label: label,
      controller: _ctl(field, fallback),
      onChanged: (v) => _set(field, v),
    );
  }
}
