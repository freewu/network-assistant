import 'package:flutter/material.dart';

import '../../../core/number_format.dart';
import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../bandwidth/bandwidth.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import '../widgets/tool_select.dart';
import 'bdp.dart';
import 'bdp_lang.dart';
import 'bdp_strings.dart';

/// 「带宽时延」页：按带宽与 RTT 算 BDP，并给出吃满带宽所需的 TCP 窗口。
class BdpPage extends StatefulWidget {
  const BdpPage({super.key});

  @override
  State<BdpPage> createState() => _BdpPageState();
}

class _BdpPageState extends State<BdpPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('bdp');

  late final TextEditingController _speed = _draft.controller('speed', '100');
  late final TextEditingController _rtt = _draft.controller('rtt', '40');
  late SpeedUnit _unit = _draft.enumOf('unit', kBdpUnits) ?? SpeedUnit.mbps;

  String _t(String key) => toolStr(kBdpStrings, key);

  @override
  void dispose() {
    _speed.dispose();
    _rtt.dispose();
    super.dispose();
  }

  double _number(TextEditingController controller) =>
      double.tryParse(controller.text.replaceAll(',', '').trim()) ?? 0;

  @override
  Widget build(BuildContext context) {
    final bitsPerSecond = _number(_speed) * _unit.bitsPerSecond;
    final rttMs = _number(_rtt);
    final ok = bitsPerSecond > 0 && rttMs > 0;
    final bdp = BdpResult(bitsPerSecond: bitsPerSecond, rttMs: rttMs);
    String value(String text) => ok ? text : '';

    return ToolPage(
      title: toolText(kBdpLang).name,
      icon: Icons.linear_scale_rounded,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.tune_rounded,
          child: Column(
            children: [
              ToolNumberField(
                label: _t('bandwidth'),
                controller: _speed,
                hint: '100',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              ToolSelect<SpeedUnit>(
                label: _t('unit'),
                value: _unit,
                items: kBdpUnits,
                labelOf: (unit) => unit.label,
                onChanged: (unit) {
                  setState(() => _unit = unit);
                  _draft.setEnum('unit', unit);
                },
              ),
              const SizedBox(height: 12),
              ToolNumberField(
                label: '${_t('rtt')} (ms)',
                controller: _rtt,
                suffix: 'ms',
                hint: '40',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: ToolHint(_t('rttHint')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ToolResultList(
          title: _t('result'),
          values: [
            ToolValue(
              _t('bdpBytes'),
              value('${formatNumber(bdp.bytes, significantDigits: 8)} B'),
            ),
            ToolValue(
              _t('bdpKib'),
              value('${formatNumber(bdp.kib, significantDigits: 8)} KiB'),
            ),
            ToolValue(
              _t('bdpMib'),
              value('${formatNumber(bdp.mib, significantDigits: 8)} MiB'),
            ),
            ToolValue(
              _t('bdpBits'),
              value('${formatNumber(bdp.bits, significantDigits: 8)} bit'),
            ),
            ToolValue(
              _t('segments'),
              value(formatNumber(bdp.segments, significantDigits: 6)),
              note: toolStrF(kBdpStrings, 'segmentsNote', [kMss]),
            ),
            ToolValue(
              _t('windowScale'),
              value(
                toolStrF(kBdpStrings, 'windowScaleValue', [bdp.windowScale]),
              ),
              note: ok ? _t('windowScaleNote') : null,
            ),
            ToolValue(
              _t('throughput64k'),
              value(formatBitRate(bdp.throughputWithWindow(65536))),
              note: ok ? _t('throughput64kNote') : null,
            ),
          ],
          copyMessage: toolStr(kToolCommon, 'copied'),
        ),
        const SizedBox(height: 10),
        if (ok)
          ToolHint(_t('formula'))
        else
          ToolHint(_t('empty'), tone: ToolHintTone.warning),
        const SizedBox(height: 14),
        ToolResultList(
          title: _t('rttReference'),
          icon: Icons.timelapse_rounded,
          values: [
            for (final row in kRttReferences) ToolValue(_t(row.id), row.text),
          ],
        ),
        const SizedBox(height: 12),
        ToolResultList(
          title: _t('bandwidthReference'),
          icon: Icons.speed_rounded,
          values: [
            for (final row in kBandwidthReferences)
              ToolValue(_t(row.id), row.text),
          ],
        ),
      ],
    );
  }
}
