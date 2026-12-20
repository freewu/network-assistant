import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import 'tc_rules.dart';
import 'tc_rules_lang.dart';
import 'tc_rules_strings.dart';

/// 「tc 流量控制规则」页。
class TcRulesPage extends StatefulWidget {
  const TcRulesPage({super.key});

  @override
  State<TcRulesPage> createState() => _TcRulesPageState();
}

class _TcRulesPageState extends State<TcRulesPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('tc_rules');
  final Map<String, TextEditingController> _c =
      <String, TextEditingController>{};

  static const List<String> _textKeys = [
    'dev',
    'ifbDev',
    'rate',
    'total',
    'ceil',
    'burstKb',
    'latencyMs',
    'delayMs',
    'jitterMs',
    'lossPct',
    'duplicate',
    'corrupt',
    'reorder',
    'gap',
    'netemLimit',
    'filterPort',
    'filterIp',
    'classId',
    'defaultClass',
    'prio',
    'handle',
  ];

  @override
  void initState() {
    super.initState();
    for (final key in _textKeys) {
      _c[key] = _draft.controller(key, kDefaultTcValues[key]!);
    }
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _t(String key) => toolStr(kTcRulesStrings, key);

  String _s(String key, String fallback) => _draft.text(key) ?? fallback;

  TcConfig _config() => TcConfig(
    dev: _c['dev']!.text,
    mode: _s('mode', 'htb'),
    direction: _s('direction', 'egress'),
    ifbDev: _c['ifbDev']!.text,
    rate: _c['rate']!.text,
    rateUnit: _s('rateUnit', 'mbit'),
    total: _c['total']!.text,
    totalUnit: _s('totalUnit', 'mbit'),
    ceil: _c['ceil']!.text,
    ceilUnit: _s('ceilUnit', 'mbit'),
    burstKb: _c['burstKb']!.text,
    latencyMs: _c['latencyMs']!.text,
    delayMs: _c['delayMs']!.text,
    jitterMs: _c['jitterMs']!.text,
    lossPct: _c['lossPct']!.text,
    duplicate: _c['duplicate']!.text,
    corrupt: _c['corrupt']!.text,
    reorder: _c['reorder']!.text,
    gap: _c['gap']!.text,
    netemLimit: _c['netemLimit']!.text,
    filterKind: _s('filterKind', 'none'),
    filterPort: _c['filterPort']!.text,
    filterIp: _c['filterIp']!.text,
    filterProto: _s('filterProto', 'tcp'),
    classId: _c['classId']!.text,
    defaultClass: _c['defaultClass']!.text,
    prio: _c['prio']!.text,
    handle: _c['handle']!.text,
    sfq: _draft.flag('sfq', fallback: true),
  );

  void _applyPreset(TcPreset p) {
    for (final e in p.config.entries) {
      if (kDefaultTcValues.containsKey(e.key)) {
        _c[e.key]!.text = e.value;
      }
      _draft.set(e.key, e.value);
    }
    setState(() {});
  }

  void _reset() {
    for (final key in _textKeys) {
      _c[key]!.text = kDefaultTcValues[key]!;
      _draft.set(key, kDefaultTcValues[key]);
    }
    for (final key in [
      'mode',
      'direction',
      'rateUnit',
      'totalUnit',
      'ceilUnit',
      'filterKind',
      'filterProto',
    ]) {
      _draft.set(key, kDefaultTcValues[key]);
    }
    _draft.setFlag('sfq', true);
    setState(() {});
  }

  Widget _select({
    required String labelKey,
    required String field,
    required String fallback,
    required List<String> values,
    required List<String> labelKeys,
  }) {
    final current = _s(field, fallback);
    final value = values.contains(current) ? current : values[0];
    return SizedBox(
      width: 210,
      child: DropdownButtonFormField<String>(
        key: ValueKey('${field}_$value'),
        isExpanded: true,
        initialValue: value,
        isDense: true,
        decoration: InputDecoration(
          labelText: _t(labelKey),
          isDense: true,
          border: const OutlineInputBorder(),
        ),
        items: [
          for (var i = 0; i < values.length; i++)
            DropdownMenuItem(
              value: values[i],
              child: Text(
                _t(labelKeys[i]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ),
        ],
        onChanged: (v) {
          if (v == null) return;
          _draft.set(field, v);
          setState(() {});
        },
      ),
    );
  }

  Widget _numField(String labelKey, String field, {String? hintKey}) {
    return SizedBox(
      width: 160,
      child: ToolTextField(
        label: _t(labelKey),
        controller: _c[field]!,
        hint: hintKey == null ? null : _t(hintKey),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  Widget _listSelect({
    required String field,
    required String fallback,
    required List<String> values,
    required List<String> labels,
  }) {
    final current = _s(field, fallback);
    final value = values.contains(current) ? current : values[0];
    return SizedBox(
      width: 90,
      child: DropdownButtonFormField<String>(
        key: ValueKey('${field}_$value'),
        isExpanded: true,
        initialValue: value,
        isDense: true,
        decoration: const InputDecoration(
          isDense: true,
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        ),
        items: [
          for (var i = 0; i < values.length; i++)
            DropdownMenuItem(
              value: values[i],
              child: Text(
                labels[i],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11.5),
              ),
            ),
        ],
        onChanged: (v) {
          if (v == null) return;
          _draft.set(field, v);
          setState(() {});
        },
      ),
    );
  }

  Widget _rateField(String labelKey, String valueKey, String unitKey) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _t(labelKey),
          style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 3),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 128,
              child: TextField(
                controller: _c[valueKey],
                decoration: InputDecoration(
                  isDense: true,
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 10,
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 4),
            _listSelect(
              field: unitKey,
              fallback: 'mbit',
              values: kTcRateUnits,
              labels: kTcRateUnits,
            ),
          ],
        ),
      ],
    );
  }

  Widget _codeBlock(String titleKey, List<String> lines, {String? hintKey}) {
    return ToolSection(
      title: _t(titleKey),
      icon: Icons.code_rounded,
      trailing: TextButton.icon(
        onPressed: () => copyToolText(context, lines.join('\n'), _t('copied')),
        icon: const Icon(Icons.copy_rounded, size: 15),
        label: Text(_t('copy')),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hintKey != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                _t(hintKey),
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          SelectableText(
            lines.join('\n'),
            style: TextStyle(
              fontSize: 11.5,
              height: 1.55,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cfg = _config();
    final plan = buildTcPlan(cfg);
    final presetName = _draft.text('preset');
    return ToolPage(
      title: toolText(kTcRulesLang).name,
      icon: Icons.tune_rounded,
      children: [
        ToolSection(
          title: _t('presets'),
          icon: Icons.auto_fix_high_rounded,
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final p in kTcPresets)
                ChoiceChip(
                  label: Text(
                    _t(p.nameKey),
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  tooltip: _t(p.descKey),
                  selected: presetName == p.nameKey,
                  onSelected: (_) {
                    _draft.set('preset', p.nameKey);
                    _applyPreset(p);
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('mode'),
          icon: Icons.settings_input_component_rounded,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.start,
            children: [
              _select(
                labelKey: 'mode',
                field: 'mode',
                fallback: 'htb',
                values: kTcModes,
                labelKeys: kTcModeKeys,
              ),
              _select(
                labelKey: 'direction',
                field: 'direction',
                fallback: 'egress',
                values: kTcDirections,
                labelKeys: kTcDirectionKeys,
              ),
              _numField('dev', 'dev'),
              if (cfg.direction == 'ingress') _numField('ifbDev', 'ifbDev'),
              if (cfg.mode != 'netem') _rateField('rate', 'rate', 'rateUnit'),
              if (cfg.mode == 'htb') ...[
                _rateField('total', 'total', 'totalUnit'),
                _rateField('ceil', 'ceil', 'ceilUnit'),
              ],
              if (cfg.mode == 'tbf') ...[
                _numField('burstKb', 'burstKb', hintKey: 'burstHint'),
                _numField('latencyMs', 'latencyMs', hintKey: 'latencyHint'),
              ],
              if (cfg.mode == 'netem') ...[
                _numField('delayMs', 'delayMs'),
                _numField('jitterMs', 'jitterMs'),
                _numField('lossPct', 'lossPct'),
                _numField('duplicate', 'duplicate'),
                _numField('corrupt', 'corrupt'),
                _numField('reorder', 'reorder'),
                _numField('gap', 'gap'),
                _numField('netemLimit', 'netemLimit'),
              ],
            ],
          ),
        ),
        if (cfg.mode == 'htb') ...[
          const SizedBox(height: 10),
          ToolSection(
            title: _t('filterKind'),
            icon: Icons.filter_alt_outlined,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.start,
              children: [
                _select(
                  labelKey: 'filterKind',
                  field: 'filterKind',
                  fallback: 'none',
                  values: kTcFilterKinds,
                  labelKeys: kTcFilterKindKeys,
                ),
                if (cfg.filterKind == 'port') ...[
                  _numField('filterPortLabel', 'filterPort'),
                  _select(
                    labelKey: 'proto',
                    field: 'filterProto',
                    fallback: 'tcp',
                    values: kTcPortProtos,
                    labelKeys: kTcPortProtos,
                  ),
                ],
                if (cfg.filterKind == 'ip')
                  _numField('filterIpLabel', 'filterIp'),
                if (cfg.filterKind == 'proto')
                  _select(
                    labelKey: 'proto',
                    field: 'filterProto',
                    fallback: 'tcp',
                    values: kTcProtoProtos,
                    labelKeys: kTcProtoProtos,
                  ),
                _numField('classId', 'classId'),
                _numField(
                  'defaultClass',
                  'defaultClass',
                  hintKey: 'defaultClassHint',
                ),
                _numField('prio', 'prio'),
                _numField('handle', 'handle'),
              ],
            ),
          ),
          CheckboxListTile(
            value: cfg.sfq,
            onChanged: (v) {
              _draft.setFlag('sfq', v ?? false);
              setState(() {});
            },
            title: Text(_t('sfq'), style: const TextStyle(fontSize: 12.5)),
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ],
        const SizedBox(height: 8),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: _reset,
              icon: const Icon(Icons.restart_alt_rounded, size: 16),
              label: Text(_t('reset')),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (plan.errors.isNotEmpty)
          ToolSection(
            title: _t('errorsTitle'),
            icon: Icons.error_outline_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final code in plan.errors)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: ToolHint(
                      '· ${_t('e-$code')}',
                      tone: ToolHintTone.error,
                    ),
                  ),
              ],
            ),
          )
        else ...[
          if (plan.warnings.isNotEmpty) ...[
            ToolSection(
              title: _t('warningsTitle'),
              icon: Icons.warning_amber_rounded,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final code in plan.warnings)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '· ${_t('w-$code')}',
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.5,
                          color: AppColors.warning,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          _codeBlock('addTitle', plan.add),
          const SizedBox(height: 10),
          _codeBlock('viewTitle', plan.view),
          const SizedBox(height: 10),
          _codeBlock('clearTitle', plan.clear, hintKey: 'clearHint'),
        ],
      ],
    );
  }
}
