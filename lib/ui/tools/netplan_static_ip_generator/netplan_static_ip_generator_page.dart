import 'dart:convert';
import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_select.dart';
import 'netplan_static_ip_generator.dart';
import 'netplan_static_ip_generator_lang.dart';
import 'netplan_static_ip_generator_strings.dart';

class _IfaceEdit {
  _IfaceEdit(this.id);
  final String id;
  final name = TextEditingController();
  final mac = TextEditingController();
  final mtu = TextEditingController();
  bool optional = false;
  final addresses = TextEditingController();
  final gateway = TextEditingController();
  final gatewayMetric = TextEditingController();
  final dns = TextEditingController();
  final search = TextEditingController();

  void dispose() {
    for (final c in [
      name,
      mac,
      mtu,
      addresses,
      gateway,
      gatewayMetric,
      dns,
      search,
    ]) {
      c.dispose();
    }
  }

  NetplanIfaceInput toModel() => NetplanIfaceInput(
    id: id,
    name: name.text,
    mac: mac.text,
    mtu: mtu.text,
    optional: optional,
    addresses: addresses.text,
    gateway: gateway.text,
    gatewayMetric: gatewayMetric.text,
    dns: dns.text,
    dnsSearch: search.text,
  );

  void fill(NetplanIfaceInput i) {
    name.text = i.name;
    mac.text = i.mac;
    mtu.text = i.mtu;
    optional = i.optional;
    addresses.text = i.addresses;
    gateway.text = i.gateway;
    gatewayMetric.text = i.gatewayMetric;
    dns.text = i.dns;
    search.text = i.dnsSearch;
  }
}

class _RouteEdit {
  _RouteEdit(this.id, this.ifaceId);
  final String id;
  String ifaceId;
  final to = TextEditingController();
  final via = TextEditingController();
  final metric = TextEditingController();

  void dispose() {
    to.dispose();
    via.dispose();
    metric.dispose();
  }

  NetplanRouteInput toModel() => NetplanRouteInput(
    id: id,
    ifaceId: ifaceId,
    to: to.text,
    via: via.text,
    metric: metric.text,
  );

  void fill(NetplanRouteInput r) {
    ifaceId = r.ifaceId;
    to.text = r.to;
    via.text = r.via;
    metric.text = r.metric;
  }
}

class NetplanStaticIpGeneratorPage extends StatefulWidget {
  const NetplanStaticIpGeneratorPage({super.key});
  @override
  State<NetplanStaticIpGeneratorPage> createState() =>
      _NetplanStaticIpGeneratorPageState();
}

class _NetplanStaticIpGeneratorPageState
    extends State<NetplanStaticIpGeneratorPage>
    with AppAppearanceAware {
  final ToolDraft _draft = ToolDraft('netplan_static_ip_generator');
  late final TextEditingController _filename;
  late NetplanRenderer _renderer;
  late List<_IfaceEdit> _ifaces;
  late List<_RouteEdit> _routes;
  String _tab = 'yaml';
  int _seq = 1;

  String _t(String key) => toolStr(kNetplanStaticIpGeneratorStrings, key);

  @override
  void initState() {
    super.initState();
    _filename = _draft.controller('filename', '01-netcfg.yaml');
    _renderer = NetplanRenderer.values.firstWhere(
      (r) => r.name == _draft.text('renderer'),
      orElse: () => NetplanRenderer.auto,
    );
    var loaded = false;
    final rawI = _draft.text('ifaces');
    final rawR = _draft.text('routes');
    _ifaces = [];
    _routes = [];
    if (rawI != null && rawI.isNotEmpty) {
      try {
        final list = (jsonDecode(rawI) as List)
            .map(
              (e) => NetplanIfaceInput.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList();
        for (final i in list) {
          _ifaces.add(_IfaceEdit(i.id)..fill(i));
        }
        loaded = true;
      } catch (_) {
        _ifaces = [];
      }
    }
    if (!loaded) {
      for (final i in kNetplanPresets.first.input.interfaces) {
        _ifaces.add(_IfaceEdit(i.id)..fill(i));
      }
    }
    if (rawR != null && rawR.isNotEmpty) {
      try {
        for (final r in (jsonDecode(rawR) as List)) {
          final m = NetplanRouteInput.fromJson(
            Map<String, dynamic>.from(r as Map),
          );
          _routes.add(_RouteEdit(m.id, m.ifaceId)..fill(m));
        }
      } catch (_) {
        _routes = [];
      }
    }
    _tab = _draft.text('tab') ?? 'yaml';
    _listenAll();
  }

  void _listenAll() {
    void watch(TextEditingController c) => c.addListener(_persist);
    watch(_filename);
    for (final i in _ifaces) {
      for (final c in [
        i.name,
        i.mac,
        i.mtu,
        i.addresses,
        i.gateway,
        i.gatewayMetric,
        i.dns,
        i.search,
      ]) {
        watch(c);
      }
    }
    for (final r in _routes) {
      for (final c in [r.to, r.via, r.metric]) {
        watch(c);
      }
    }
  }

  void _persist() {
    _draft.set('filename', _filename.text);
    _draft.set(
      'ifaces',
      jsonEncode(_ifaces.map((e) => e.toModel().toJson()).toList()),
    );
    _draft.set(
      'routes',
      jsonEncode(_routes.map((e) => e.toModel().toJson()).toList()),
    );
  }

  @override
  void dispose() {
    _filename.dispose();
    for (final i in _ifaces) {
      i.dispose();
    }
    for (final r in _routes) {
      r.dispose();
    }
    super.dispose();
  }

  NetplanInput _input() => NetplanInput(
    filename: _filename.text,
    renderer: _renderer,
    interfaces: _ifaces.map((e) => e.toModel()).toList(),
    routes: _routes.map((e) => e.toModel()).toList(),
  );

  void _applyPreset(NetplanPreset p) {
    final i = p.input;
    for (final old in _ifaces) {
      old.dispose();
    }
    for (final old in _routes) {
      old.dispose();
    }
    setState(() {
      _filename.text = i.filename;
      _renderer = i.renderer;
      _ifaces = [for (final x in i.interfaces) _IfaceEdit(x.id)..fill(x)];
      _routes = [
        for (final r in i.routes) _RouteEdit(r.id, r.ifaceId)..fill(r),
      ];
    });
    _listenAll();
    _persist();
  }

  void _addIface() {
    final id = 'nic-${_seq++}';
    setState(() {
      _ifaces.add(
        _IfaceEdit(id)
          ..name.text = 'eth${_ifaces.length}'
          ..addresses.text = ''
          ..dns.text = '',
      );
    });
    _listenAll();
    _persist();
  }

  void _removeIface(int idx) {
    final removed = _ifaces[idx];
    setState(() => _ifaces.removeAt(idx));
    removed.dispose();
    _routes.removeWhere((r) => r.ifaceId == removed.id);
    _persist();
  }

  void _addRoute() {
    final ifaceId = _ifaces.isEmpty ? '' : _ifaces.first.id;
    setState(() => _routes.add(_RouteEdit('route-${_seq++}', ifaceId)));
    _listenAll();
    _persist();
  }

  void _removeRoute(int idx) {
    final removed = _routes.removeAt(idx);
    setState(() {});
    removed.dispose();
    _persist();
  }

  Widget _codeBlock(String text) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.surfaceHigher,
      borderRadius: BorderRadius.circular(10),
    ),
    child: SelectableText(
      text,
      style: const TextStyle(
        fontSize: 11.5,
        height: 1.55,
        fontFamily: 'monospace',
      ),
    ),
  );

  Widget _riskChip(NetplanRiskLevel l) {
    final color = l == NetplanRiskLevel.high
        ? AppColors.error
        : (l == NetplanRiskLevel.medium
              ? AppColors.warning
              : AppColors.primary);
    final label = l == NetplanRiskLevel.high
        ? _t('riskHigh')
        : (l == NetplanRiskLevel.medium ? _t('riskMedium') : _t('riskLow'));
    return Chip(
      label: Text(label),
      backgroundColor: color.withValues(alpha: 0.15),
      labelStyle: TextStyle(color: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inp = _input();
    final errors = validateNetplanInput(inp);
    final risks = checkNetplanRisks(inp);
    final level = overallNetplanRisk(risks);
    final summary = summarizeNetplan(inp);
    final yaml = buildNetplanYaml(inp);
    final cmds = buildNetplanCommands(inp);
    final content = _tab == 'yaml' ? yaml : cmds;

    return ToolPage(
      title: toolText(kNetplanStaticIpGeneratorLang).name,
      icon: Icons.settings_ethernet_rounded,
      children: [
        ToolHint(_t('desc')),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('presetTitle'),
          icon: Icons.auto_awesome_outlined,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in kNetplanPresets)
                Tooltip(
                  message: _t(p.descKey),
                  child: OutlinedButton(
                    onPressed: () => _applyPreset(p),
                    child: Text(_t(p.labelKey)),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('globalTitle'),
          icon: Icons.tune_rounded,
          child: Column(
            children: [
              ToolTextField(label: _t('filename'), controller: _filename),
              const SizedBox(height: 10),
              ToolSelect<NetplanRenderer>(
                label: _t('renderer'),
                value: _renderer,
                items: NetplanRenderer.values,
                labelOf: (r) => _t(netplanRendererLabelKey(r)),
                onChanged: (v) {
                  _draft.set('renderer', v.name);
                  setState(() => _renderer = v);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('ifaceTitle'),
          icon: Icons.lan_outlined,
          trailing: TextButton.icon(
            onPressed: _addIface,
            icon: const Icon(Icons.add_rounded, size: 16),
            label: Text(_t('addIface')),
          ),
          child: Column(
            children: [
              for (final (idx, i) in _ifaces.indexed) ...[
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${i.name.text.isEmpty ? 'eth?' : i.name.text}  (${i.id})',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: _t('remove'),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                              ),
                              onPressed: _ifaces.length <= 1
                                  ? null
                                  : () => _removeIface(idx),
                            ),
                          ],
                        ),
                        ToolTextField(
                          label: _t('ifaceName'),
                          controller: i.name,
                        ),
                        const SizedBox(height: 8),
                        ToolTextField(label: _t('ifaceMac'), controller: i.mac),
                        const SizedBox(height: 8),
                        ToolTextField(label: _t('ifaceMtu'), controller: i.mtu),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(
                            _t('ifaceOptional'),
                            style: const TextStyle(fontSize: 12.5),
                          ),
                          value: i.optional,
                          onChanged: (v) {
                            setState(() => i.optional = v);
                            _persist();
                          },
                        ),
                        const SizedBox(height: 8),
                        ToolTextArea(
                          label: _t('ifaceAddresses'),
                          controller: i.addresses,
                          minLines: 2,
                          maxLines: 6,
                        ),
                        const SizedBox(height: 8),
                        ToolTextArea(
                          label: _t('ifaceGateway'),
                          controller: i.gateway,
                          minLines: 1,
                          maxLines: 4,
                        ),
                        const SizedBox(height: 8),
                        ToolTextField(
                          label: _t('ifaceGatewayMetric'),
                          controller: i.gatewayMetric,
                        ),
                        const SizedBox(height: 8),
                        ToolTextField(label: _t('ifaceDns'), controller: i.dns),
                        const SizedBox(height: 8),
                        ToolTextField(
                          label: _t('ifaceSearch'),
                          controller: i.search,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('routesTitle'),
          icon: Icons.alt_route_rounded,
          trailing: TextButton.icon(
            onPressed: _ifaces.isEmpty ? null : _addRoute,
            icon: const Icon(Icons.add_rounded, size: 16),
            label: Text(_t('addRoute')),
          ),
          child: Column(
            children: [
              for (final (idx, r) in _routes.indexed) ...[
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: ToolSelect<String>(
                                label: _t('routeIface'),
                                value: _ifaces.any((i) => i.id == r.ifaceId)
                                    ? r.ifaceId
                                    : _ifaces.first.id,
                                items: [for (final i in _ifaces) i.id],
                                labelOf: (id) {
                                  final m = _ifaces.where((i) => i.id == id);
                                  return m.isEmpty
                                      ? id
                                      : '${m.first.name.text} ($id)';
                                },
                                onChanged: (v) {
                                  setState(() => r.ifaceId = v);
                                  _persist();
                                },
                              ),
                            ),
                            IconButton(
                              tooltip: _t('remove'),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                              ),
                              onPressed: () => _removeRoute(idx),
                            ),
                          ],
                        ),
                        ToolTextField(label: _t('routeTo'), controller: r.to),
                        const SizedBox(height: 8),
                        ToolTextField(label: _t('routeVia'), controller: r.via),
                        const SizedBox(height: 8),
                        ToolTextField(
                          label: _t('routeMetric'),
                          controller: r.metric,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (errors.isNotEmpty)
          ToolSection(
            title: _t('errorsTitle'),
            icon: Icons.error_outline_rounded,
            child: Column(
              children: [
                for (final e in errors)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: ToolHint(_t(e), tone: ToolHintTone.error),
                  ),
              ],
            ),
          )
        else ...[
          ToolHint(_t('okText'), tone: ToolHintTone.warning),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('resultTitle'),
            icon: Icons.code_rounded,
            trailing: TextButton.icon(
              onPressed: () => copyToolText(context, content, _t('copied')),
              icon: const Icon(Icons.copy_rounded, size: 15),
              label: Text(_t('copy')),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<String>(
                    segments: [
                      ButtonSegment(value: 'yaml', label: Text(_t('tabYaml'))),
                      ButtonSegment(
                        value: 'deploy',
                        label: Text(_t('tabDeploy')),
                      ),
                    ],
                    selected: {_tab},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) {
                      _draft.set('tab', s.first);
                      setState(() => _tab = s.first);
                    },
                  ),
                ),
                const SizedBox(height: 10),
                _codeBlock(content),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('summaryTitle'),
            icon: Icons.bar_chart_rounded,
            child: Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                Text('${_t('sumIface')}: ${summary.interfaces}'),
                Text('${_t('sumAddr')}: ${summary.addresses}'),
                Text(
                  '${_t('sumAdditionalRoutes')}: ${summary.additionalRoutes}',
                ),
                Text('${_t('sumDefaultRoutes')}: ${summary.defaultRoutes}'),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('riskTitle'),
            icon: Icons.shield_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(_t('riskLevel')),
                    const SizedBox(width: 8),
                    _riskChip(level),
                  ],
                ),
                const SizedBox(height: 8),
                if (risks.isEmpty)
                  ToolHint(_t('noRisk'))
                else
                  for (final r in risks)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _riskChip(r.level),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _t(r.key),
                              style: const TextStyle(
                                fontSize: 11.5,
                                height: 1.55,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        ToolSection(
          title: _t('notesTitle'),
          icon: Icons.notes_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 1; i <= 7; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: ToolHint('$i. ${_t('note$i')}'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
