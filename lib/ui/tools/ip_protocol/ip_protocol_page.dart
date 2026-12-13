import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'ip_protocol.dart';
import 'ip_protocol_lang.dart';
import 'ip_protocol_strings.dart';

/// 「IP 协议号」：常用协议号对照表，可按数字或名称搜索。
class IpProtocolPage extends StatefulWidget {
  const IpProtocolPage({super.key});

  @override
  State<IpProtocolPage> createState() => _IpProtocolPageState();
}

class _IpProtocolPageState extends State<IpProtocolPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('ip_protocol');
  late final TextEditingController _search = _draft.controller('search', '');

  String _t(String key) => toolStr(kIpProtocolStrings, key);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = searchIpProtocols(_search.text);
    return ToolPage(
      title: toolText(kIpProtocolLang).name,
      icon: Icons.tag_rounded,
      children: [
        ToolSection(
          title: _t('search'),
          icon: Icons.search_rounded,
          child: ToolTextField(
            controller: _search,
            hint: _t('searchHint'),
            monospace: false,
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 10),
        if (results.isEmpty)
          ToolHint(_t('empty'), tone: ToolHintTone.warning)
        else
          ToolResultList(
            title: _t('list'),
            icon: Icons.tag_rounded,
            trailing: Text(
              toolStrF(kIpProtocolStrings, 'count', [results.length]),
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
            values: [
              for (final protocol in results)
                ToolValue(
                  '${protocol.number}',
                  protocol.nameFor(appLanguage),
                  note: protocol.note,
                ),
            ],
            copyMessage: toolStr(kToolCommon, 'copied'),
          ),
        const SizedBox(height: 10),
        ToolHint(_t('note')),
      ],
    );
  }
}
