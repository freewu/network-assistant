import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'route_sum.dart';
import 'route_sum_lang.dart';
import 'route_sum_strings.dart';

/// 「路由汇总」：把一组明细网段合成一条最小汇总路由，并给出精简后的明细。
class RouteSumPage extends StatefulWidget {
  const RouteSumPage({super.key});

  @override
  State<RouteSumPage> createState() => _RouteSumPageState();
}

class _RouteSumPageState extends State<RouteSumPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('route_sum');
  late final TextEditingController _routes = _draft.controller(
    'routes',
    '10.1.0.0/24\n10.1.1.0/24\n10.1.2.0/24\n10.1.3.0/24',
  );

  String _t(String key) => toolStr(kRouteSumStrings, key);

  @override
  void dispose() {
    _routes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = summarizeRoutes(_routes.text);
    final summary = result.summary;
    return ToolPage(
      title: toolText(kRouteSumLang).name,
      icon: Icons.merge_rounded,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: ToolTextArea(
            controller: _routes,
            hint: _t('hint'),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 10),
        if (summary == null)
          ToolHint(_t('empty'))
        else ...[
          if (!result.exact)
            ToolHint(
              toolStrF(kRouteSumStrings, 'notExact', [result.extra]),
              tone: ToolHintTone.warning,
            )
          else
            ToolHint(_t('exact'), icon: Icons.check_circle_outline_rounded),
        ],
        if (result.invalid.isNotEmpty) ...[
          const SizedBox(height: 6),
          ToolHint(
            toolStrF(kRouteSumStrings, 'invalid', [result.invalid.length]),
            tone: ToolHintTone.error,
          ),
        ],
        if (summary != null) ...[
          const SizedBox(height: 12),
          ToolResultList(
            title: _t('result'),
            icon: Icons.merge_rounded,
            trailing: TextButton.icon(
              onPressed: () => copyToolText(
                context,
                routeSummaryAsText(result),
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
            values: [
              ToolValue(
                _t('summaryRoute'),
                summary.label,
                note: '${toolStr(kToolCommon, 'hosts')}: ${result.covered}',
              ),
              ToolValue(
                _t('collapse'),
                '${result.collapsed.length} / ${result.parsed.length}',
                note: result.collapsed.map((cidr) => cidr.label).join('  '),
              ),
            ],
            copyMessage: toolStr(kToolCommon, 'copied'),
          ),
          const SizedBox(height: 8),
          ToolHint(_t('note')),
        ],
      ],
    );
  }
}
