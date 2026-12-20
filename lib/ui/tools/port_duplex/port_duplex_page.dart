import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_table.dart';
import 'port_duplex.dart';
import 'port_duplex_lang.dart';
import 'port_duplex_strings.dart';

/// 「端口速率双工看板」：录入端口速率与双工，标出半双工与速率不匹配。
class PortDuplexPage extends StatefulWidget {
  const PortDuplexPage({super.key});

  @override
  State<PortDuplexPage> createState() => _PortDuplexPageState();
}

class _PortDuplexPageState extends State<PortDuplexPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('port_duplex');
  late final TextEditingController _text = _draft.controller(
    'text',
    kPortSample,
  );
  late final TextEditingController _speed = _draft.controller('speed', '1000');

  String _t(String key) => toolStr(kPortDuplexStrings, key);

  @override
  void dispose() {
    _text.dispose();
    _speed.dispose();
    super.dispose();
  }

  void _setSpeed(int value) {
    _speed.text = '$value';
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final expected = int.tryParse(_speed.text.trim()) ?? 1000;
    final result = parsePortLines(_text.text, expected <= 0 ? 1000 : expected);
    final summaryColor = result.summary.speedMismatch > 0
        ? AppColors.error
        : result.summary.halfDuplex > 0
        ? AppColors.warning
        : AppColors.tertiary;
    return ToolPage(
      title: toolText(kPortDuplexLang).name,
      icon: Icons.speed_rounded,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolTextArea(
                controller: _text,
                hint: _t('hint'),
                minLines: 6,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              ToolNumberField(
                label: _t('expectedSpeed'),
                controller: _speed,
                suffix: 'Mbps',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    _t('presets'),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  for (final speed in kSpeedPresets)
                    ActionChip(
                      label: Text(
                        formatSpeed(speed),
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      onPressed: () => _setSpeed(speed),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (result.invalid.isNotEmpty) ...[
          const SizedBox(height: 8),
          ToolHint(
            toolStrF(kPortDuplexStrings, 'invalid', [
              result.invalid.join(', '),
            ]),
            tone: ToolHintTone.warning,
          ),
        ],
        const SizedBox(height: 10),
        ToolHint(
          toolStrF(kPortDuplexStrings, 'summary', [
            result.summary.total,
            result.summary.ok,
            result.summary.halfDuplex,
            result.summary.speedMismatch,
          ]),
          tone: result.summary.speedMismatch > 0
              ? ToolHintTone.error
              : result.summary.halfDuplex > 0
              ? ToolHintTone.warning
              : ToolHintTone.info,
          icon: Icons.summarize_outlined,
        ),
        const SizedBox(height: 10),
        ToolTable(
          title: _t('status'),
          icon: Icons.speed_rounded,
          headers: [_t('port'), _t('speed'), _t('duplex'), _t('status')],
          flex: const [3, 3, 2, 4],
          rows: [
            for (final row in result.rows)
              [
                ToolCell(row.port, mono: true),
                ToolCell(
                  '${formatSpeed(row.speed)} (${row.speed})',
                  mono: true,
                  color: row.speedMismatch
                      ? AppColors.error
                      : AppColors.primary,
                ),
                ToolCell(
                  row.duplex == DuplexMode.full ? _t('full') : _t('half'),
                  color: row.duplex == DuplexMode.full
                      ? AppColors.tertiary
                      : AppColors.warning,
                ),
                ToolCell(
                  row.status == PortStatus.ok
                      ? _t('ok')
                      : [
                          if (row.speedMismatch) _t('mismatch'),
                          if (row.halfDuplex) _t('halfWarn'),
                        ].join(' / '),
                  color: row.status == PortStatus.ok
                      ? summaryColor == AppColors.tertiary
                            ? AppColors.tertiary
                            : AppColors.textSecondary
                      : row.speedMismatch
                      ? AppColors.error
                      : AppColors.warning,
                ),
              ],
          ],
        ),
      ],
    );
  }
}
