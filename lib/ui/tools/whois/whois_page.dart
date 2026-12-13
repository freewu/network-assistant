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
import 'whois.dart';
import 'whois_lang.dart';
import 'whois_strings.dart';

/// 「WHOIS 查询」：经 RDAP 查域名 / IP 段的注册信息（需要联网）。
class WhoisPage extends StatefulWidget {
  const WhoisPage({super.key});

  @override
  State<WhoisPage> createState() => _WhoisPageState();
}

class _WhoisPageState extends State<WhoisPage>
    with AppAppearanceAware, NetToolStateMixin<WhoisPage> {
  late final ToolDraft _draft = ToolDraft('whois');
  late final TextEditingController _target = _draft.controller(
    'target',
    'example.com',
  );

  WhoisInfo? _info;

  String _t(String key) => toolStr(kWhoisStrings, key);

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  ({WhoisTarget kind, Uri uri})? get _request => rdapRequest(_target.text);

  Future<void> _query() => runNet(() async {
    final request = _request;
    if (request == null) throw const NetError(NetErrorKind.parse);
    final body = await netGetBody(request.uri);
    final info = WhoisInfo.parse(body);
    if (info == null) throw const NetError(NetErrorKind.parse);
    if (mounted) setState(() => _info = info);
  });

  @override
  Widget build(BuildContext context) {
    final info = _info;
    final valid = _request != null;
    return ToolPage(
      title: toolText(kWhoisLang).name,
      icon: Icons.badge_outlined,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.search_rounded,
          trailing: const NeedNetworkBadge(),
          child: Column(
            children: [
              ToolTextField(
                label: _t('target'),
                controller: _target,
                hint: _t('targetHint'),
                onChanged: (_) => setState(() {}),
              ),
              if (!valid) ...[
                const SizedBox(height: 6),
                ToolHint(_t('invalid'), tone: ToolHintTone.error),
              ],
              const SizedBox(height: 10),
              ToolActionButton(
                label: netBusy ? toolStr(kToolCommon, 'querying') : _t('query'),
                icon: Icons.search_rounded,
                busy: netBusy,
                onPressed: valid ? _query : null,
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
            icon: Icons.description_outlined,
            values: [
              ToolValue(_t('name'), info.name),
              ToolValue(_t('handle'), info.handle),
              if (info.ipRange.isNotEmpty)
                ToolValue(_t('ipRange'), info.ipRange),
              ToolValue(_t('country'), info.country),
              ToolValue(_t('registrar'), info.registrar),
              for (final event in info.orderedEvents)
                ToolValue(_t(event.$1), event.$2),
              ToolValue(
                _t('status'),
                info.status.isEmpty ? _t('none') : info.status.join('\n'),
              ),
              ToolValue(
                _t('nameservers'),
                info.nameservers.isEmpty
                    ? _t('none')
                    : info.nameservers.join('\n'),
              ),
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
