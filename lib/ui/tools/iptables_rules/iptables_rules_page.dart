import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../state/settings_controller.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_select.dart';
import '../widgets/tool_table.dart';
import 'iptables_rules.dart';
import 'iptables_rules_lang.dart';
import 'iptables_rules_strings.dart';

/// 「iptables 规则」页：简单配置 / 解析 / 生成三个页签。
class IptablesRulesPage extends StatefulWidget {
  const IptablesRulesPage({super.key});

  @override
  State<IptablesRulesPage> createState() => _IptablesRulesPageState();
}

class _IptablesRulesPageState extends State<IptablesRulesPage>
    with SingleTickerProviderStateMixin, AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('iptables_rules');
  late final TabController _tabs = TabController(
    length: kIptablesRulesTabCount,
    initialIndex:
        (_draft.integer('tab') ??
                currentSettings?.toolTabFor('iptables_rules') ??
                0)
            .clamp(0, kIptablesRulesTabCount - 1),
    vsync: this,
  )..addListener(_onTabChanged);

  // 简单配置
  late final _simplePort = _c('simplePort', '80');
  late final _sourceIp = _c('sourceIp', '');
  late final _sourceNet = _c('sourceNet', '');
  late final _targetIp = _c('targetIp', '');
  late final _targetPort = _c('targetPort', '');
  late final _outIface = _c('outIface', 'eth0');
  late final _simpleComment = _c('simpleComment', '');

  // 解析
  late final _parseText = _c('parseText', '');
  IptablesParseResult? _parsed;
  int? _selectedRule;

  // 生成
  late final _genChain = _c('genChain', 'INPUT');
  late final _genPosition = _c('genPosition', '1');
  late final _genTarget = _c('genTarget', 'ACCEPT');
  late final _genSource = _c('genSource', '');
  late final _genDestination = _c('genDestination', '');
  late final _genInIface = _c('genInIface', '');
  late final _genOutIface = _c('genOutIface', '');
  late final _genSport = _c('genSport', '');
  late final _genDport = _c('genDport', '');
  late final _genStates = _c('genStates', '');
  late final _genIcmpType = _c('genIcmpType', '');
  late final _genLimit = _c('genLimit', '');
  late final _genLimitBurst = _c('genLimitBurst', '');
  late final _genExtra = _c('genExtra', '');
  late final _genComment = _c('genComment', '');
  late final Map<String, TextEditingController> _argC = {
    for (final k in kTargetArgFlags.keys) k: _c('arg_$k', ''),
  };

  TextEditingController _c(String field, String fallback) =>
      _draft.controller(field, fallback);

  @override
  void dispose() {
    _tabs
      ..removeListener(_onTabChanged)
      ..dispose();
    for (final c in [
      _simplePort,
      _sourceIp,
      _sourceNet,
      _targetIp,
      _targetPort,
      _outIface,
      _simpleComment,
      _parseText,
      _genChain,
      _genPosition,
      _genTarget,
      _genSource,
      _genDestination,
      _genInIface,
      _genOutIface,
      _genSport,
      _genDport,
      _genStates,
      _genIcmpType,
      _genLimit,
      _genLimitBurst,
      _genExtra,
      _genComment,
      ..._argC.values,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _onTabChanged() {
    if (!mounted) return;
    if (!_tabs.indexIsChanging) _draft.set('tab', _tabs.index);
    setState(() {});
  }

  String _t(String key) => toolStr(kIptablesRulesStrings, key);
  String _s(String key, String fallback) => _draft.text(key) ?? fallback;

  SimpleConfig _simpleConfig() => SimpleConfig(
    scene: _s('scene', 'open'),
    protocol: _s('simpleProtocol', 'tcp'),
    port: _simplePort.text,
    sourceIp: _sourceIp.text,
    sourceNet: _sourceNet.text,
    targetIp: _targetIp.text,
    targetPort: _targetPort.text,
    outIface: _outIface.text,
    comment: _simpleComment.text,
  );

  RuleConfig _ruleConfig() => RuleConfig(
    table: _s('genTable', 'filter'),
    op: _s('genOp', 'A'),
    chain: _genChain.text,
    position: _genPosition.text,
    protocol: _s('genProtocol', ''),
    source: _genSource.text,
    destination: _genDestination.text,
    inIface: _genInIface.text,
    outIface: _genOutIface.text,
    sport: _genSport.text,
    dport: _genDport.text,
    states: _genStates.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList(),
    target: _genTarget.text,
    args: {for (final e in _argC.entries) e.key: e.value.text},
    limit: _genLimit.text,
    limitBurst: _genLimitBurst.text,
    icmpType: _genIcmpType.text,
    comment: _genComment.text,
    extra: _genExtra.text,
  );

  Widget _numWidth(Widget child, [double width = 210]) =>
      SizedBox(width: width, child: child);

  Widget _select({
    String? labelKey,
    required String field,
    required String fallback,
    required List<String> values,
    String Function(String)? labelOf,
    double width = 210,
  }) {
    final current = _s(field, fallback);
    final value = values.contains(current) ? current : values[0];
    return _numWidth(
      ToolSelect<String>(
        key: ValueKey('$field-$value'),
        label: labelKey == null ? null : _t(labelKey),
        value: value,
        items: values,
        labelOf: labelOf ?? (v) => v,
        onChanged: (v) {
          _draft.set(field, v);
          setState(() {});
        },
      ),
      width,
    );
  }

  Widget _textField(
    String labelKey,
    TextEditingController controller, {
    String? hint,
    double width = 210,
  }) {
    return _numWidth(
      ToolTextField(
        label: _t(labelKey),
        controller: controller,
        hint: hint,
        onChanged: (_) => setState(() {}),
      ),
      width,
    );
  }

  Widget _codeBlock(String title, List<String> lines) {
    if (lines.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ToolSection(
        title: title,
        icon: Icons.code_rounded,
        trailing: TextButton.icon(
          onPressed: () =>
              copyToolText(context, lines.join('\n'), _t('copied')),
          icon: const Icon(Icons.copy_rounded, size: 15),
          label: Text(_t('copy')),
        ),
        child: SelectableText(
          lines.join('\n'),
          style: TextStyle(
            fontSize: 11.5,
            height: 1.55,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _messages(List<String> codes, String prefix, ToolHintTone tone) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final code in codes)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: ToolHint('· ${_t('$prefix-$code')}', tone: tone),
          ),
      ],
    );
  }

  void _setGenField(String field, String value) {
    _draft.set(field, value);
  }

  void _resetGenerate() {
    _setGenField('genTable', 'filter');
    _setGenField('genOp', 'A');
    _genChain.text = 'INPUT';
    _genPosition.text = '1';
    _setGenField('genProtocol', '');
    _genTarget.text = 'ACCEPT';
    for (final c in [
      _genSource,
      _genDestination,
      _genInIface,
      _genOutIface,
      _genSport,
      _genDport,
      _genStates,
      _genIcmpType,
      _genLimit,
      _genLimitBurst,
      _genExtra,
      _genComment,
      ..._argC.values,
    ]) {
      c.text = '';
    }
  }

  void _loadRule(IpRule r) {
    final cfg = ruleToConfig(r);
    _setGenField('genTable', cfg.table);
    _setGenField('genOp', cfg.op);
    _genChain.text = cfg.chain.isEmpty
        ? (kBuiltinChains[cfg.table]?.first ?? 'INPUT')
        : cfg.chain;
    _genPosition.text = cfg.position;
    _setGenField('genProtocol', cfg.protocol);
    _genTarget.text = cfg.target;
    _genSource.text = cfg.source;
    _genDestination.text = cfg.destination;
    _genInIface.text = cfg.inIface;
    _genOutIface.text = cfg.outIface;
    _genSport.text = cfg.sport;
    _genDport.text = cfg.dport;
    _genStates.text = cfg.states.join(',');
    _genIcmpType.text = cfg.icmpType;
    _genLimit.text = cfg.limit;
    _genLimitBurst.text = cfg.limitBurst;
    _genExtra.text = '';
    _genComment.text = cfg.comment;
    for (final key in _argC.keys) {
      _argC[key]!.text = cfg.args[key] ?? '';
    }
    _tabs.animateTo(2);
    _draft.set('tab', 2);
    setState(() {});
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(_t('loadedToGenerate'))));
  }

  Widget _simpleTab() {
    final sc = _simpleConfig();
    final plan = buildSimplePlan(sc);
    final scene = sc.scene;
    final hintKey = kSimpleScenes
        .firstWhere((s) => s.$1 == scene, orElse: () => kSimpleScenes.first)
        .$3;
    final all = [
      ...plan.commands,
      ...plan.extra,
      ...plan.view,
      ...plan.remove,
      ...plan.persist,
    ].join('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolSection(
          title: _t('tabSimple'),
          icon: Icons.tune_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.start,
                children: [
                  _select(
                    labelKey: 'scene',
                    field: 'scene',
                    fallback: 'open',
                    values: [for (final s in kSimpleScenes) s.$1],
                    labelOf: (v) =>
                        _t(kSimpleScenes.firstWhere((s) => s.$1 == v).$2),
                  ),
                  if (scene == 'open' || scene == 'forward')
                    _select(
                      labelKey: 'protocol',
                      field: 'simpleProtocol',
                      fallback: 'tcp',
                      values: const ['tcp', 'udp'],
                      width: 120,
                    ),
                  if (scene == 'open' || scene == 'forward')
                    _textField('port', _simplePort, hint: '80,443'),
                  if (scene == 'blockIp')
                    _textField('sourceIp', _sourceIp, hint: '203.0.113.10'),
                  if (scene == 'blockNet')
                    _textField('sourceNet', _sourceNet, hint: '203.0.113.0/24'),
                  if (scene == 'forward') ...[
                    _textField('targetIp', _targetIp, hint: '10.0.0.5'),
                    _textField('targetPort', _targetPort, hint: '8080'),
                    _textField('outIface', _outIface, hint: 'eth0'),
                  ],
                  _textField('comment', _simpleComment, hint: 'SSH'),
                ],
              ),
              const SizedBox(height: 8),
              ToolHint(_t(hintKey)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      _draft.set('scene', 'open');
                      _draft.set('simpleProtocol', 'tcp');
                      _simplePort.text = '80';
                      _sourceIp.text = '';
                      _sourceNet.text = '';
                      _targetIp.text = '';
                      _targetPort.text = '';
                      _outIface.text = 'eth0';
                      _simpleComment.text = '';
                      setState(() {});
                    },
                    icon: const Icon(Icons.restart_alt_rounded, size: 16),
                    label: Text(_t('reset')),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: plan.commands.isEmpty
                        ? null
                        : () => copyToolText(context, all, _t('copied')),
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: Text(_t('copyAll')),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (plan.errors.isNotEmpty)
          ToolSection(
            title: _t('errorsTitle'),
            icon: Icons.error_outline_rounded,
            child: _messages(plan.errors, 'e', ToolHintTone.error),
          )
        else ...[
          if (plan.warnings.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ToolSection(
                title: _t('warningsTitle'),
                icon: Icons.warning_amber_rounded,
                child: _messages(plan.warnings, 'w', ToolHintTone.warning),
              ),
            ),
          _codeBlock(_t('commandsTitle'), plan.commands),
          _codeBlock(_t('extraTitle'), plan.extra),
          _codeBlock(_t('viewTitle'), plan.view),
          _codeBlock(_t('removeTitle'), plan.remove),
          _codeBlock(_t('persistTitle'), plan.persist),
        ],
      ],
    );
  }

  String _matchSummary(IpRule r) {
    final out = <String>[];
    if (r.protocol.isNotEmpty) out.add('-p ${r.protocol}');
    if (r.source.isNotEmpty) out.add('-s ${r.source}');
    if (r.destination.isNotEmpty) out.add('-d ${r.destination}');
    if (r.inIface.isNotEmpty) out.add('-i ${r.inIface}');
    if (r.outIface.isNotEmpty) out.add('-o ${r.outIface}');
    if (r.sport.isNotEmpty) {
      out.add('${r.sport.contains(',') ? '--sports' : '--sport'} ${r.sport}');
    }
    if (r.dport.isNotEmpty) {
      out.add('${r.dport.contains(',') ? '--dports' : '--dport'} ${r.dport}');
    }
    if (r.icmpType.isNotEmpty) out.add('--icmp-type ${r.icmpType}');
    if (r.states.isNotEmpty) out.add('--state ${r.states.join(',')}');
    if (r.limit.isNotEmpty) out.add('--limit ${r.limit}');
    if (r.limitBurst.isNotEmpty) out.add('--limit-burst ${r.limitBurst}');
    return out.isEmpty ? '-' : out.join(' ');
  }

  String _targetSummary(IpRule r) {
    if (r.op == 'P') return r.policy;
    if (r.target.isEmpty) return '';
    final extras = r.args.entries
        .where((e) => e.value.isNotEmpty)
        .map((e) => '${kTargetArgFlags[e.key] ?? e.key} ${e.value}');
    return ['-j ${r.target}', ...extras].join(' ');
  }

  String _tableText(List<IpRule> rules) => rules
      .map(
        (r) => [
          r.index,
          r.table,
          r.chain,
          r.op,
          _matchSummary(r),
          _targetSummary(r),
          r.comment,
        ].join('\t'),
      )
      .join('\n');

  Widget _parseTab() {
    final parsed = _parsed;
    final rules = parsed?.rules ?? const <IpRule>[];
    final selected = rules.any((r) => r.index == _selectedRule)
        ? _selectedRule!
        : (rules.isEmpty ? null : rules.first.index);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolSection(
          title: _t('tabParse'),
          icon: Icons.playlist_add_check_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolTextArea(
                label: _t('tabParse'),
                controller: _parseText,
                hint: _t('parsePlaceholder'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: () {
                      if (_parseText.text.trim().isEmpty) return;
                      final result = parseIptables(_parseText.text);
                      setState(() {
                        _parsed = result;
                        _selectedRule = result.rules.isEmpty
                            ? null
                            : result.rules.first.index;
                      });
                    },
                    icon: const Icon(Icons.play_arrow_rounded, size: 17),
                    label: Text(_t('parse')),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      _parseText.text = kSampleIptables;
                      setState(() {});
                    },
                    icon: const Icon(Icons.description_outlined, size: 16),
                    label: Text(_t('sample')),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      _parseText.text = '';
                      setState(() {
                        _parsed = null;
                        _selectedRule = null;
                      });
                    },
                    icon: const Icon(Icons.clear_rounded, size: 16),
                    label: Text(_t('clear')),
                  ),
                  OutlinedButton.icon(
                    onPressed: rules.isEmpty
                        ? null
                        : () => copyToolText(
                            context,
                            _tableText(rules),
                            _t('copied'),
                          ),
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: Text(_t('copyTable')),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (parsed != null) ...[
          if (rules.isEmpty)
            ToolHint(_t('parsedEmpty'))
          else ...[
            ToolHint(
              toolStrF(kIptablesRulesStrings, 'parsedCount', [
                '${rules.length}',
              ]),
            ),
            const SizedBox(height: 8),
            ToolTable(
              title: _t('tabParse'),
              headers: [
                _t('colIndex'),
                _t('colOp'),
                _t('colTableChain'),
                _t('colMatch'),
                _t('colTarget'),
                _t('colRaw'),
              ],
              flex: const [2, 2, 4, 7, 5, 8],
              rows: [
                for (final r in rules)
                  [
                    ToolCell('${r.index}', mono: true),
                    ToolCell(r.op, mono: true),
                    ToolCell('${r.table} / ${r.chain.isEmpty ? '-' : r.chain}'),
                    ToolCell(_matchSummary(r), mono: true),
                    ToolCell(_targetSummary(r), mono: true),
                    ToolCell(r.raw, mono: true),
                  ],
              ],
            ),
            const SizedBox(height: 10),
            ToolSection(
              title: _t('selectRule'),
              icon: Icons.input_rounded,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 300,
                    child: ToolSelect<int>(
                      key: ValueKey('rule-$selected'),
                      value: selected!,
                      items: [for (final r in rules) r.index],
                      labelOf: (n) {
                        final r = rules.firstWhere((x) => x.index == n);
                        final raw = r.raw.length > 42
                            ? '${r.raw.substring(0, 42)}…'
                            : r.raw;
                        return '#$n  $raw';
                      },
                      onChanged: (v) => setState(() => _selectedRule = v),
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () =>
                        _loadRule(rules.firstWhere((x) => x.index == selected)),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                    label: Text(_t('loadToGenerate')),
                  ),
                ],
              ),
            ),
          ],
          if (parsed.errors.isNotEmpty) ...[
            const SizedBox(height: 10),
            ToolSection(
              title: toolStrF(kIptablesRulesStrings, 'parseErrorsTitle', [
                '${parsed.errors.length}',
              ]),
              icon: Icons.warning_amber_rounded,
              child: _messages(parsed.errors, 'raw', ToolHintTone.warning),
            ),
          ],
        ],
      ],
    );
  }

  Widget _generateTab() {
    final cfg = _ruleConfig();
    final plan = buildRulePlan(cfg);
    final showMatch = const ['A', 'I', 'D'].contains(cfg.op);
    final showTarget = const ['A', 'I', 'D', 'P'].contains(cfg.op);
    final argKeys = kTargetArgOrder[cfg.target.trim()] ?? const <String>[];
    final chains =
        kBuiltinChains[cfg.table.trim()] ?? kBuiltinChains['filter']!;
    final all = [
      plan.command,
      plan.restoreLine,
      ...plan.view,
      ...plan.remove,
      ...plan.persist,
    ].where((x) => x.isNotEmpty).join('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolSection(
          title: _t('tabGenerate'),
          icon: Icons.build_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.start,
                children: [
                  _select(
                    labelKey: 'table',
                    field: 'genTable',
                    fallback: 'filter',
                    values: kIptablesTables,
                  ),
                  _select(
                    labelKey: 'op',
                    field: 'genOp',
                    fallback: 'A',
                    values: [for (final o in kRuleOps) o.$1],
                    labelOf: (v) =>
                        _t(kRuleOps.firstWhere((o) => o.$1 == v).$2),
                  ),
                  _textField('chain', _genChain, hint: chains.join(' / ')),
                  if (cfg.op == 'I' || cfg.op == 'D')
                    _textField('position', _genPosition, hint: '1', width: 120),
                  if (showTarget)
                    _textField(
                      cfg.op == 'P' ? 'policy' : 'target',
                      _genTarget,
                      hint: cfg.op == 'P' ? 'ACCEPT / DROP' : 'ACCEPT',
                    ),
                  if (showTarget)
                    for (final key in argKeys)
                      _textField(
                        _argLabelKey(key),
                        _argC[key]!,
                        hint: _argHint(key),
                      ),
                  if (showMatch) ...[
                    _select(
                      labelKey: 'protocol',
                      field: 'genProtocol',
                      fallback: '',
                      values: ['', ...kProtocols.where((p) => p != 'all')],
                      labelOf: (v) => v.isEmpty ? _t('protoAll') : v,
                    ),
                    _textField('source', _genSource, hint: '192.168.1.0/24'),
                    _textField(
                      'destination',
                      _genDestination,
                      hint: '10.0.0.5',
                    ),
                    _textField('inIface', _genInIface, hint: 'eth0'),
                    _textField('outIface', _genOutIface, hint: 'eth0'),
                    _textField('sport', _genSport, hint: '1024:65535'),
                    _textField('dport', _genDport, hint: '80,443'),
                    _textField('states', _genStates, hint: _t('statesHint')),
                    _textField('icmpType', _genIcmpType, hint: 'echo-request'),
                    _textField('limit', _genLimit, hint: '10/min'),
                    _textField('limitBurst', _genLimitBurst, hint: '20'),
                  ],
                  _textField('comment', _genComment, hint: 'SSH'),
                  if (showMatch)
                    _textField(
                      'extra',
                      _genExtra,
                      hint: '--tcp-flags SYN,ACK SYN',
                      width: 300,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      _setGenField('genTable', 'nat');
                      _setGenField('genOp', 'A');
                      _genChain.text = 'PREROUTING';
                      _genPosition.text = '1';
                      _setGenField('genProtocol', 'tcp');
                      _genTarget.text = 'DNAT';
                      _resetOtherGenFields();
                      _genDport.text = '8080';
                      _argC['toDestination']!.text = '10.0.0.5:8080';
                      _genComment.text = '端口转发';
                      setState(() {});
                    },
                    icon: const Icon(Icons.description_outlined, size: 16),
                    label: Text(_t('sample')),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      _resetGenerate();
                      setState(() {});
                    },
                    icon: const Icon(Icons.restart_alt_rounded, size: 16),
                    label: Text(_t('reset')),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: plan.command.isEmpty
                        ? null
                        : () => copyToolText(context, all, _t('copied')),
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: Text(_t('copyAll')),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (plan.errors.isNotEmpty)
          ToolSection(
            title: _t('errorsTitle'),
            icon: Icons.error_outline_rounded,
            child: _messages(plan.errors, 'e', ToolHintTone.error),
          )
        else ...[
          if (plan.warnings.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ToolSection(
                title: _t('warningsTitle'),
                icon: Icons.warning_amber_rounded,
                child: _messages(plan.warnings, 'w', ToolHintTone.warning),
              ),
            ),
          _codeBlock(_t('commandsTitle'), [plan.command]),
          _codeBlock(_t('restoreTitle'), [plan.restoreLine]),
          _codeBlock(_t('viewTitle'), plan.view),
          _codeBlock(_t('removeTitle'), plan.remove),
          _codeBlock(_t('persistTitle'), plan.persist),
        ],
      ],
    );
  }

  void _resetOtherGenFields() {
    for (final c in [
      _genSource,
      _genDestination,
      _genInIface,
      _genOutIface,
      _genSport,
      _genDport,
      _genStates,
      _genIcmpType,
      _genLimit,
      _genLimitBurst,
      _genExtra,
      _genComment,
      ..._argC.values,
    ]) {
      c.text = '';
    }
  }

  String _argLabelKey(String key) => switch (key) {
    'toDestination' => 'argToDestination',
    'toSource' => 'argToSource',
    'toPorts' => 'argToPorts',
    'setMark' => 'argSetMark',
    'logPrefix' => 'argLogPrefix',
    'logLevel' => 'argLogLevel',
    'rejectWith' => 'argRejectWith',
    _ => key,
  };

  String? _argHint(String key) => switch (key) {
    'toDestination' => '10.0.0.5:8080',
    'toSource' => '203.0.113.10',
    'toPorts' => '8080',
    'setMark' => '0x1',
    'logPrefix' => 'IPT-DROP: ',
    'logLevel' => '4',
    'rejectWith' => 'icmp-port-unreachable',
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    return ToolTabbedPage(
      title: toolText(kIptablesRulesLang).name,
      icon: Icons.shield_outlined,
      controller: _tabs,
      maxWidth: 920,
      tabs: [_t('tabSimple'), _t('tabParse'), _t('tabGenerate')],
      children: [_simpleTab(), _parseTab(), _generateTab()],
    );
  }
}
