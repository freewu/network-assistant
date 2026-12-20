import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'mask_binary.dart';
import 'mask_binary_lang.dart';
import 'mask_binary_strings.dart';

/// 「掩码二进制可视化」：32 位掩码色块，点任意位切换前缀长度。
class MaskBinaryPage extends StatefulWidget {
  const MaskBinaryPage({super.key});

  @override
  State<MaskBinaryPage> createState() => _MaskBinaryPageState();
}

class _MaskBinaryPageState extends State<MaskBinaryPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('mask_binary');
  late final TextEditingController _cidr = _draft.controller(
    'cidr',
    '192.168.1.10/24',
  );

  String _t(String key) => toolStr(kMaskBinaryStrings, key);

  @override
  void dispose() {
    _cidr.dispose();
    super.dispose();
  }

  void _setPrefix(int prefix) {
    final ipPart = _cidr.text.split('/').first.trim();
    _cidr.text = '${ipPart.isEmpty ? '0.0.0.0' : ipPart}/$prefix';
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final result = buildMaskBinary(_cidr.text);
    return ToolPage(
      title: toolText(kMaskBinaryLang).name,
      icon: Icons.grid_on_rounded,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: ToolTextField(
            controller: _cidr,
            hint: _t('hint'),
            onChanged: (_) => setState(() {}),
          ),
        ),
        if (result == null) ...[
          const SizedBox(height: 10),
          ToolHint(_t('invalid'), tone: ToolHintTone.error),
        ] else ...[
          const SizedBox(height: 10),
          ToolSection(
            title: '/${result.prefix}',
            icon: Icons.grid_on_rounded,
            trailing: Text(
              '${_t('networkBits')} ${result.prefix} · '
              '${_t('hostBits')} ${32 - result.prefix}',
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ToolHint(_t('tip')),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 2,
                  runSpacing: 4,
                  children: [
                    for (final bit in result.bits)
                      Tooltip(
                        message: toolStrF(kMaskBinaryStrings, 'bitTip', [
                          bit.position,
                          prefixForBit(bit.index),
                        ]),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(4),
                          onTap: () => _setPrefix(prefixForBit(bit.index)),
                          child: Container(
                            width: 19,
                            height: 26,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: bit.isNetwork
                                  ? AppColors.primaryContainer
                                  : AppColors.surfaceHigher,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: AppColors.outline.withValues(alpha: 0.7),
                              ),
                            ),
                            child: Text(
                              bit.maskBit,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: bit.isNetwork
                                    ? AppColors.primary
                                    : AppColors.orange,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                ToolResultList(
                  title: _t('maskBinary'),
                  icon: Icons.memory_rounded,
                  copyMessage: toolStr(kToolCommon, 'copied'),
                  values: [
                    ToolValue(_t('ipBinary'), result.ipBinary),
                    ToolValue(_t('networkBinary'), result.networkBinary),
                    ToolValue(_t('maskBinary'), result.maskBinary),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ToolResultList(
            title: 'IP / ${result.prefix}',
            icon: Icons.fact_check_outlined,
            copyMessage: toolStr(kToolCommon, 'copied'),
            values: [
              ToolValue(toolStr(kToolCommon, 'address'), result.ip),
              ToolValue(toolStr(kToolCommon, 'prefix'), '/${result.prefix}'),
              ToolValue(toolStr(kToolCommon, 'network'), result.network),
              ToolValue(toolStr(kToolCommon, 'broadcast'), result.broadcast),
              ToolValue(toolStr(kToolCommon, 'mask'), result.mask),
              ToolValue(toolStr(kToolCommon, 'wildcard'), result.wildcard),
            ],
          ),
        ],
      ],
    );
  }
}
