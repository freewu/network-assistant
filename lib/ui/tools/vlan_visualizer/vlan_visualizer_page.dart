import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_table.dart';
import 'vlan_visualizer.dart';
import 'vlan_visualizer_lang.dart';
import 'vlan_visualizer_strings.dart';

/// 「VLAN 隔离可视化」：编排端口 VLAN 与 Trunk，画出广播域隔离。
class VlanVisualizerPage extends StatefulWidget {
  const VlanVisualizerPage({super.key});

  @override
  State<VlanVisualizerPage> createState() => _VlanVisualizerPageState();
}

class _VlanVisualizerPageState extends State<VlanVisualizerPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('vlan_visualizer');
  late final TextEditingController _text = _draft.controller(
    'text',
    kVlanVisSample,
  );

  String _t(String key) => toolStr(kVlanVisualizerStrings, key);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = visualizeVlans(_text.text);
    return ToolPage(
      title: toolText(kVlanVisualizerLang).name,
      icon: Icons.hub_outlined,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: ToolTextArea(
            controller: _text,
            hint: _t('hint'),
            minLines: 6,
            onChanged: (_) => setState(() {}),
          ),
        ),
        if (result.invalid.isNotEmpty) ...[
          const SizedBox(height: 8),
          ToolHint(
            toolStrF(kVlanVisualizerStrings, 'invalid', [
              result.invalid.join(', '),
            ]),
            tone: ToolHintTone.warning,
          ),
        ],
        if (result.errors.isNotEmpty) ...[
          const SizedBox(height: 8),
          ToolHint(
            toolStrF(kVlanVisualizerStrings, 'duplicate', [
              result.errors.join(', '),
            ]),
            tone: ToolHintTone.warning,
          ),
        ],
        const SizedBox(height: 10),
        ToolSection(
          icon: Icons.info_outline_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _Chip(
                    label:
                        '${_t('broadcastDomains')}: '
                        '${result.broadcastDomainCount}',
                    color: AppColors.primary,
                  ),
                  _Chip(
                    label: '${_t('ports')}: ${result.ports.length}',
                    color: AppColors.textSecondary,
                  ),
                  _Chip(
                    label:
                        '${_t('trunkPorts')}: '
                        '${result.trunkPorts.isEmpty ? '—' : result.trunkPorts.join(', ')}',
                    color: AppColors.violet,
                  ),
                  _Chip(
                    label:
                        '${_t('trunkVlans')}: '
                        '${result.trunkVlans.isEmpty ? '—' : result.trunkVlans.join(', ')}',
                    color: AppColors.tertiary,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                _t('isolated'),
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('domains'),
          icon: Icons.hub_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (index, domain) in result.domains.indexed)
                    Container(
                      width: 220,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Color(
                            kVlanDomainColors[index % kVlanDomainColors.length],
                          ),
                          width: 1.5,
                        ),
                        color: AppColors.surfaceHigh,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            toolStrF(kVlanVisualizerStrings, 'domain', [
                              domain.vlan,
                            ]),
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(
                                kVlanDomainColors[index %
                                    kVlanDomainColors.length],
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${_t('accessPorts')}: '
                            '${domain.accessPorts.isEmpty ? '—' : domain.accessPorts.join(', ')}',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${_t('trunkPorts')}: '
                            '${domain.trunkPorts.isEmpty ? '—' : domain.trunkPorts.join(', ')}',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _t('domainNote'),
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolTable(
          title: _t('portList'),
          icon: Icons.table_rows_outlined,
          headers: [_t('port'), _t('mode'), _t('vlan'), _t('allowed')],
          flex: const [3, 2, 2, 4],
          rows: [
            for (final port in result.ports)
              [
                ToolCell(port.port, mono: true),
                ToolCell(
                  port.isTrunk ? 'trunk' : 'access',
                  color: port.isTrunk ? AppColors.violet : AppColors.primary,
                ),
                ToolCell(port.vlan?.toString() ?? '—', mono: true),
                ToolCell(port.allowed.join(', '), mono: true),
              ],
          ],
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});

  final String label;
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
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
