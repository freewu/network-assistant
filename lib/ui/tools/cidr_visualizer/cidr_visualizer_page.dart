import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../../../core/ipv4.dart' show formatIpv4;
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'cidr_visualizer.dart';
import 'cidr_visualizer_lang.dart';
import 'cidr_visualizer_strings.dart';

/// 「CIDR 地址空间可视化」：把网段画成地址空间色块，看出重叠与浪费。
class CidrVisualizerPage extends StatefulWidget {
  const CidrVisualizerPage({super.key});

  @override
  State<CidrVisualizerPage> createState() => _CidrVisualizerPageState();
}

class _CidrVisualizerPageState extends State<CidrVisualizerPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('cidr_visualizer');
  late final TextEditingController _list = _draft.controller(
    'list',
    kCidrVisSample,
  );

  String _t(String key) => toolStr(kCidrVisualizerStrings, key);

  @override
  void dispose() {
    _list.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = visualizeCidrs(_list.text);
    return ToolPage(
      title: toolText(kCidrVisualizerLang).name,
      icon: Icons.view_week_rounded,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: ToolTextArea(
            controller: _list,
            hint: _t('hint'),
            minLines: 6,
            onChanged: (_) => setState(() {}),
          ),
        ),
        if (result.invalid.isNotEmpty) ...[
          const SizedBox(height: 8),
          ToolHint(
            toolStrF(kCidrVisualizerStrings, 'invalid', [
              result.invalid.join(', '),
            ]),
            tone: ToolHintTone.warning,
          ),
        ],
        if (result.bars.isEmpty) ...[
          const SizedBox(height: 8),
          ToolHint(_t('empty')),
        ] else ...[
          const SizedBox(height: 10),
          ToolSection(
            title: toolStrF(kCidrVisualizerStrings, 'summary', [
              result.bars.length,
              result.spanSize,
            ]),
            icon: Icons.view_week_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _SummaryChip(
                      label: _t('assigned'),
                      value: '${result.totalAssigned}',
                      color: AppColors.primary,
                    ),
                    _SummaryChip(
                      label: _t('union'),
                      value: '${result.unionSize}',
                      color: AppColors.tertiary,
                    ),
                    _SummaryChip(
                      label: _t('overlap'),
                      value: '${result.overlapSize}',
                      color: result.overlapSize > 0
                          ? AppColors.error
                          : AppColors.textSecondary,
                    ),
                    _SummaryChip(
                      label: toolStrF(kCidrVisualizerStrings, 'utilization', [
                        result.utilizationPercent.toStringAsFixed(1),
                      ]),
                      value: '',
                      color: AppColors.violet,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '${result.spanStart} ~ ${result.spanEnd}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 108,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      return Container(
                        decoration: BoxDecoration(
                          color: AppColors.surfaceHigh,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.outline.withValues(alpha: 0.7),
                          ),
                        ),
                        child: Stack(
                          children: [
                            for (final (index, bar) in result.bars.indexed)
                              Positioned(
                                left: width * bar.leftPercent / 100,
                                top: 6 + (index % 5) * 20,
                                width: (width * bar.widthPercent / 100).clamp(
                                  2,
                                  width,
                                ),
                                height: 18,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  alignment: Alignment.centerLeft,
                                  decoration: BoxDecoration(
                                    color: kCidrColors[bar.colorIndex]
                                        .withValues(alpha: 0.85),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    bar.cidr,
                                    maxLines: 1,
                                    overflow: TextOverflow.clip,
                                    softWrap: false,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ToolResultList(
            title: _t('range'),
            icon: Icons.list_alt_rounded,
            copyMessage: toolStr(kToolCommon, 'copied'),
            values: [
              for (final bar in result.bars)
                ToolValue(
                  bar.cidr,
                  '${formatIpv4(bar.start)} ~ ${formatIpv4(bar.end)} '
                  '(${bar.size})',
                  note: bar.overlapWith.isEmpty
                      ? _t('noOverlap')
                      : '${_t('overlaps')}: '
                            '${bar.overlapWith.map((i) => result.bars[i].cidr).join(', ')}',
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (result.overlapPairs.isEmpty)
            ToolHint(_t('noOverlap'), icon: Icons.check_circle_outline_rounded)
          else
            ToolResultList(
              title: _t('pairs'),
              icon: Icons.warning_amber_rounded,
              copyMessage: toolStr(kToolCommon, 'copied'),
              values: [
                for (final pair in result.overlapPairs)
                  ToolValue(
                    '${pair.a} ↔ ${pair.b}',
                    '${pair.overlapStart} ~ ${pair.overlapEnd}',
                    note: '${_t('overlapSize')}: ${pair.overlapSize}',
                  ),
              ],
            ),
        ],
      ],
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        value.isEmpty ? label : '$label: $value',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
