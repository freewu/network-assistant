import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'vlan_planner.dart';
import 'vlan_planner_lang.dart';
import 'vlan_planner_strings.dart';

/// 「VLAN 地址规划」：按每 VLAN 主机数把大网段顺序切分，并给出网关。
class VlanPlannerPage extends StatefulWidget {
  const VlanPlannerPage({super.key});

  @override
  State<VlanPlannerPage> createState() => _VlanPlannerPageState();
}

class _VlanPlannerPageState extends State<VlanPlannerPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('vlan_planner');
  late final TextEditingController _base = _draft.controller(
    'base',
    '10.10.0.0/16',
  );
  late final TextEditingController _start = _draft.controller('start', '10');
  late final TextEditingController _count = _draft.controller('count', '8');
  late final TextEditingController _hosts = _draft.controller('hosts', '200');
  late final TextEditingController _name = _draft.controller('name', 'VLAN');

  String _t(String key) => toolStr(kVlanPlannerStrings, key);

  @override
  void dispose() {
    _base.dispose();
    _start.dispose();
    _count.dispose();
    _hosts.dispose();
    _name.dispose();
    super.dispose();
  }

  int _int(TextEditingController controller, int fallback) =>
      int.tryParse(controller.text.trim()) ?? fallback;

  @override
  Widget build(BuildContext context) {
    final baseText = _base.text.trim();
    final startVlan = _int(_start, 10);
    final vlanCount = _int(_count, 8);
    final hosts = _int(_hosts, 200);
    final namePrefix = _name.text.trim();
    final vlanRangeOk = startVlan >= 1 && startVlan + vlanCount - 1 <= 4094;
    final plan = vlanRangeOk && baseText.isNotEmpty
        ? planVlans(
            baseText: baseText,
            startVlan: startVlan,
            vlanCount: vlanCount,
            hostsPerVlan: hosts,
            namePrefix: namePrefix.isEmpty ? 'VLAN' : namePrefix,
          )
        : null;
    final baseInvalid =
        baseText.isNotEmpty &&
        planVlans(
              baseText: baseText,
              startVlan: 1,
              vlanCount: 1,
              hostsPerVlan: 2,
            ) ==
            null;

    final hints = <Widget>[
      if (baseText.isEmpty)
        ToolHint(toolStr(kToolCommon, 'emptyHint'))
      else if (baseInvalid)
        ToolHint(_t('baseError'), tone: ToolHintTone.error)
      else if (!vlanRangeOk)
        ToolHint(_t('vlanRange'), tone: ToolHintTone.error)
      else if (plan == null)
        ToolHint(_t('hostsError'), tone: ToolHintTone.error)
      else if (plan.overflow)
        ToolHint(
          toolStrF(kVlanPlannerStrings, 'overflow', [plan.entries.length]),
          tone: ToolHintTone.warning,
        ),
    ];

    return ToolPage(
      title: toolText(kVlanPlannerLang).name,
      icon: Icons.view_week_rounded,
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
              Row(
                children: [
                  Expanded(
                    child: ToolNumberField(
                      label: _t('startVlan'),
                      controller: _start,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ToolNumberField(
                      label: _t('vlanCount'),
                      controller: _count,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ToolNumberField(
                      label: _t('hostsPerVlan'),
                      controller: _hosts,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ToolTextField(
                      label: _t('namePrefix'),
                      controller: _name,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ...hints,
        if (plan != null && plan.entries.isNotEmpty) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  toolStrF(kVlanPlannerStrings, 'summary', [
                    plan.requiredPrefix,
                    plan.perVlanHosts,
                    plan.entries.length,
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
                  vlanPlanAsText(plan),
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
            icon: Icons.view_week_rounded,
            values: [
              for (final entry in plan.entries)
                ToolValue(
                  '${entry.vlanId} · ${entry.name}',
                  '${entry.subnet.networkText}/${entry.subnet.prefix}',
                  note:
                      '${_t('gateway')} ${entry.gatewayText} · '
                      '${entry.usable}',
                ),
            ],
            copyMessage: toolStr(kToolCommon, 'copied'),
          ),
        ],
      ],
    );
  }
}
