import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../services/net_types.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/net_localization.dart';
import '../widgets/net_state.dart';
import '../widgets/tool_action.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import '../widgets/tool_select.dart';
import 'dns_lookup.dart';
import 'dns_lookup_lang.dart';
import 'dns_lookup_strings.dart';

/// 「DNS 查询」：走 DNS over HTTPS 查 A / AAAA / MX / TXT 等记录（需要联网）。
class DnsLookupPage extends StatefulWidget {
  const DnsLookupPage({super.key});

  @override
  State<DnsLookupPage> createState() => _DnsLookupPageState();
}

class _DnsLookupPageState extends State<DnsLookupPage>
    with AppAppearanceAware, NetToolStateMixin<DnsLookupPage> {
  late final ToolDraft _draft = ToolDraft('dns_lookup');
  late final TextEditingController _name = _draft.controller(
    'name',
    'example.com',
  );
  late DnsRecordType _type =
      _draft.enumOf('type', DnsRecordType.values) ?? DnsRecordType.a;
  late DohServer _server =
      _draft.enumOf('server', DohServer.values) ?? DohServer.aliDns;

  DnsLookupResult? _result;

  String _t(String key) => toolStr(kDnsLookupStrings, key);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _valid => isLookupName(_name.text);

  Future<void> _query() => runNet(() async {
    final name = _name.text.trim();
    final body = await netGetBody(
      _server.uri(name, _type),
      headers: _server.headers,
    );
    final result = DnsLookupResult.parse(body);
    if (result == null) throw const NetError(NetErrorKind.parse);
    if (mounted) setState(() => _result = result);
  });

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return ToolPage(
      title: toolText(kDnsLookupLang).name,
      icon: Icons.dns_rounded,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.tune_rounded,
          trailing: const NeedNetworkBadge(),
          child: Column(
            children: [
              ToolTextField(
                label: _t('name'),
                controller: _name,
                hint: _t('nameHint'),
                onChanged: (_) => setState(() {}),
              ),
              if (!_valid) ...[
                const SizedBox(height: 6),
                ToolHint(_t('invalid'), tone: ToolHintTone.error),
              ],
              const SizedBox(height: 10),
              ToolSelect<DnsRecordType>(
                label: _t('type'),
                value: _type,
                items: DnsRecordType.values,
                labelOf: (type) => type.label,
                onChanged: (type) {
                  setState(() => _type = type);
                  _draft.setEnum('type', type);
                },
              ),
              const SizedBox(height: 10),
              ToolSelect<DohServer>(
                label: _t('server'),
                value: _server,
                items: DohServer.values,
                labelOf: (server) => server.label,
                onChanged: (server) {
                  setState(() => _server = server);
                  _draft.setEnum('server', server);
                },
              ),
              const SizedBox(height: 12),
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
        if (result != null) ...[
          const SizedBox(height: 12),
          if (result.statusKey != null)
            ToolHint(
              toolStrF(kDnsLookupStrings, result.statusKey!, [result.status]),
              tone: ToolHintTone.warning,
            )
          else if (result.answers.isEmpty)
            ToolHint(_t('emptyAnswer'), tone: ToolHintTone.warning),
          if (result.answers.isNotEmpty) ...[
            const SizedBox(height: 4),
            ToolResultList(
              title: _t('answer'),
              icon: Icons.checklist_rounded,
              trailing: Text(
                toolStrF(kToolCommon, 'count', [result.answers.length]),
                style: TextStyle(
                  fontSize: 10.5,
                  color: AppColors.textSecondary,
                ),
              ),
              values: [
                for (final answer in result.answers)
                  ToolValue(
                    answer.type,
                    answer.data,
                    note:
                        '${answer.name} · '
                        '${toolStrF(kDnsLookupStrings, 'ttl', [answer.ttl])}',
                  ),
              ],
              copyMessage: toolStr(kToolCommon, 'copied'),
            ),
          ],
          if (result.authorities.isNotEmpty) ...[
            const SizedBox(height: 12),
            ToolResultList(
              title: _t('authority'),
              icon: Icons.account_tree_outlined,
              values: [
                for (final answer in result.authorities)
                  ToolValue(
                    answer.type,
                    answer.data,
                    note:
                        '${answer.name} · '
                        '${toolStrF(kDnsLookupStrings, 'ttl', [answer.ttl])}',
                  ),
              ],
              copyMessage: toolStr(kToolCommon, 'copied'),
            ),
          ],
          const SizedBox(height: 10),
          ToolHint(_t('source')),
        ],
      ],
    );
  }
}
