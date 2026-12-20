import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'subnet_bits.dart';
import 'subnet_bits_lang.dart';
import 'subnet_bits_strings.dart';

/// 「子网比特可视化」：逐比特展示 IPv4/IPv6 地址，网络位分色。
class SubnetBitsPage extends StatefulWidget {
  const SubnetBitsPage({super.key});

  @override
  State<SubnetBitsPage> createState() => _SubnetBitsPageState();
}

class _SubnetBitsPageState extends State<SubnetBitsPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('subnet_bits');
  late final TextEditingController _input = _draft.controller(
    'input',
    '192.168.1.10/24',
  );

  String _t(String key) => toolStr(kSubnetBitsStrings, key);

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _setInput(String value) {
    _input.text = value;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final result = buildSubnetBits(_input.text);
    return ToolPage(
      title: toolText(kSubnetBitsLang).name,
      icon: Icons.grid_view_rounded,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolTextField(
                controller: _input,
                hint: _t('hint'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    _t('samples'),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  for (final sample in kBitsSamples)
                    ActionChip(
                      label: Text(sample, style: const TextStyle(fontSize: 11)),
                      onPressed: () => _setInput(sample),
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
          ToolResultList(
            title: '${result.family} /${result.prefix}',
            icon: Icons.fact_check_outlined,
            copyMessage: toolStr(kToolCommon, 'copied'),
            values: [
              ToolValue(toolStr(kToolCommon, 'address'), result.address),
              ToolValue(toolStr(kToolCommon, 'network'), result.networkCidr),
              ToolValue(toolStr(kToolCommon, 'prefix'), '/${result.prefix}'),
              ToolValue(_t('totalBits'), '${result.totalBits}'),
              ToolValue(
                _t('split'),
                '${result.prefix} / ${result.totalBits - result.prefix}',
              ),
            ],
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: toolStrF(kSubnetBitsStrings, 'bitOf', [result.totalBits]),
            icon: Icons.grid_view_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    _LegendDot(
                      color: AppColors.primary,
                      text: _t('networkBits'),
                    ),
                    _LegendDot(color: AppColors.orange, text: _t('hostBits')),
                  ],
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var group = 0; group < result.groups; group++) ...[
                        if (group > 0) const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: AppColors.outline.withValues(alpha: 0.7),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final bit in result.bits.where(
                                (bit) => bit.group == group,
                              ))
                                Container(
                                  width: 18,
                                  height: 24,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 1,
                                  ),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: bit.isNetwork
                                        ? AppColors.primaryContainer
                                        : AppColors.surfaceHigher,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    bit.bit,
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
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ToolResultList(
                  title: _t('addressBinary'),
                  icon: Icons.memory_rounded,
                  copyMessage: toolStr(kToolCommon, 'copied'),
                  values: [
                    ToolValue(_t('addressBinary'), result.addressBinary),
                    ToolValue(_t('networkBinary'), result.networkBinary),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          text,
          style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
