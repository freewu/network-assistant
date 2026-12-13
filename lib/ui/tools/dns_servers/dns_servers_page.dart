import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'dns_servers.dart';
import 'dns_servers_lang.dart';
import 'dns_servers_strings.dart';

/// 「DNS 服务器」：公共 DNS 与三大运营商各省 DNS 的速查表（纯离线）。
class DnsServersPage extends StatefulWidget {
  const DnsServersPage({super.key});

  @override
  State<DnsServersPage> createState() => _DnsServersPageState();
}

class _DnsServersPageState extends State<DnsServersPage>
    with AppAppearanceAware {
  String _t(String key) => toolStr(kDnsServersStrings, key);

  @override
  Widget build(BuildContext context) {
    return ToolPage(
      title: toolText(kDnsServersLang).name,
      icon: Icons.dns_outlined,
      children: [
        ToolResultList(
          title: _t('public'),
          icon: Icons.public_rounded,
          values: [
            for (final server in kPublicDns)
              ToolValue(
                _t(server.id),
                dnsPairText(server.primary, server.secondary),
              ),
          ],
          copyMessage: toolStr(kToolCommon, 'copied'),
        ),
        const SizedBox(height: 8),
        ToolHint(_t('publicNote')),
        const SizedBox(height: 14),
        for (final group in kCarrierDns) ...[
          ToolResultList(
            title: _t(group.id),
            icon: Icons.router_outlined,
            values: [
              for (final server in group.servers)
                ToolValue(
                  server.city,
                  dnsPairText(server.primary, server.secondary),
                ),
            ],
            copyMessage: toolStr(kToolCommon, 'copied'),
          ),
          const SizedBox(height: 10),
        ],
        ToolHint(_t('note')),
      ],
    );
  }
}
