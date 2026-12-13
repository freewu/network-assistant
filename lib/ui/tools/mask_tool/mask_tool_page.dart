import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../state/settings_controller.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'mask_tool.dart';
import 'mask_tool_lang.dart';
import 'mask_tool_strings.dart';

/// 「掩码互转」页：单个转换（掩码 / 反掩码 / CIDR / 前缀）与批量转换。
class MaskToolPage extends StatefulWidget {
  const MaskToolPage({super.key});

  @override
  State<MaskToolPage> createState() => _MaskToolPageState();
}

class _MaskToolPageState extends State<MaskToolPage>
    with SingleTickerProviderStateMixin, AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('mask_tool');
  late final TabController _tabs = TabController(
    length: kMaskToolTabCount,
    initialIndex:
        (_draft.integer('tab') ?? currentSettings?.toolTabFor('mask_tool') ?? 0)
            .clamp(0, kMaskToolTabCount - 1),
    vsync: this,
  )..addListener(_onTabChanged);

  late final TextEditingController _single = _draft.controller(
    'value',
    '255.255.255.0',
  );
  late final TextEditingController _batch = _draft.controller(
    'batch',
    '255.255.255.0\n/26\n0.0.0.255\n192.168.1.0/27',
  );

  String _t(String key) => toolStr(kMaskToolStrings, key);

  @override
  void dispose() {
    _tabs
      ..removeListener(_onTabChanged)
      ..dispose();
    _single.dispose();
    _batch.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (!mounted) return;
    if (!_tabs.indexIsChanging) _draft.set('tab', _tabs.index);
    setState(() {});
  }

  String _kindLabel(String kind) => switch (kind) {
    'mask' => _t('kindMask'),
    'wildcard' => _t('kindWildcard'),
    'cidr' => _t('kindCidr'),
    _ => _t('kindPrefix'),
  };

  @override
  Widget build(BuildContext context) {
    final single = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: ToolTextField(
            controller: _single,
            hint: _t('singleHint'),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 10),
        ..._singleResult(),
      ],
    );

    final batch = _batchTab();

    return ToolTabbedPage(
      title: toolText(kMaskToolLang).name,
      icon: Icons.swap_horiz_rounded,
      controller: _tabs,
      tabs: [_t('tabSingle'), _t('tabBatch')],
      children: [single, batch],
    );
  }

  List<Widget> _singleResult() {
    final input = _single.text.trim();
    if (input.isEmpty) return [ToolHint(toolStr(kToolCommon, 'emptyHint'))];
    final info = parseMaskInput(input);
    if (info == null) {
      return [ToolHint(_t('invalid'), tone: ToolHintTone.error)];
    }
    return [
      ToolResultList(
        title: _t('result'),
        values: [
          ToolValue(_t('detected'), _kindLabel(info.inputKind)),
          ToolValue(toolStr(kToolCommon, 'mask'), info.maskText),
          ToolValue(toolStr(kToolCommon, 'wildcard'), info.wildcardText),
          ToolValue(toolStr(kToolCommon, 'prefix'), '${info.prefix}'),
          ToolValue(toolStr(kToolCommon, 'cidr'), '/${info.prefix}'),
          ToolValue(_t('maskBinary'), info.maskBinary),
        ],
        copyMessage: toolStr(kToolCommon, 'copied'),
      ),
    ];
  }

  Widget _batchTab() {
    final rows = parseMaskBatch(_batch.text);
    final ok = rows.where((row) => row.ok).length;
    final failed = rows.length - ok;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolSection(
          title: _t('batchInput'),
          icon: Icons.playlist_add_rounded,
          child: ToolTextArea(
            controller: _batch,
            hint: _t('batchHint'),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 10),
        if (rows.isEmpty)
          ToolHint(_t('batchEmpty'))
        else ...[
          Row(
            children: [
              Icon(
                failed == 0
                    ? Icons.check_circle_outline_rounded
                    : Icons.error_outline_rounded,
                size: 14,
                color: failed == 0 ? AppColors.tertiary : AppColors.warning,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${toolStrF(kMaskToolStrings, 'batchOk', [ok])}'
                  '${failed > 0 ? ' · ${toolStrF(kMaskToolStrings, 'batchFailed', [failed])}' : ''}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => copyToolText(
                  context,
                  maskBatchAsText(rows),
                  toolStr(kToolCommon, 'copied'),
                ),
                icon: const Icon(Icons.copy_all_rounded, size: 15),
                label: Text(_t('copyAll')),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  textStyle: const TextStyle(fontSize: 11.5),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ToolSection(
            title: _t('batchResult'),
            icon: Icons.table_rows_rounded,
            child: Column(
              children: [
                for (final row in rows) _BatchRow(row: row, kindOf: _kindLabel),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _BatchRow extends StatelessWidget {
  const _BatchRow({required this.row, required this.kindOf});

  final MaskBatchRow row;
  final String Function(String kind) kindOf;

  @override
  Widget build(BuildContext context) {
    final info = row.info;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              row.input,
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: info == null ? AppColors.error : AppColors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Expanded(
            child: Text(
              info == null
                  ? '—'
                  : '/${info.prefix}  ${info.maskText}  '
                        '${info.wildcardText}',
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: info == null
                    ? AppColors.textSecondary
                    : AppColors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
