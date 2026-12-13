import 'package:flutter/material.dart';

import '../../../core/number_format.dart';
import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../state/settings_controller.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import '../widgets/tool_select.dart';
import 'bandwidth.dart';
import 'bandwidth_lang.dart';
import 'bandwidth_strings.dart';

/// 「带宽换算」页：bps / B/s 单位互换，以及按链路带宽估算传输耗时。
class BandwidthPage extends StatefulWidget {
  const BandwidthPage({super.key});

  @override
  State<BandwidthPage> createState() => _BandwidthPageState();
}

class _BandwidthPageState extends State<BandwidthPage>
    with SingleTickerProviderStateMixin, AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('bandwidth');
  late final TabController _tabs = TabController(
    length: kBandwidthTabCount,
    initialIndex:
        (_draft.integer('tab') ?? currentSettings?.toolTabFor('bandwidth') ?? 0)
            .clamp(0, kBandwidthTabCount - 1),
    vsync: this,
  )..addListener(_onTabChanged);

  late final TextEditingController _speed = _draft.controller('speed', '1000');
  late final TextEditingController _size = _draft.controller('size', '10');
  late final TextEditingController _link = _draft.controller('link', '100');
  late final TextEditingController _efficiency = _draft.controller(
    'efficiency',
    '70',
  );

  late SpeedUnit _speedUnit =
      _draft.enumOf('speedUnit', SpeedUnit.values) ?? SpeedUnit.mbps;
  late SizeUnit _sizeUnit =
      _draft.enumOf('sizeUnit', SizeUnit.values) ?? SizeUnit.gb;
  late SpeedUnit _linkUnit =
      _draft.enumOf('linkUnit', SpeedUnit.values) ?? SpeedUnit.mbps;

  String _t(String key) => toolStr(kBandwidthStrings, key);

  @override
  void dispose() {
    _tabs
      ..removeListener(_onTabChanged)
      ..dispose();
    _speed.dispose();
    _size.dispose();
    _link.dispose();
    _efficiency.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (!mounted) return;
    if (!_tabs.indexIsChanging) _draft.set('tab', _tabs.index);
    setState(() {});
  }

  double _number(TextEditingController controller) =>
      double.tryParse(controller.text.replaceAll(',', '').trim()) ?? 0;

  String _duration(double seconds) {
    final parts = splitDuration(seconds);
    final pieces = <String>[
      if (parts.days > 0) toolStrF(kBandwidthStrings, 'day', [parts.days]),
      if (parts.hours > 0) toolStrF(kBandwidthStrings, 'hour', [parts.hours]),
      if (parts.minutes > 0)
        toolStrF(kBandwidthStrings, 'minute', [parts.minutes]),
      if (parts.seconds > 0 || seconds < 60)
        toolStrF(kBandwidthStrings, 'second', [parts.seconds]),
    ];
    return pieces.join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return ToolTabbedPage(
      title: toolText(kBandwidthLang).name,
      icon: Icons.speed_rounded,
      controller: _tabs,
      tabs: [_t('tabConvert'), _t('tabTransfer')],
      children: [_convertTab(), _transferTab()],
    );
  }

  Widget _convertTab() {
    final value = _number(_speed);
    final results = convertSpeed(value, _speedUnit);
    final bps = value * _speedUnit.bitsPerSecond;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: Column(
            children: [
              ToolNumberField(
                controller: _speed,
                onChanged: (_) => setState(() {}),
                hint: '1000',
              ),
              const SizedBox(height: 10),
              ToolSelect<SpeedUnit>(
                label: _t('unit'),
                value: _speedUnit,
                items: SpeedUnit.values,
                labelOf: (unit) => unit.label,
                onChanged: (unit) {
                  setState(() => _speedUnit = unit);
                  _draft.setEnum('speedUnit', unit);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ToolResultList(
          title: _t('result'),
          values: [
            for (final unit in SpeedUnit.values)
              ToolValue(
                unit.label,
                formatNumber(results[unit]!, significantDigits: 8),
                note: unit == _speedUnit ? _t('lineRate') : null,
              ),
          ],
          copyMessage: toolStr(kToolCommon, 'copied'),
        ),
        const SizedBox(height: 10),
        ToolHint(_t('bytesNote')),
        const SizedBox(height: 14),
        ToolResultList(
          title: _t('lineThroughput'),
          icon: Icons.download_rounded,
          values: [
            ToolValue('B/s', formatNumber(bps / 8, significantDigits: 8)),
            ToolValue('MB/s', formatNumber(bps / 8e6, significantDigits: 8)),
            ToolValue(
              'MB/s · 70%',
              formatNumber(bps * 0.7 / 8e6, significantDigits: 8),
            ),
          ],
          copyMessage: toolStr(kToolCommon, 'copied'),
        ),
      ],
    );
  }

  Widget _transferTab() {
    final efficiency = _number(_efficiency).clamp(1, 100) / 100;
    final seconds = transferSeconds(
      size: _number(_size),
      sizeUnit: _sizeUnit,
      speed: _number(_link),
      speedUnit: _linkUnit,
      efficiency: efficiency,
    );
    final totalBytes = _number(_size) * _sizeUnit.bytes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolSection(
          title: _t('transferInput'),
          icon: Icons.tune_rounded,
          child: Column(
            children: [
              ToolNumberField(
                label: _t('fileSize'),
                controller: _size,
                onChanged: (_) => setState(() {}),
                hint: '10',
              ),
              const SizedBox(height: 8),
              ToolSelect<SizeUnit>(
                value: _sizeUnit,
                items: SizeUnit.values,
                labelOf: (unit) => unit.label,
                onChanged: (unit) {
                  setState(() => _sizeUnit = unit);
                  _draft.setEnum('sizeUnit', unit);
                },
              ),
              const SizedBox(height: 12),
              ToolNumberField(
                label: _t('linkSpeed'),
                controller: _link,
                onChanged: (_) => setState(() {}),
                hint: '100',
              ),
              const SizedBox(height: 8),
              ToolSelect<SpeedUnit>(
                value: _linkUnit,
                items: SpeedUnit.values,
                labelOf: (unit) => unit.label,
                onChanged: (unit) {
                  setState(() => _linkUnit = unit);
                  _draft.setEnum('linkUnit', unit);
                },
              ),
              const SizedBox(height: 12),
              ToolNumberField(
                label: '${_t('efficiency')} (%)',
                controller: _efficiency,
                suffix: '%',
                onChanged: (_) => setState(() {}),
                hint: '70',
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _t('efficiencyHint'),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ToolResultList(
          title: _t('transferResult'),
          icon: Icons.timer_outlined,
          values: [
            ToolValue(_t('duration'), seconds > 0 ? _duration(seconds) : '—'),
            ToolValue(
              _t('durationExact'),
              seconds > 0
                  ? '${formatNumber(seconds, significantDigits: 8)} s'
                  : '—',
            ),
            ToolValue(
              _t('bitsTotal'),
              '${formatNumber(totalBytes * 8, significantDigits: 8)} bit',
            ),
          ],
          copyMessage: toolStr(kToolCommon, 'copied'),
        ),
      ],
    );
  }
}
