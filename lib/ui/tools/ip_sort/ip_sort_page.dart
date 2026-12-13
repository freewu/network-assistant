import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'ip_sort.dart';
import 'ip_sort_lang.dart';
import 'ip_sort_strings.dart';

/// 「IP 排序去重」：把一列地址按数值升序排列并去掉重复项。
class IpSortPage extends StatefulWidget {
  const IpSortPage({super.key});

  @override
  State<IpSortPage> createState() => _IpSortPageState();
}

class _IpSortPageState extends State<IpSortPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('ip_sort');
  late final TextEditingController _list = _draft.controller(
    'list',
    '192.168.1.10\n10.0.0.2\n192.168.1.2\n10.0.0.2\n172.16.0.1',
  );

  String _t(String key) => toolStr(kIpSortStrings, key);

  @override
  void dispose() {
    _list.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = sortIpLines(_list.text);
    return ToolPage(
      title: toolText(kIpSortLang).name,
      icon: Icons.sort_by_alpha_rounded,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: ToolTextArea(
            controller: _list,
            hint: _t('hint'),
            onChanged: (_) => setState(() {}),
            minLines: 6,
          ),
        ),
        const SizedBox(height: 10),
        if (result.sorted.isEmpty)
          ToolHint(_t('empty'))
        else ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  toolStrF(kIpSortStrings, 'summary', [
                    result.sorted.length + result.duplicates,
                    result.sorted.length,
                  ]),
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              if (result.duplicates > 0)
                Text(
                  toolStrF(kIpSortStrings, 'duplicates', [result.duplicates]),
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              TextButton.icon(
                onPressed: () => copyToolText(
                  context,
                  ipSortAsText(result),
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
          if (result.invalid.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: ToolHint(
                toolStrF(kIpSortStrings, 'invalid', [result.invalid.length]),
                tone: ToolHintTone.error,
              ),
            ),
          const SizedBox(height: 8),
          ToolResultList(
            title: _t('result'),
            icon: Icons.sort_by_alpha_rounded,
            values: [
              for (final (index, entry) in result.sorted.indexed)
                ToolValue('${index + 1}', entry.label),
            ],
            copyMessage: toolStr(kToolCommon, 'copied'),
          ),
          const SizedBox(height: 8),
          ToolHint(_t('ascending')),
        ],
      ],
    );
  }
}
