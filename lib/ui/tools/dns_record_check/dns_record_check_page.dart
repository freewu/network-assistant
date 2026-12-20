import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_table.dart';
import 'dns_record_check.dart';
import 'dns_record_check_lang.dart';
import 'dns_record_check_strings.dart';

/// 「DNS 记录校验器」：校验 zone 记录格式，发现 CNAME 冲突与重复记录。
class DnsRecordCheckPage extends StatefulWidget {
  const DnsRecordCheckPage({super.key});

  @override
  State<DnsRecordCheckPage> createState() => _DnsRecordCheckPageState();
}

class _DnsRecordCheckPageState extends State<DnsRecordCheckPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('dns_record_check');
  late final TextEditingController _text = _draft.controller(
    'text',
    kDnsSample,
  );

  String _t(String key) => toolStr(kDnsRecordCheckStrings, key);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = checkDnsRecords(_text.text);
    return ToolPage(
      title: toolText(kDnsRecordCheckLang).name,
      icon: Icons.dns_outlined,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: ToolTextArea(
            controller: _text,
            minLines: 8,
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 10),
        ToolHint(
          toolStrF(kDnsRecordCheckStrings, 'summary', [
            result.summary.total,
            result.summary.ok,
            result.summary.warning,
            result.summary.error,
          ]),
          tone: result.summary.error > 0
              ? ToolHintTone.error
              : result.summary.warning > 0
              ? ToolHintTone.warning
              : ToolHintTone.info,
          icon: Icons.fact_check_outlined,
        ),
        if (result.issues.isNotEmpty) ...[
          const SizedBox(height: 10),
          ToolSection(
            title: _t('issuesTitle'),
            icon: Icons.report_gmailerrorred_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, issue) in result.issues.indexed) ...[
                  if (index > 0) const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color:
                              (issue.level == DnsIssueLevel.error
                                      ? AppColors.error
                                      : AppColors.warning)
                                  .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          toolStrF(kDnsRecordCheckStrings, 'issueLine', [
                            issue.line,
                          ]),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: issue.level == DnsIssueLevel.error
                                ? AppColors.error
                                : AppColors.warning,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${_t(issue.code)}'
                          '${issue.detail == null ? '' : ' · ${issue.detail}'}',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        ToolTable(
          title: _t('records'),
          icon: Icons.table_rows_outlined,
          headers: [
            _t('line'),
            _t('name'),
            _t('ttl'),
            _t('type'),
            _t('value'),
            _t('status'),
          ],
          flex: const [1, 3, 1, 2, 5, 2],
          rows: [
            for (final row in result.rows)
              [
                ToolCell('${row.line}', mono: true),
                ToolCell(row.name, mono: true),
                ToolCell(row.ttl?.toString() ?? '—', mono: true),
                ToolCell(row.type == null ? '?' : dnsTypeLabel(row.type!)),
                ToolCell(
                  row.type == DnsRecordType.mx && row.priority != null
                      ? '${row.priority} '
                            '${row.value.split(RegExp(r'\s+')).skip(1).join(' ')}'
                      : (row.value.isEmpty ? '—' : row.value),
                  mono: true,
                ),
                ToolCell(
                  switch (row.status) {
                    DnsRecordStatus.ok => _t('ok'),
                    DnsRecordStatus.warning => _t('warning'),
                    DnsRecordStatus.error => _t('error'),
                  },
                  color: switch (row.status) {
                    DnsRecordStatus.ok => AppColors.tertiary,
                    DnsRecordStatus.warning => AppColors.warning,
                    DnsRecordStatus.error => AppColors.error,
                  },
                ),
              ],
          ],
        ),
      ],
    );
  }
}
