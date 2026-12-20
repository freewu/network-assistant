import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_select.dart';
import '../widgets/tool_table.dart';
import 'as_check.dart';
import 'as_check_lang.dart';
import 'as_check_strings.dart';

/// 「AS 号校验」：校验 AS 号范围，区分公有 / 私有，附 BGP 配置。
class AsCheckPage extends StatefulWidget {
  const AsCheckPage({super.key});

  @override
  State<AsCheckPage> createState() => _AsCheckPageState();
}

class _AsCheckPageState extends State<AsCheckPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('as_check');
  late final TextEditingController _text = _draft.controller('text', kAsSample);
  late final TextEditingController _peer = _draft.controller(
    'peer',
    '203.0.113.2',
  );
  late String _vendor = _draft.text('vendor') ?? 'cisco';

  String _t(String key) => toolStr(kAsCheckStrings, key);

  @override
  void dispose() {
    _text.dispose();
    _peer.dispose();
    super.dispose();
  }

  Color _kindColor(AsKind kind) {
    return switch (kind) {
      AsKind.public => AppColors.tertiary,
      AsKind.private => AppColors.primary,
      AsKind.documentation => AppColors.warning,
      AsKind.reserved => AppColors.orange,
      AsKind.invalid => AppColors.error,
    };
  }

  String _kindLabel(AsKind kind) {
    return switch (kind) {
      AsKind.public => _t('public'),
      AsKind.private => _t('private'),
      AsKind.documentation => _t('documentation'),
      AsKind.reserved => _t('reserved'),
      AsKind.invalid => _t('invalid'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final summary = checkAsBatch(_text.text);
    AsRow? firstValid;
    for (final row in summary.rows) {
      if (row.valid && row.asn != null) {
        firstValid = row;
        break;
      }
    }
    final peer = _peer.text.trim().isEmpty ? '203.0.113.2' : _peer.text.trim();
    final config = firstValid == null
        ? ''
        : buildBgpConfig(firstValid.asn!, peer, _vendor);
    return ToolPage(
      title: toolText(kAsCheckLang).name,
      icon: Icons.tag_rounded,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: ToolTextArea(
            controller: _text,
            minLines: 5,
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 10),
        ToolHint(
          toolStrF(kAsCheckStrings, 'summary', [
            summary.rows.length,
            summary.valid,
            summary.invalid,
            summary.privateCount,
          ]),
          icon: Icons.fact_check_outlined,
        ),
        const SizedBox(height: 10),
        ToolTable(
          title: _t('raw'),
          icon: Icons.tag_rounded,
          headers: [
            _t('raw'),
            _t('status'),
            'ASN',
            'ASDOT',
            _t('kind'),
            _t('note'),
          ],
          flex: const [3, 2, 3, 2, 2, 5],
          rows: [
            for (final row in summary.rows)
              [
                ToolCell(row.raw, mono: true),
                ToolCell(
                  row.valid ? _t('valid') : _t('invalid'),
                  color: row.valid ? AppColors.tertiary : AppColors.error,
                ),
                ToolCell(row.asplain.isEmpty ? '—' : row.asplain, mono: true),
                ToolCell(row.asdot.isEmpty ? '—' : row.asdot, mono: true),
                ToolCell(_kindLabel(row.kind), color: _kindColor(row.kind)),
                ToolCell(_t(row.noteKey)),
              ],
          ],
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('bgpTitle'),
          icon: Icons.router_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolTextField(
                label: _t('peerIp'),
                controller: _peer,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              ToolSelect<String>(
                label: _t('vendor'),
                value: _vendor,
                items: const ['cisco', 'huawei'],
                labelOf: (value) =>
                    value == 'cisco' ? _t('cisco') : _t('huawei'),
                onChanged: (value) {
                  _draft.set('vendor', value);
                  setState(() => _vendor = value);
                },
              ),
              const SizedBox(height: 10),
              if (config.isEmpty)
                ToolHint(_t('noConfig'), tone: ToolHintTone.warning)
              else ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: SelectableText(
                    config,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: AppColors.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () =>
                        copyToolText(context, config, _t('copiedConfig')),
                    icon: const Icon(Icons.copy_all_rounded, size: 15),
                    label: Text(_t('copyConfig')),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
