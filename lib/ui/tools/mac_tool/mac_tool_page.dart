import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'mac_tool.dart';
import 'mac_tool_lang.dart';
import 'mac_tool_strings.dart';

/// 「MAC 地址转换」：四种写法互换，并给出 OUI、管理方式与 EUI-64。
class MacToolPage extends StatefulWidget {
  const MacToolPage({super.key});

  @override
  State<MacToolPage> createState() => _MacToolPageState();
}

class _MacToolPageState extends State<MacToolPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('mac_tool');
  late final TextEditingController _input = _draft.controller(
    'input',
    'aabb.ccdd.eeff',
  );

  String _t(String key) => toolStr(kMacToolStrings, key);

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _input.text.trim();
    final mac = parseMac(text);
    return ToolPage(
      title: toolText(kMacToolLang).name,
      icon: Icons.tag_rounded,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: ToolTextField(
            controller: _input,
            hint: _t('hint'),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 10),
        if (text.isEmpty)
          ToolHint(toolStr(kToolCommon, 'emptyHint'))
        else if (mac == null)
          ToolHint(_t('invalid'), tone: ToolHintTone.error),
        if (mac != null) ...[
          const SizedBox(height: 12),
          ToolResultList(
            title: _t('format'),
            icon: Icons.swap_horiz_rounded,
            values: [
              ToolValue(_t('cisco'), mac.cisco),
              ToolValue(_t('colon'), mac.colon),
              ToolValue(_t('hyphen'), mac.hyphen),
              ToolValue(_t('plain'), mac.plain),
              ToolValue(_t('binary'), mac.binary),
            ],
            copyMessage: toolStr(kToolCommon, 'copied'),
          ),
          const SizedBox(height: 12),
          ToolResultList(
            title: _t('info'),
            icon: Icons.info_outline_rounded,
            values: [
              ToolValue(_t('oui'), mac.oui),
              ToolValue(
                _t('scope'),
                mac.isLocallyAdministered
                    ? _t('scopeLocal')
                    : _t('scopeGlobal'),
              ),
              ToolValue(
                _t('type'),
                mac.isBroadcast
                    ? _t('typeBroadcast')
                    : mac.isMulticast
                    ? _t('typeMulticast')
                    : _t('typeUnicast'),
              ),
            ],
            copyMessage: toolStr(kToolCommon, 'copied'),
          ),
          const SizedBox(height: 12),
          ToolResultList(
            title: _t('eui64'),
            icon: Icons.public_rounded,
            values: [
              ToolValue(_t('linkLocal'), mac.eui64LinkLocal),
              ToolValue(_t('interfaceId'), mac.eui64InterfaceId),
            ],
            copyMessage: toolStr(kToolCommon, 'copied'),
          ),
        ],
      ],
    );
  }
}
