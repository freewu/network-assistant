import 'package:flutter/material.dart';

import '../../../core/number_format.dart';
import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'mask_numberline.dart';
import 'mask_numberline_lang.dart';
import 'mask_numberline_strings.dart';

/// 「掩码数轴可视化」：在数轴上演示掩码连续 1 位如何切分子网。
class MaskNumberlinePage extends StatefulWidget {
  const MaskNumberlinePage({super.key});

  @override
  State<MaskNumberlinePage> createState() => _MaskNumberlinePageState();
}

class _MaskNumberlinePageState extends State<MaskNumberlinePage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('mask_numberline');
  late final TextEditingController _ip = _draft.controller(
    'ip',
    '192.168.1.130',
  );
  late final TextEditingController _prefix = _draft.controller('prefix', '25');

  String _t(String key) => toolStr(kMaskNumberlineStrings, key);

  @override
  void dispose() {
    _ip.dispose();
    _prefix.dispose();
    super.dispose();
  }

  void _setPrefix(int prefix) {
    _prefix.text = '$prefix';
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final prefix = int.tryParse(_prefix.text.trim());
    final result = calcNumberline(_ip.text, prefix);
    return ToolPage(
      title: toolText(kMaskNumberlineLang).name,
      icon: Icons.timeline_rounded,
      children: [
        ToolSection(
          title: _t('ip'),
          icon: Icons.edit_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolTextField(controller: _ip, onChanged: (_) => setState(() {})),
              const SizedBox(height: 10),
              ToolNumberField(
                label: _t('prefix'),
                controller: _prefix,
                hint: '0 ~ 32',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    _t('quick'),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  for (final value in kNumberlinePrefixes)
                    ActionChip(
                      label: Text(
                        '/$value',
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      onPressed: () => _setPrefix(value),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (result == null) ...[
          const SizedBox(height: 10),
          ToolHint(_t('invalid'), tone: ToolHintTone.error),
        ] else ...[
          const SizedBox(height: 10),
          ToolSection(
            title:
                '${_t('parent')} /${result.parentPrefix} → '
                '${_t('currentSubnet')} /${result.prefix}',
            icon: Icons.timeline_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ToolHint(_t('tip')),
                const SizedBox(height: 10),
                Text(
                  '${result.parentStart} ~ ${result.parentEnd}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 58,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final count = result.segments.length;
                      final segWidth = width / count;
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Stack(
                          children: [
                            for (final segment in result.segments)
                              Positioned(
                                left: segment.index * segWidth,
                                top: 0,
                                bottom: 0,
                                width: segWidth,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: segment.isCurrent
                                        ? AppColors.primaryContainer
                                        : AppColors.surfaceHigh,
                                    border: Border(
                                      right: BorderSide(
                                        color: AppColors.outline.withValues(
                                          alpha: 0.7,
                                        ),
                                      ),
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        segment.isCurrent
                                            ? _t('currentSubnet')
                                            : '/${result.prefix}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: segment.isCurrent
                                              ? AppColors.primary
                                              : AppColors.textSecondary,
                                        ),
                                      ),
                                      Text(
                                        '${segment.start} ~ ${segment.end}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: AppColors.textSecondary,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            Positioned(
                              left: (width * result.ipPositionPercent / 100)
                                  .clamp(0, width - 2),
                              top: 0,
                              bottom: 0,
                              width: 2,
                              child: ColoredBox(color: AppColors.orange),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      result.parentStart,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        '${_t('ipPosition')} ${result.ipPositionPercent.toStringAsFixed(1)}%',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    Text(
                      result.parentEnd,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 0,
                  children: [
                    for (final (index, bit) in maskBitStrip(
                      result.prefix,
                    ).split('').indexed)
                      Container(
                        width: 10,
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        color:
                            index + 1 == result.cutBitPosition &&
                                result.cutBitPosition != null
                            ? AppColors.warning.withValues(alpha: 0.25)
                            : Colors.transparent,
                        child: Text(
                          bit,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: bit == '1'
                                ? AppColors.primary
                                : AppColors.orange,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ToolResultList(
            title: _t('numberline'),
            icon: Icons.fact_check_outlined,
            copyMessage: toolStr(kToolCommon, 'copied'),
            values: [
              ToolValue('IP', result.ip),
              ToolValue(toolStr(kToolCommon, 'prefix'), '/${result.prefix}'),
              ToolValue(toolStr(kToolCommon, 'mask'), result.mask),
              ToolValue(
                _t('blockSize'),
                formatNumber(result.blockSize.toDouble()),
              ),
              ToolValue(
                _t('currentSubnet'),
                '${result.network} ~ ${result.broadcast}',
              ),
              ToolValue(
                _t('cutBit'),
                result.cutBitPosition == null
                    ? '—'
                    : '${_t('bit')} ${result.cutBitPosition}',
              ),
              ToolValue(_t('ones'), '${result.prefix}'),
              ToolValue(
                _t('parentRange'),
                '${result.parentStart} ~ ${result.parentEnd}',
              ),
            ],
          ),
        ],
      ],
    );
  }
}
