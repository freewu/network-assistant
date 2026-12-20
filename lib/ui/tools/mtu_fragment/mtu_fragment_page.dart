import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_table.dart';
import 'mtu_fragment.dart';
import 'mtu_fragment_lang.dart';
import 'mtu_fragment_strings.dart';

const List<Color> _barColors = <Color>[
  Color(0xFF1677FF),
  Color(0xFF13C2C2),
  Color(0xFF52C41A),
  Color(0xFFFAAD14),
  Color(0xFFEB2F96),
  Color(0xFF722ED1),
];

/// 「MTU 分片可视化」：设定 MTU 与报文大小，演示 IPv4 分片与 DF 置位。
class MtuFragmentPage extends StatefulWidget {
  const MtuFragmentPage({super.key});

  @override
  State<MtuFragmentPage> createState() => _MtuFragmentPageState();
}

class _MtuFragmentPageState extends State<MtuFragmentPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('mtu_fragment');
  late final TextEditingController _packet = _draft.controller(
    'packet',
    '1500',
  );
  late final TextEditingController _mtu = _draft.controller('mtu', '576');
  late bool _df = _draft.flag('df');

  String _t(String key) => toolStr(kMtuFragmentStrings, key);

  @override
  void dispose() {
    _packet.dispose();
    _mtu.dispose();
    super.dispose();
  }

  void _setMtu(int value) {
    _mtu.text = '$value';
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final packet = int.tryParse(_packet.text.trim()) ?? 0;
    final mtu = int.tryParse(_mtu.text.trim()) ?? 0;
    final result = fragmentPacket(packet, mtu, _df);
    return ToolPage(
      title: toolText(kMtuFragmentLang).name,
      icon: Icons.call_split_rounded,
      children: [
        ToolSection(
          icon: Icons.tune_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolNumberField(
                label: _t('packetSize'),
                controller: _packet,
                suffix: 'B',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              ToolNumberField(
                label: _t('mtu'),
                controller: _mtu,
                suffix: 'B',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 4),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(_t('df'), style: const TextStyle(fontSize: 13)),
                value: _df,
                onChanged: (value) {
                  _draft.setFlag('df', value);
                  setState(() => _df = value);
                },
              ),
              const SizedBox(height: 4),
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
                  for (final preset in kMtuPresets)
                    ActionChip(
                      label: Text(
                        '$preset',
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      onPressed: () => _setMtu(preset),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (result.error != null)
          ToolHint(
            result.error == MtuError.invalidPacket
                ? _t('errPacket')
                : _t('errMtu'),
            tone: ToolHintTone.error,
          )
        else ...[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _Chip(
                label: result.dropped
                    ? _t('dropped')
                    : result.fragmented
                    ? _t('fragmented')
                    : _t('noFrag'),
                color: result.dropped
                    ? AppColors.error
                    : result.fragmented
                    ? AppColors.warning
                    : AppColors.tertiary,
              ),
              _Chip(
                label: '${_t('fragmentCount')}: ${result.fragments.length}',
              ),
              if (!result.dropped)
                _Chip(label: '${_t('payload')}: ${result.payloadSize}'),
              if (result.fragmented)
                _Chip(
                  label: '${_t('maxPayload')}: ${result.maxPayloadPerFragment}',
                ),
            ],
          ),
          if (result.dropped) ...[
            const SizedBox(height: 8),
            ToolHint(
              '${_t('icmp')}: ${result.icmpMessage}',
              tone: ToolHintTone.error,
            ),
          ],
          const SizedBox(height: 10),
          ToolSection(
            icon: Icons.call_split_rounded,
            child: result.dropped
                ? Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      toolStrF(kMtuFragmentStrings, 'droppedPayload', [
                        result.payloadSize,
                      ]),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (index, fragment) in result.fragments.indexed)
                        Expanded(
                          flex: fragment.totalLength,
                          child: Container(
                            margin: const EdgeInsets.only(right: 4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: _barColors[index % _barColors.length],
                              ),
                            ),
                            clipBehavior: Clip.hardEdge,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(
                                  color: AppColors.surfaceHigh,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 4,
                                  ),
                                  child: Text(
                                    '${_t('header')} (${result.headerSize}) + '
                                    '${fragment.payloadSize} = '
                                    '${fragment.totalLength}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: AppColors.textSecondary,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                                Container(
                                  color: _barColors[index % _barColors.length],
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 5,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '#${fragment.index + 1} '
                                        '${_t('offset')}: '
                                        '${fragment.offsetUnits}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        'MF=${fragment.mf ? 1 : 0} · '
                                        '${fragment.rangeStart}~'
                                        '${fragment.rangeEnd}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 10),
          ToolTable(
            title: _t('fragmentCount'),
            icon: Icons.table_rows_outlined,
            headers: [
              _t('index'),
              _t('payloadBytes'),
              _t('totalLength'),
              _t('offsetUnits'),
              _t('range'),
              _t('mf'),
              _t('dfShort'),
            ],
            flex: const [2, 2, 2, 2, 4, 2, 2],
            rows: [
              for (final fragment in result.fragments)
                [
                  ToolCell(
                    '#${fragment.index + 1}',
                    color: AppColors.primary,
                    mono: true,
                  ),
                  ToolCell('${fragment.payloadSize}', mono: true),
                  ToolCell('${fragment.totalLength}', mono: true),
                  ToolCell('${fragment.offsetUnits}', mono: true),
                  ToolCell(
                    '${fragment.rangeStart} ~ ${fragment.rangeEnd}',
                    mono: true,
                  ),
                  ToolCell(
                    fragment.mf ? _t('yes') : _t('no'),
                    color: fragment.mf ? AppColors.orange : null,
                  ),
                  ToolCell(
                    fragment.df ? _t('yes') : _t('no'),
                    color: fragment.df ? AppColors.error : null,
                  ),
                ],
            ],
          ),
        ],
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effective = color ?? AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: effective.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: effective,
        ),
      ),
    );
  }
}
