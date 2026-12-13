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
import 'subnet_sheet.dart';
import 'subnet_sheet_lang.dart';
import 'subnet_sheet_strings.dart';

/// 「子网速查表」：以某个地址为参照，列出 1 ~ 32 位前缀对应的掩码、网段与主机数。
class SubnetSheetPage extends StatefulWidget {
  const SubnetSheetPage({super.key});

  @override
  State<SubnetSheetPage> createState() => _SubnetSheetPageState();
}

class _SubnetSheetPageState extends State<SubnetSheetPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('subnet_sheet');
  late final TextEditingController _ip = _draft.controller(
    'ip',
    '192.168.1.10',
  );

  String _t(String key) => toolStr(kSubnetSheetStrings, key);

  @override
  void dispose() {
    _ip.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _ip.text.trim();
    final address = parseIpv4(text);
    final rows = address == null ? const <SheetRow>[] : subnetSheet(address);
    return ToolPage(
      title: toolText(kSubnetSheetLang).name,
      icon: Icons.table_chart_rounded,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: ToolTextField(
            controller: _ip,
            hint: _t('ipHint'),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 10),
        if (text.isEmpty)
          ToolHint(toolStr(kToolCommon, 'emptyHint'))
        else if (address == null)
          ToolHint(
            toolStr(kToolCommon, 'invalidAddress'),
            tone: ToolHintTone.error,
          ),
        const SizedBox(height: 4),
        ToolHint(_t('hint')),
        if (rows.isNotEmpty) ...[
          const SizedBox(height: 12),
          ToolResultList(
            title: _t('table'),
            icon: Icons.developer_board_rounded,
            trailing: TextButton.icon(
              onPressed: () => copyToolText(
                context,
                subnetSheetAsText(rows),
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
              for (final row in rows)
                ToolValue(
                  row.maskText,
                  '/${row.prefix}   ${row.networkText}',
                  note: '${row.rangeText} · ${row.usable}',
                ),
            ],
            copyMessage: toolStr(kToolCommon, 'copied'),
          ),
        ],
      ],
    );
  }
}
