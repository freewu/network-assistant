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
import 'acl_tool.dart';
import 'acl_tool_lang.dart';
import 'acl_tool_strings.dart';

/// 「ACL 规则助手」：解析 ACL 规则、检查冲突，并生成设备配置参考。
class AclToolPage extends StatefulWidget {
  const AclToolPage({super.key});

  @override
  State<AclToolPage> createState() => _AclToolPageState();
}

class _AclToolPageState extends State<AclToolPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('acl_tool');
  late final TextEditingController _text = _draft.controller(
    'text',
    kAclSample,
  );
  late String _vendor = _draft.text('vendor') ?? 'cisco';

  String _t(String key) => toolStr(kAclToolStrings, key);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = parseAcl(_text.text);
    final config = buildAclConfig(result.rules, _vendor);
    return ToolPage(
      title: toolText(kAclToolLang).name,
      icon: Icons.shield_outlined,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: ToolTextArea(
            controller: _text,
            minLines: 6,
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _Chip(label: '${_t('rules')}: ${result.rules.length}'),
            _Chip(
              label: '${_t('errors')}: ${result.errors.length}',
              color: result.errors.isNotEmpty ? AppColors.warning : null,
            ),
            _Chip(
              label: '${_t('conflicts')}: ${result.conflicts.length}',
              color: result.conflicts.isNotEmpty
                  ? AppColors.error
                  : AppColors.tertiary,
            ),
          ],
        ),
        const SizedBox(height: 10),
        ToolTable(
          title: _t('rulesTitle'),
          icon: Icons.shield_outlined,
          headers: [
            _t('line'),
            _t('action'),
            _t('protocol'),
            _t('src'),
            _t('dst'),
            _t('port'),
          ],
          flex: const [1, 2, 2, 4, 4, 2],
          rows: [
            for (final rule in result.rules)
              [
                ToolCell('${rule.line}', mono: true),
                ToolCell(
                  rule.actionText,
                  color: rule.action == AclAction.permit
                      ? AppColors.tertiary
                      : AppColors.error,
                ),
                ToolCell(rule.protocol, mono: true),
                ToolCell(rule.src.cidr ?? rule.src.text, mono: true),
                ToolCell(rule.dst.cidr ?? rule.dst.text, mono: true),
                ToolCell(
                  rule.port != null
                      ? '${rule.portOp ?? ''} ${rule.port}'.trim()
                      : '—',
                  mono: true,
                ),
              ],
          ],
        ),
        const SizedBox(height: 10),
        if (result.conflicts.isEmpty)
          ToolHint(_t('conflictNone'), icon: Icons.check_circle_outline_rounded)
        else
          ToolHint(
            toolStrF(kAclToolStrings, 'conflictFound', [
              result.conflicts.length,
            ]),
            tone: ToolHintTone.error,
          ),
        for (final conflict in result.conflicts)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: ToolHint(
              toolStrF(kAclToolStrings, 'conflictLine', [
                conflict.a,
                conflict.b,
                _t(conflict.reasonKey),
              ]),
              tone: ToolHintTone.error,
            ),
          ),
        for (final error in result.errors)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: ToolHint(
              toolStrF(kAclToolStrings, 'errorLine', [
                error.line,
                error.args.isEmpty
                    ? _t(error.messageKey)
                    : toolStrF(kAclToolStrings, error.messageKey, error.args),
              ]),
              tone: ToolHintTone.warning,
            ),
          ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('configTitle'),
          icon: Icons.router_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolSelect<String>(
                label: _t('vendor'),
                value: _vendor,
                items: const ['cisco', 'huawei'],
                labelOf: (value) =>
                    value == 'cisco' ? _t('cisco') : _t('huawei'),
                onChanged: (value) {
                  _draft.set('vendor', value);
                  setState(() => _vendor = value);
                },
              ),
              const SizedBox(height: 10),
              if (config.isEmpty)
                ToolHint(_t('configEmpty'), tone: ToolHintTone.warning)
              else ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: SelectableText(
                    config,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: AppColors.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () =>
                        copyToolText(context, config, _t('copiedConfig')),
                    icon: const Icon(Icons.copy_all_rounded, size: 15),
                    label: Text(_t('copyConfig')),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effective = color ?? AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: effective.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: effective,
        ),
      ),
    );
  }
}
