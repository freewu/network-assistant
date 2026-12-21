import 'package:flutter/material.dart';

import '../../../core/ipv4.dart';
import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'cidr_overlap.dart';
import 'cidr_overlap_lang.dart';
import 'cidr_overlap_strings.dart';

/// 「网段重叠检测」：批量检查一堆 CIDR 之间有没有互相重叠，并按冲突分组。
class CidrOverlapPage extends StatefulWidget {
  const CidrOverlapPage({super.key});

  @override
  State<CidrOverlapPage> createState() => _CidrOverlapPageState();
}

class _CidrOverlapPageState extends State<CidrOverlapPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('cidr_overlap');
  late final TextEditingController _list = _draft.controller(
    'list',
    '10.10.0.0/24\n10.10.0.128/25\n10.20.0.0/16\n10.20.5.0/24\n192.168.1.0/24',
  );

  String _t(String key) => toolStr(kCidrOverlapStrings, key);

  @override
  void dispose() {
    _list.dispose();
    super.dispose();
  }

  String _relationLabel(String relation) => switch (relation) {
    'equal' => _t('equal'),
    'contains' => _t('contains'),
    'contained' => _t('contained'),
    _ => _t('partial'),
  };

  @override
  Widget build(BuildContext context) {
    final report = buildOverlapReport(_list.text);
    return ToolPage(
      title: toolText(kCidrOverlapLang).name,
      icon: Icons.compare_arrows_rounded,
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
        if (report.entries.isEmpty)
          ToolHint(_t('empty'))
        else if (report.hasOverlap)
          ToolHint(
            toolStrF(kCidrOverlapStrings, 'conflict', [
              report.groups.length,
              report.groups.fold<int>(0, (sum, group) => sum + group.length),
            ]),
            tone: ToolHintTone.warning,
          )
        else
          ToolHint(_t('ok'), icon: Icons.check_circle_outline_rounded),
        if (report.invalid.isNotEmpty) ...[
          const SizedBox(height: 6),
          ToolHint(
            toolStrF(kCidrOverlapStrings, 'invalid', [report.invalid.length]),
            tone: ToolHintTone.error,
          ),
        ],
        if (report.entries.isNotEmpty) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${_t('entries')}: ${report.entries.length}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              if (report.hasOverlap)
                TextButton.icon(
                  onPressed: () => copyToolText(
                    context,
                    overlapReportAsText(report),
                    toolStr(kToolCommon, 'copied'),
                  ),
                  icon: const Icon(Icons.copy_all_rounded, size: 15),
                  label: Text(_t('copyReport')),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    textStyle: const TextStyle(fontSize: 11.5),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                ),
            ],
          ),
          if (report.groups.isNotEmpty) ...[
            const SizedBox(height: 6),
            ToolResultList(
              title: _t('result'),
              icon: Icons.warning_amber_rounded,
              values: [
                for (final (index, group) in report.groups.indexed)
                  ToolValue(
                    toolStrF(kCidrOverlapStrings, 'group', [index + 1]),
                    group.map((cidr) => cidr.label).join('  '),
                    note:
                        '${summaryOf(group)} · '
                        '${toolStrF(kCidrOverlapStrings, 'member', [group.length])}',
                  ),
              ],
              copyMessage: toolStr(kToolCommon, 'copied'),
            ),
            const SizedBox(height: 12),
            ToolResultList(
              title: _t('pairs'),
              icon: Icons.link_rounded,
              values: [
                for (final pair in report.pairs)
                  ToolValue(
                    '${pair.a.label} ↔ ${pair.b.label}',
                    _relationLabel(overlapRelation(pair.a, pair.b)),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  /// 一组的覆盖范围（用最小公共同前缀表示）。
  String summaryOf(List<Cidr> group) {
    var network = group.first.network;
    var broadcast = group.first.broadcast;
    for (final cidr in group.skip(1)) {
      if (cidr.network < network) network = cidr.network;
      if (cidr.broadcast > broadcast) broadcast = cidr.broadcast;
    }
    var prefix = 0;
    while (prefix < 32 &&
        (network >> (31 - prefix)) & 1 == (broadcast >> (31 - prefix)) & 1) {
      prefix++;
    }
    return '${formatIpv4(network)}/$prefix';
  }
}
