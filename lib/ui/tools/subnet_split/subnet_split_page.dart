import 'package:flutter/material.dart';

import '../../../core/ipv4.dart';
import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import 'subnet_split.dart';
import 'subnet_split_lang.dart';
import 'subnet_split_strings.dart';

/// 「子网划分」：把一个大网段按新前缀等分成若干子网。
class SubnetSplitPage extends StatefulWidget {
  const SubnetSplitPage({super.key});

  @override
  State<SubnetSplitPage> createState() => _SubnetSplitPageState();
}

class _SubnetSplitPageState extends State<SubnetSplitPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('subnet_split');
  late final TextEditingController _base = _draft.controller(
    'base',
    '192.168.0.0/22',
  );
  late final TextEditingController _prefix = _draft.controller('prefix', '26');

  String _t(String key) => toolStr(kSubnetSplitStrings, key);

  @override
  void dispose() {
    _base.dispose();
    _prefix.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseText = _base.text.trim();
    final prefixText = _prefix.text.trim();
    final base = parseCidr(baseText);
    final prefix = parseMask(prefixText);
    final split = splitSubnet(baseText, prefixText);

    final hints = <Widget>[
      if (baseText.isEmpty || prefixText.isEmpty)
        ToolHint(toolStr(kToolCommon, 'emptyHint'))
      else if (base == null)
        ToolHint(_t('baseError'), tone: ToolHintTone.error)
      else if (prefix == null || prefix <= base.prefix)
        ToolHint(_t('prefixError'), tone: ToolHintTone.error),
    ];

    return ToolPage(
      title: toolText(kSubnetSplitLang).name,
      icon: Icons.call_split_rounded,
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
              ToolTextField(
                label: _t('newPrefix'),
                controller: _prefix,
                hint: _t('newPrefixHint'),
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ...hints,
        if (split != null) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  toolStrF(kSubnetSplitStrings, 'summary', [
                    split.count,
                    split.hostsPerSubnet,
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
                  subnetSplitAsText(split),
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
          if (split.truncated) ...[
            ToolHint(
              toolStrF(kSubnetSplitStrings, 'truncated', [kSubnetSplitMaxRows]),
              tone: ToolHintTone.warning,
            ),
            const SizedBox(height: 6),
          ],
          ToolSection(
            title: _t('result'),
            icon: Icons.grid_view_rounded,
            child: Column(
              children: [
                for (final (index, subnet) in split.subnets.indexed)
                  _SubnetRow(index: index + 1, subnet: subnet),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _SubnetRow extends StatelessWidget {
  const _SubnetRow({required this.index, required this.subnet});

  final int index;
  final Cidr subnet;

  @override
  Widget build(BuildContext context) {
    final first = subnet.prefix >= 31 ? subnet.network : subnet.network + 1;
    final last = subnet.prefix >= 31 ? subnet.broadcast : subnet.broadcast - 1;
    final hosts = usableHosts(subnet.prefix);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onLongPress: () =>
          copyToolText(context, subnet.label, toolStr(kToolCommon, 'copied')),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Row(
          children: [
            SizedBox(
              width: 34,
              child: Text(
                '$index',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            SizedBox(
              width: 132,
              child: Text(
                subnet.label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
            Expanded(
              child: Text(
                '${formatIpv4(first)} - ${formatIpv4(last)}',
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            SizedBox(
              width: 42,
              child: Text(
                '$hosts',
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
