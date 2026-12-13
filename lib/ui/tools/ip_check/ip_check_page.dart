import 'package:flutter/material.dart';

import '../../../core/ipv4.dart';
import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'ip_check.dart';
import 'ip_check_lang.dart';
import 'ip_check_strings.dart';

/// 「IP 属性判断」：判断地址属于哪些特殊网段，以及是否公网可路由。
class IpCheckPage extends StatefulWidget {
  const IpCheckPage({super.key});

  @override
  State<IpCheckPage> createState() => _IpCheckPageState();
}

class _IpCheckPageState extends State<IpCheckPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('ip_check');
  late final TextEditingController _ip = _draft.controller('ip', '192.168.1.1');

  String _t(String key) => toolStr(kIpCheckStrings, key);

  @override
  void dispose() {
    _ip.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _ip.text.trim();
    final address = parseIpv4(text);
    final hits = address == null ? const <String>[] : ipv4RangeIdsOf(address);
    return ToolPage(
      title: toolText(kIpCheckLang).name,
      icon: Icons.shield_outlined,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: ToolTextField(
            controller: _ip,
            hint: _t('hint'),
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
        if (address != null) ...[
          const SizedBox(height: 12),
          ToolResultList(
            title: _t('result'),
            values: [
              ToolValue(
                toolStr(kToolCommon, 'address'),
                hits.isEmpty ? _t('summary') : _t('summaryPrivate'),
                note: hits.isEmpty
                    ? null
                    : hits.map((id) => _t(id)).join(' · '),
              ),
              ToolValue(_t('addressClass'), ipv4Class(address)),
              ToolValue(_t('integer'), '$address'),
              ToolValue(_t('hex'), ipv4Hex(address)),
              ToolValue(_t('binary'), ipv4BinaryGrouped(address)),
            ],
            copyMessage: toolStr(kToolCommon, 'copied'),
          ),
          const SizedBox(height: 12),
          ToolResultList(
            title: _t('ranges'),
            icon: Icons.checklist_rounded,
            values: [
              for (final range in kIpv4Ranges)
                ToolValue(
                  _t(range.id),
                  hits.contains(range.id) ? _t('hit') : _t('miss'),
                  note: ipv4RangeText(range),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
