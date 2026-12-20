import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import 'sysctl_gen.dart';
import 'sysctl_gen_lang.dart';
import 'sysctl_gen_strings.dart';

/// 「Sysctl 参数生成器」：按场景挑选内核参数并生成配置。
class SysctlGenPage extends StatefulWidget {
  const SysctlGenPage({super.key});

  @override
  State<SysctlGenPage> createState() => _SysctlGenPageState();
}

class _SysctlGenPageState extends State<SysctlGenPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('sysctl_gen');
  final Map<String, String> _selected = <String, String>{};
  final Map<String, TextEditingController> _controllers =
      <String, TextEditingController>{};
  late SysctlGroup _group = SysctlGroup.values.firstWhere(
    (g) => g.name == (_draft.text('group') ?? 'net'),
    orElse: () => SysctlGroup.net,
  );
  bool _loaded = false;

  String _t(String key) => toolStr(kSysctlGenStrings, key);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final saved = _draft.text('selected');
    if (saved != null && saved.isNotEmpty) {
      for (final line in saved.split('\n')) {
        final idx = line.indexOf('=');
        if (idx <= 0) continue;
        _selected[line.substring(0, idx)] = line.substring(idx + 1);
      }
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _persist() {
    _draft.set(
      'selected',
      _selected.entries.map((e) => '${e.key}=${e.value}').join('\n'),
    );
  }

  TextEditingController _controllerFor(SysctlParam p) =>
      _controllers.putIfAbsent(
        p.key,
        () => TextEditingController(text: _selected[p.key] ?? p.value),
      );

  void _toggle(SysctlParam p, bool checked) {
    setState(() {
      if (checked) {
        _selected[p.key] = _controllerFor(p).text;
      } else {
        _selected.remove(p.key);
      }
      _persist();
    });
  }

  void _setValue(SysctlParam p, String value) {
    if (!_selected.containsKey(p.key)) return;
    setState(() {
      _selected[p.key] = value;
      _persist();
    });
  }

  @override
  Widget build(BuildContext context) {
    final configText = buildSysctlConfig(_selected, _t);
    final commandText = buildSysctlCommand(_selected);
    final errors = validateSysctlSelection(_selected);
    final visible = kSysctlParams.where((p) => p.group == _group).toList();
    return ToolPage(
      title: toolText(kSysctlGenLang).name,
      icon: Icons.tune_rounded,
      children: [
        ToolSection(
          title: _t('presets'),
          icon: Icons.dashboard_customize_outlined,
          trailing: TextButton(
            onPressed: () => setState(() {
              _selected.clear();
              for (final c in _controllers.values) {
                c.clear();
              }
              _persist();
            }),
            child: Text(_t('clearAll')),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final preset in kSysctlPresets)
                    ActionChip(
                      label: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_t(preset.labelKey)} (${preset.params.length})',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            _t(preset.descKey),
                            style: TextStyle(
                              fontSize: 10.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      onPressed: () => setState(() {
                        final next = applySysctlPreset(_selected, preset);
                        for (final p in kSysctlParams) {
                          if (!next.containsKey(p.key)) continue;
                          _selected[p.key] = next[p.key]!;
                          _controllers[p.key]?.text = next[p.key]!;
                        }
                        _persist();
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _t('presetHint'),
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title:
              '${_t('params')} · '
              '${toolStrF(kSysctlGenStrings, 'selectedCount', [_selected.length])}',
          icon: Icons.list_alt_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final group in kSysctlGroups)
                    ChoiceChip(
                      label: Text(
                        '${_t(kSysctlGroupKeys[group]!)} '
                        '(${kSysctlParams.where((p) => p.group == group).length})',
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      selected: _group == group,
                      onSelected: (_) {
                        _draft.set('group', group.name);
                        setState(() => _group = group);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 8),
              for (final p in visible) _buildParam(p),
            ],
          ),
        ),
        if (errors.isNotEmpty) ...[
          const SizedBox(height: 10),
          ToolHint(
            [
              _t('invalidValues'),
              ...errors.map(
                (e) => '· ${toolStrF(kSysctlGenStrings, e.code, e.args)}',
              ),
            ].join('\n'),
            tone: ToolHintTone.error,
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
              height: 1.5,
              color: AppColors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('commandTitle'),
          icon: Icons.terminal_rounded,
          trailing: TextButton.icon(
            onPressed: () => copyToolText(context, commandText, _t('copied')),
            icon: const Icon(Icons.copy_rounded, size: 15),
            label: Text(_t('copyCommand')),
          ),
          child: SelectableText(
            commandText,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.5,
              color: AppColors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildParam(SysctlParam p) {
    final active = _selected.containsKey(p.key);
    final controller = _controllerFor(p);
    if (!active) {
      controller.text = p.value;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active
                ? AppColors.primary.withValues(alpha: 0.45)
                : AppColors.textSecondary.withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Checkbox(
                  value: active,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: (value) => _toggle(p, value ?? false),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    p.key,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ToolTextField(
              label: active ? p.key : '${p.key} (${p.value})',
              controller: controller,
              enabled: active,
              onChanged: (value) => _setValue(p, value),
            ),
            const SizedBox(height: 4),
            Text(
              _t(p.descKey),
              style: TextStyle(
                fontSize: 11,
                height: 1.45,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
