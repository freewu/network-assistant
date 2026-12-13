import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import '../widgets/tool_select.dart';
import 'route_priority.dart';
import 'route_priority_lang.dart';
import 'route_priority_strings.dart';

/// 「路由优先级」：华为优先级与思科管理距离（AD）对照表。
class RoutePriorityPage extends StatefulWidget {
  const RoutePriorityPage({super.key});

  @override
  State<RoutePriorityPage> createState() => _RoutePriorityPageState();
}

class _RoutePriorityPageState extends State<RoutePriorityPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('route_priority');
  late RouteVendor _vendor =
      _draft.enumOf('vendor', RouteVendor.values) ?? RouteVendor.huawei;

  String _t(String key) => toolStr(kRoutePriorityStrings, key);

  @override
  Widget build(BuildContext context) {
    final rows = routeDistancesFor(_vendor);
    return ToolPage(
      title: toolText(kRoutePriorityLang).name,
      icon: Icons.sort_rounded,
      children: [
        ToolSection(
          title: _t('vendor'),
          icon: Icons.tune_rounded,
          child: ToolSelect<RouteVendor>(
            value: _vendor,
            items: RouteVendor.values,
            labelOf: (vendor) => switch (vendor) {
              RouteVendor.huawei => _t('huawei'),
              RouteVendor.cisco => _t('cisco'),
            },
            onChanged: (vendor) {
              setState(() => _vendor = vendor);
              _draft.setEnum('vendor', vendor);
            },
          ),
        ),
        const SizedBox(height: 12),
        ToolResultList(
          title: _t('table'),
          icon: Icons.format_list_numbered_rounded,
          values: [
            for (final row in rows)
              ToolValue(_t(row.id), '${row.valueFor(_vendor) ?? _t('na')}'),
          ],
          copyMessage: toolStr(kToolCommon, 'copied'),
        ),
        const SizedBox(height: 10),
        ToolHint(_t('note')),
        const SizedBox(height: 6),
        ToolHint(_t('maskNote')),
      ],
    );
  }
}
