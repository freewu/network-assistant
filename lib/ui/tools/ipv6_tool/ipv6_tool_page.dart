import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'ipv6_tool.dart';
import 'ipv6_tool_lang.dart';
import 'ipv6_tool_strings.dart';

/// 「IPv6 工具」：压缩 / 展开、网段、可用范围与地址类型。
class Ipv6ToolPage extends StatefulWidget {
  const Ipv6ToolPage({super.key});

  @override
  State<Ipv6ToolPage> createState() => _Ipv6ToolPageState();
}

class _Ipv6ToolPageState extends State<Ipv6ToolPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('ipv6_tool');
  late final TextEditingController _address = _draft.controller(
    'address',
    '2001:db8::1',
  );
  late final TextEditingController _prefix = _draft.controller('prefix', '64');

  String _t(String key) => toolStr(kIpv6ToolStrings, key);

  @override
  void dispose() {
    _address.dispose();
    _prefix.dispose();
    super.dispose();
  }

  String _kindLabel(String kind) => switch (kind) {
    'loopback' => _t('kindLoopback'),
    'unspecified' => _t('kindUnspecified'),
    'linkLocal' => _t('kindLinkLocal'),
    'uniqueLocal' => _t('kindUniqueLocal'),
    'multicast' => _t('kindMulticast'),
    'documentation' => _t('kindDocumentation'),
    'ipv4Mapped' => _t('kindIpv4Mapped'),
    _ => _t('kindGlobalUnicast'),
  };

  @override
  Widget build(BuildContext context) {
    final addressText = _address.text.trim();
    final prefixText = _prefix.text.trim();
    final summary = Ipv6Summary.fromText(addressText, prefixText);
    final prefixValue = prefixText.isEmpty ? 64 : int.tryParse(prefixText);
    final prefixInvalid =
        addressText.isNotEmpty &&
        summary == null &&
        addressText.isNotEmpty &&
        (prefixValue == null || prefixValue < 0 || prefixValue > 128);
    return ToolPage(
      title: toolText(kIpv6ToolLang).name,
      icon: Icons.public_rounded,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: Column(
            children: [
              ToolTextField(
                label: toolStr(kToolCommon, 'address'),
                controller: _address,
                hint: _t('hint'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              ToolTextField(
                label: toolStr(kToolCommon, 'prefix'),
                controller: _prefix,
                hint: _t('prefixHint'),
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (addressText.isEmpty)
          ToolHint(toolStr(kToolCommon, 'emptyHint'))
        else if (prefixInvalid)
          ToolHint(_t('invalidPrefix'), tone: ToolHintTone.error)
        else if (summary == null)
          ToolHint(_t('invalid'), tone: ToolHintTone.error),
        if (summary != null) ...[
          const SizedBox(height: 12),
          ToolResultList(
            title: _t('address'),
            icon: Icons.public_rounded,
            values: [
              ToolValue(_t('compressed'), summary.compressed),
              ToolValue(_t('full'), summary.full),
              ToolValue(_t('kind'), _kindLabel(summary.kind.id)),
              ToolValue(_t('addressBinary'), summary.binary),
            ],
            copyMessage: toolStr(kToolCommon, 'copied'),
          ),
          const SizedBox(height: 12),
          ToolResultList(
            title: _t('network'),
            icon: Icons.lan_outlined,
            values: [
              ToolValue(
                _t('networkAddress'),
                '${summary.networkCompressed}/${summary.prefix}',
              ),
              ToolValue(_t('networkFull'), summary.networkFull),
              ToolValue(toolStr(kToolCommon, 'mask'), summary.maskText),
              ToolValue(_t('firstUsable'), summary.firstUsable),
              ToolValue(_t('lastUsable'), summary.lastUsable),
              ToolValue(_t('total'), summary.totalText),
              ToolValue(_t('interfaceId'), summary.interfaceId),
            ],
            copyMessage: toolStr(kToolCommon, 'copied'),
          ),
          const SizedBox(height: 10),
          ToolHint(_t('networkNote')),
        ],
      ],
    );
  }
}
