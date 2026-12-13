import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'ip_calc.dart';
import 'ip_calc_lang.dart';
import 'ip_calc_strings.dart';

/// 「子网计算器」：输入 IP 与掩码（前缀或点分写法），算出网络地址、
/// 广播地址、可用范围等一整组结果。
class IpCalcPage extends StatefulWidget {
  const IpCalcPage({super.key});

  @override
  State<IpCalcPage> createState() => _IpCalcPageState();
}

class _IpCalcPageState extends State<IpCalcPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('ip_calc');
  late final TextEditingController _address = _draft.controller(
    'address',
    '192.168.1.10',
  );
  late final TextEditingController _mask = _draft.controller('mask', '24');

  ToolStrings get _s => kIpCalcStrings;
  String _t(String key) => toolStr(_s, key);

  @override
  void dispose() {
    _address.dispose();
    _mask.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final common = kToolCommon;
    final summary = SubnetSummary.fromText(_address.text, _mask.text);
    final addressEmpty = _address.text.trim().isEmpty;
    final maskEmpty = _mask.text.trim().isEmpty;
    final addressInvalid =
        !addressEmpty && SubnetSummary.fromText(_address.text, '24') == null;
    final maskInvalid = !maskEmpty && summary == null && !addressInvalid;

    final hints = <Widget>[
      if (addressEmpty || maskEmpty)
        ToolHint(toolStr(common, 'emptyHint'))
      else if (addressInvalid)
        ToolHint(toolStr(common, 'invalidAddress'), tone: ToolHintTone.error)
      else if (maskInvalid)
        ToolHint(toolStr(common, 'invalidMask'), tone: ToolHintTone.error)
      else if (summary != null) ...[
        if (summary.prefix == 31) ToolHint(_t('pointToPoint')),
        if (summary.prefix == 32) ToolHint(_t('singleHost')),
        if (summary.isNetworkAddress && summary.prefix <= 30)
          ToolHint(_t('networkIsNetwork'), tone: ToolHintTone.warning),
        if (summary.isBroadcastAddress && summary.prefix <= 30)
          ToolHint(_t('networkIsBroadcast'), tone: ToolHintTone.warning),
      ],
    ];

    return ToolPage(
      title: toolText(kIpCalcLang).name,
      icon: Icons.calculate_rounded,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolTextField(
                label: toolStr(common, 'address'),
                controller: _address,
                hint: _t('ipHint'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              ToolTextField(
                label: toolStr(common, 'mask'),
                controller: _mask,
                hint: _t('maskHint'),
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),
        if (hints.isNotEmpty) ...[const SizedBox(height: 10), ...hints],
        if (summary != null) ...[
          const SizedBox(height: 12),
          ToolResultList(
            title: _t('result'),
            values: [
              ToolValue(
                toolStr(common, 'cidr'),
                summary.cidrText,
                note: summary.isNetworkAddress || summary.isBroadcastAddress
                    ? null
                    : summary.networkCidr,
              ),
              ToolValue(toolStr(common, 'mask'), summary.maskText),
              ToolValue(toolStr(common, 'wildcard'), summary.wildcardText),
              ToolValue(toolStr(common, 'network'), summary.networkText),
              ToolValue(toolStr(common, 'broadcast'), summary.broadcastText),
              ToolValue(_t('hostRange'), summary.hostRange),
              ToolValue(toolStr(common, 'hosts'), '${summary.usable}'),
              ToolValue(toolStr(common, 'total'), '${summary.total}'),
              ToolValue(_t('addressClass'), summary.addressClass),
              ToolValue(_t('addressBinary'), summary.binaryText),
              ToolValue(_t('maskBinary'), summary.maskBinaryText),
              ToolValue(toolStr(common, 'hex'), summary.hexText),
            ],
            copyMessage: toolStr(common, 'copied'),
          ),
        ],
      ],
    );
  }
}
