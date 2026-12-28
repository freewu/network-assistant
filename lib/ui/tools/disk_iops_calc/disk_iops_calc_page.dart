import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import '../widgets/tool_select.dart';
import '../widgets/tool_table.dart';
import 'disk_iops_calc.dart';
import 'disk_iops_calc_lang.dart';
import 'disk_iops_calc_strings.dart';

/// 「磁盘 IOPS / RAID 性能估算器」。
class DiskIopsCalcPage extends StatefulWidget {
  const DiskIopsCalcPage({super.key});

  @override
  State<DiskIopsCalcPage> createState() => _DiskIopsCalcPageState();
}

class _DiskIopsCalcPageState extends State<DiskIopsCalcPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('disk_iops_calc');

  late final Map<String, TextEditingController> _c = {
    'capVal': _draft.controller('capVal', '4'),
    'disks': _draft.controller('disks', '4'),
    'diskIops': _draft.controller('diskIops', '90'),
    'diskSeq': _draft.controller('diskSeq', '180'),
    'diskLatency': _draft.controller('diskLatency', '8.3'),
    'rebuildMbps': _draft.controller('rebuildMbps', '80'),
    'readPct': _draft.controller('readPct', '70'),
    'groupSize': _draft.controller('groupSize', '4'),
  };

  late RaidLevel _level =
      _draft.enumOf('level', RaidLevel.values) ?? RaidLevel.raid5;
  late String _capUnit = _draft.text('capUnit') == 'GB' ? 'GB' : 'TB';

  String _t(String key) => toolStr(kDiskIopsCalcStrings, key);

  String _tf(String key, List<Object?> args) =>
      toolStrF(kDiskIopsCalcStrings, key, args);

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  double _v(String key) => double.tryParse(_c[key]!.text.trim()) ?? 0;

  IopsInput get _input {
    final capGb = _capUnit == 'TB' ? _v('capVal') * 1000 : _v('capVal');
    return IopsInput(
      level: _level,
      disks: _v('disks'),
      capGb: capGb,
      diskIops: _v('diskIops'),
      diskSeqMbps: _v('diskSeq'),
      diskLatencyMs: _v('diskLatency'),
      rebuildMbps: _v('rebuildMbps'),
      readPct: _v('readPct'),
      groupSize: _v('groupSize'),
    );
  }

  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : '$v';

  static String _capNum(double gb, String unit) {
    if (unit == 'TB') return _fmt(gb / 1000);
    return _fmt(gb);
  }

  void _applyPreset(IopsPreset preset) {
    final i = preset.input;
    _c['disks']!.text = _fmt(i.disks);
    _c['diskIops']!.text = _fmt(i.diskIops);
    _c['diskSeq']!.text = _fmt(i.diskSeqMbps);
    _c['diskLatency']!.text = _fmt(i.diskLatencyMs);
    _c['rebuildMbps']!.text = _fmt(i.rebuildMbps);
    _c['readPct']!.text = _fmt(i.readPct);
    _c['groupSize']!.text = _fmt(i.groupSize);
    final useTb = i.capGb >= 1000 && i.capGb % 1000 == 0;
    final unit = useTb ? 'TB' : 'GB';
    _c['capVal']!.text = _capNum(i.capGb, unit);
    _draft.set('capUnit', unit);
    _draft.setEnum('level', i.level);
    setState(() {
      _level = i.level;
      _capUnit = unit;
    });
  }

  void _applyDiskType(DiskType d) {
    _c['diskIops']!.text = _fmt(d.randomIops);
    _c['diskSeq']!.text = _fmt(d.seqMbps);
    _c['diskLatency']!.text = _fmt(d.latencyMs);
    setState(() {});
  }

  void _setReadPct(double pct) {
    _c['readPct']!.text = _fmt(pct);
    setState(() {});
  }

  Widget _num(
    String key,
    String labelKey, {
    String suffix = '',
    double width = 180,
  }) => SizedBox(
    width: width,
    child: ToolNumberField(
      label: _t(labelKey),
      controller: _c[key]!,
      suffix: suffix,
      onChanged: (_) => setState(() {}),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final inp = _input;
    final errors = validateIops(inp);
    final r = calcIops(inp);
    final meta = kRaidMeta[_level]!;
    final hourUnit = _t('uHour');
    final minuteUnit = _t('uMinute');
    final copied = toolStr(kToolCommon, 'copied');

    bool diskMatch(DiskType d) =>
        inp.diskIops == d.randomIops &&
        inp.diskSeqMbps == d.seqMbps &&
        inp.diskLatencyMs == d.latencyMs;

    final readPresets = [
      (100.0, 'readOnly'),
      (70.0, 'read70'),
      (50.0, 'read50'),
      (30.0, 'read30'),
      (0.0, 'writeOnly'),
    ];

    return ToolPage(
      title: toolText(kDiskIopsCalcLang).name,
      icon: Icons.sd_storage_outlined,
      children: [
        ToolHint(_t('desc')),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('diskTypeTitle'),
          icon: Icons.dns_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final d in kDiskTypes)
                    OutlinedButton(
                      onPressed: () => _applyDiskType(d),
                      child: Text(d.label),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _tf('baseline', [
                  formatNumber(inp.diskIops),
                  formatNumber(inp.diskSeqMbps),
                  formatLatency(inp.diskLatencyMs),
                ]),
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('presetsTitle'),
          icon: Icons.auto_fix_high_rounded,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in kIopsPresets)
                OutlinedButton(
                  onPressed: () => _applyPreset(p),
                  child: Text(_t(p.labelKey)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('arrayParams'),
          icon: Icons.tune_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SizedBox(
                    width: 160,
                    child: ToolSelect<RaidLevel>(
                      label: _t('raidLevel'),
                      value: _level,
                      items: kRaidLevels,
                      labelOf: (v) => v.label,
                      onChanged: (v) {
                        _draft.setEnum('level', v);
                        setState(() => _level = v);
                      },
                    ),
                  ),
                  _num('disks', 'disks', suffix: _t('uBlocks')),
                  if (meta.groupMin != null)
                    _num('groupSize', 'groupSize', suffix: _t('uBlocks')),
                  SizedBox(
                    width: 260,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: ToolNumberField(
                            label: _t('diskCap'),
                            controller: _c['capVal']!,
                            suffix: _capUnit,
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: SegmentedButton<String>(
                            segments: const [
                              ButtonSegment(value: 'TB', label: Text('TB')),
                              ButtonSegment(value: 'GB', label: Text('GB')),
                            ],
                            selected: {_capUnit},
                            showSelectedIcon: false,
                            style: const ButtonStyle(
                              visualDensity: VisualDensity.compact,
                            ),
                            onSelectionChanged: (set) {
                              final next = set.first;
                              _draft.set('capUnit', next);
                              setState(() => _capUnit = next);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  _num('diskIops', 'diskIops'),
                  _num('diskSeq', 'diskSeq', suffix: _t('uMbPerSec')),
                  _num('diskLatency', 'diskLatency', suffix: 'ms'),
                  _num('rebuildMbps', 'rebuildMbps', suffix: _t('uMbPerSec')),
                  _num('readPct', 'readPct', suffix: _t('uPercent')),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final (pct, key) in readPresets)
                    inp.readPct == pct
                        ? FilledButton(
                            onPressed: () => _setReadPct(pct),
                            style: FilledButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                            ),
                            child: Text(_t(key)),
                          )
                        : OutlinedButton(
                            onPressed: () => _setReadPct(pct),
                            style: OutlinedButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                            ),
                            child: Text(_t(key)),
                          ),
                ],
              ),
            ],
          ),
        ),
        if (errors.isNotEmpty) ...[
          const SizedBox(height: 10),
          ToolSection(
            title: _t('errorsTitle'),
            icon: Icons.error_outline_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in errors)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: ToolHint(
                      '· ${_tf(e.key, e.args)}',
                      tone: ToolHintTone.error,
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        ToolSection(
          title: _t('results'),
          icon: Icons.speed_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _tf('mixedTitle', [
                  _level.label,
                  _fmt(inp.readPct),
                  _fmt(r.writePct),
                ]),
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    formatNumber(r.mixedIops, digits: 1),
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text('IOPS', style: TextStyle(fontSize: 14)),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                _tf('mixedNote', [
                  r.random4kMbps.toStringAsFixed(2),
                  formatNumber(r.mixedSeqMbps),
                ]),
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolResultList(
          title: _t('results'),
          icon: Icons.fact_check_outlined,
          copyMessage: copied,
          values: [
            ToolValue(_t('maxRead'), formatNumber(r.maxReadIops)),
            ToolValue(_t('maxWrite'), formatNumber(r.maxWriteIops, digits: 1)),
            ToolValue(_t('seqRead'), '${formatNumber(r.seqReadMbps)} MB/s'),
            ToolValue(_t('seqWrite'), '${formatNumber(r.seqWriteMbps)} MB/s'),
            ToolValue(_t('writePenalty'), '${_fmt(r.layout.writePenalty)}×'),
            ToolValue(_t('readParallel'), '×${r.layout.readParallel}'),
            ToolValue(
              _t('random4k'),
              '${r.random4kMbps.toStringAsFixed(2)} MB/s',
            ),
            ToolValue(
              _t('rebuildTime'),
              formatHours(
                r.rebuildHours,
                hourUnit: hourUnit,
                minuteUnit: minuteUnit,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('latencyTitle'),
          icon: Icons.timer_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _tf('latencySummary', [
                  formatLatency(r.readLatencyMs),
                  formatLatency(r.writeLatencyMs),
                  formatHours(
                    r.rebuildHours,
                    hourUnit: hourUnit,
                    minuteUnit: minuteUnit,
                  ),
                  '${_c['capVal']!.text.trim()} $_capUnit',
                  formatNumber(
                    inp.rebuildMbps < inp.diskSeqMbps
                        ? inp.rebuildMbps
                        : inp.diskSeqMbps,
                  ),
                ]),
                style: const TextStyle(fontSize: 12.5, height: 1.55),
              ),
              const SizedBox(height: 6),
              Text(
                _tf('layoutSummary', [
                  r.layout.dataDisks,
                  r.layout.parityDisks,
                  r.layout.spareDisks,
                  formatCapGb(r.layout.usableGb),
                  _t(meta.sceneKey),
                ]),
                style: TextStyle(
                  fontSize: 12,
                  height: 1.55,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolTable(
          title: _t('diskTableTitle'),
          icon: Icons.table_chart_outlined,
          headers: [
            _t('hType'),
            _t('hRandomIops'),
            _t('hSeq'),
            _t('hLatency'),
            _t('hScene'),
          ],
          rows: [
            for (final d in kDiskTypes)
              [
                ToolCell(
                  diskMatch(d) ? '${d.label} · ${_t('current')}' : d.label,
                  mono: true,
                ),
                ToolCell(
                  formatNumber(d.randomIops),
                  color: diskMatch(d) ? AppColors.primary : null,
                ),
                ToolCell('${formatNumber(d.seqMbps)} MB/s'),
                ToolCell(formatLatency(d.latencyMs)),
                ToolCell(_t(d.sceneKey)),
              ],
          ],
          flex: const [3, 2, 2, 2, 4],
        ),
        const SizedBox(height: 8),
        ToolHint(_t('tableNote')),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('notesTitle'),
          icon: Icons.notes_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 1; i <= 6; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text(
                    '· ${_t('note$i')}',
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.55,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
