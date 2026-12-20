import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_select.dart';
import 'config_generator.dart';
import 'config_generator_lang.dart';
import 'config_generator_strings.dart';

/// 「路由配置生成」：按厂商与类型生成设备配置模板。
class ConfigGeneratorPage extends StatefulWidget {
  const ConfigGeneratorPage({super.key});

  @override
  State<ConfigGeneratorPage> createState() => _ConfigGeneratorPageState();
}

class _ConfigGeneratorPageState extends State<ConfigGeneratorPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('config_generator');
  late final TextEditingController _hostname = _draft.controller(
    'hostname',
    'R1',
  );
  late String _device =
      kConfigDevices.any((d) => d.key == _draft.text('device'))
      ? _draft.text('device')!
      : 'cisco-router';
  late String _type = kConfigTypes.any((c) => c.key == _draft.text('type'))
      ? _draft.text('type')!
      : 'basic';

  String _t(String key) => toolStr(kConfigGeneratorStrings, key);

  @override
  void dispose() {
    _hostname.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = generateConfig(_device, _type, _hostname.text);
    return ToolPage(
      title: toolText(kConfigGeneratorLang).name,
      icon: Icons.settings_applications_outlined,
      children: [
        ToolSection(
          title: toolText(kConfigGeneratorLang).name,
          icon: Icons.tune_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolSelect<String>(
                label: _t('deviceType'),
                value: _device,
                items: kConfigDevices.map((d) => d.key).toList(),
                labelOf: (key) {
                  final item = kConfigDevices.firstWhere((d) => d.key == key);
                  return _t(item.labelKey);
                },
                onChanged: (value) {
                  _draft.set('device', value);
                  setState(() => _device = value);
                },
              ),
              const SizedBox(height: 8),
              ToolSelect<String>(
                label: _t('configType'),
                value: _type,
                items: kConfigTypes.map((c) => c.key).toList(),
                labelOf: (key) {
                  final item = kConfigTypes.firstWhere((c) => c.key == key);
                  return _t(item.labelKey);
                },
                onChanged: (value) {
                  _draft.set('type', value);
                  setState(() => _type = value);
                },
              ),
              const SizedBox(height: 8),
              ToolTextField(
                label: _t('hostname'),
                controller: _hostname,
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('generated'),
          icon: Icons.description_outlined,
          trailing: TextButton.icon(
            onPressed: () => copyToolText(context, config, _t('copied')),
            icon: const Icon(Icons.copy_rounded, size: 15),
            label: Text(_t('copyConfig')),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SelectableText(
                config,
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.5,
                  color: AppColors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _t('note'),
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
}
