import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'vlsm.dart';
import 'vlsm_lang.dart';
import 'vlsm_strings.dart';

/// 「VLSM 规划」：按需求主机数从大到小分配子网，尽量减少地址浪费。
class VlsmPage extends StatefulWidget {
  const VlsmPage({super.key});

  @override
  State<VlsmPage> createState() => _VlsmPageState();
}

class _VlsmPageState extends State<VlsmPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('vlsm');
  late final TextEditingController _base = _draft.controller(
    'base',
    '10.0.0.0/22',
  );
  late final TextEditingController _demands = _draft.controller(
    'demands',
    '办公区 200\n研发 100\n会议室 50\n服务器 20',
  );

  String _t(String key) => toolStr(kVlsmStrings, key);

  @override
  void dispose() {
    _base.dispose();
    _demands.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseText = _base.text.trim();
    final result = planVlsm(baseText: baseText, requirements: _demands.text);
    final baseInvalid = baseText.isNotEmpty && result == null;
    return ToolPage(
      title: toolText(kVlsmLang).name,
      icon: Icons.splitscreen_rounded,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: Column(
            children: [
              ToolTextField(
                label: toolStr(kToolCommon, 'network'),
                controller: _base,
                hint: _t('baseHint'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              ToolTextArea(
                label: _t('requirements'),
                controller: _demands,
                hint: _t('requirementsHint'),
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (baseText.isEmpty)
          ToolHint(toolStr(kToolCommon, 'emptyHint'))
        else if (baseInvalid)
          ToolHint(_t('baseError'), tone: ToolHintTone.error)
        else if (result != null) ...[
          if (result.entries.isEmpty) ToolHint(_t('empty')),
          if (result.overflow.isNotEmpty)
            ToolHint(
              toolStrF(kVlsmStrings, 'overflow', [result.overflow.length]),
              tone: ToolHintTone.warning,
            ),
          if (result.invalid.isNotEmpty)
            ToolHint(
              toolStrF(kVlsmStrings, 'invalid', [result.invalid.length]),
              tone: ToolHintTone.error,
            ),
        ],
        if (result != null && result.entries.isNotEmpty) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  toolStrF(kVlsmStrings, 'summary', [
                    result.entries.length,
                    result.freeAddresses,
                  ]),
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => copyToolText(
                  context,
                  vlsmAsText(result),
                  toolStr(kToolCommon, 'copied'),
                ),
                icon: const Icon(Icons.copy_all_rounded, size: 15),
                label: Text(_t('copyAll')),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  textStyle: const TextStyle(fontSize: 11.5),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ToolResultList(
            title: _t('result'),
            icon: Icons.splitscreen_rounded,
            values: [
              for (final entry in result.entries)
                ToolValue(
                  entry.name,
                  entry.subnet.label,
                  note: '${entry.rangeText} · ${entry.hosts}',
                ),
            ],
            copyMessage: toolStr(kToolCommon, 'copied'),
          ),
        ],
      ],
    );
  }
}
