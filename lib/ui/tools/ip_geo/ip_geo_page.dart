import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../services/net_types.dart';
import '../../../state/app_appearance.dart';
import '../tool_draft.dart';
import '../widgets/net_localization.dart';
import '../widgets/net_state.dart';
import '../widgets/tool_action.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'ip_geo.dart';
import 'ip_geo_lang.dart';
import 'ip_geo_strings.dart';

/// 「IP 归属地」：调 ipwho.is 查国家、省市、运营商与 ASN（需要联网）。
class IpGeoPage extends StatefulWidget {
  const IpGeoPage({super.key});

  @override
  State<IpGeoPage> createState() => _IpGeoPageState();
}

class _IpGeoPageState extends State<IpGeoPage>
    with AppAppearanceAware, NetToolStateMixin<IpGeoPage> {
  late final ToolDraft _draft = ToolDraft('ip_geo');
  late final TextEditingController _address = _draft.controller('address', '');

  IpGeoInfo? _info;

  String _t(String key) => toolStr(kIpGeoStrings, key);

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  bool get _valid => isLookupAddress(_address.text);

  Future<void> _query() => runNet(() async {
    final body = await netGetBody(ipGeoUri(_address.text.trim()));
    final info = IpGeoInfo.parse(body);
    if (info == null) throw const NetError(NetErrorKind.parse);
    if (mounted) setState(() => _info = info);
  });

  @override
  Widget build(BuildContext context) {
    final info = _info;
    return ToolPage(
      title: toolText(kIpGeoLang).name,
      icon: Icons.public_rounded,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.search_rounded,
          trailing: const NeedNetworkBadge(),
          child: Column(
            children: [
              ToolTextField(
                label: _t('address'),
                controller: _address,
                hint: _t('addressHint'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              if (!_valid) ...[
                ToolHint(_t('invalid'), tone: ToolHintTone.error),
                const SizedBox(height: 8),
              ],
              ToolActionButton(
                label: netBusy ? toolStr(kToolCommon, 'querying') : _t('query'),
                icon: Icons.search_rounded,
                busy: netBusy,
                onPressed: _valid ? _query : null,
              ),
            ],
          ),
        ),
        if (netError != null) ...[
          const SizedBox(height: 10),
          ToolHint(
            netErrorText(kToolCommon, netError!),
            tone: ToolHintTone.error,
          ),
        ],
        if (info != null) ...[
          const SizedBox(height: 12),
          ToolResultList(
            title: _t('result'),
            icon: Icons.place_outlined,
            values: [
              ToolValue(_t('ip'), info.ip),
              ToolValue(_t('type'), info.type),
              ToolValue(_t('country'), info.countryLabel),
              ToolValue(_t('region'), info.region),
              ToolValue(_t('city'), info.city),
              ToolValue(_t('postal'), info.postal),
              ToolValue(
                _t('timezone'),
                [
                  info.timezone,
                  info.utcOffset,
                ].where((v) => v.isNotEmpty).join('  '),
              ),
              ToolValue(_t('isp'), info.isp),
              ToolValue(_t('org'), info.org),
              ToolValue(_t('asn'), info.asn.isEmpty ? '' : 'AS${info.asn}'),
              ToolValue(_t('domain'), info.domain),
              ToolValue(_t('coordinates'), info.coordinates),
            ],
            copyMessage: toolStr(kToolCommon, 'copied'),
          ),
          const SizedBox(height: 10),
          ToolHint(_t('source')),
        ],
      ],
    );
  }
}
