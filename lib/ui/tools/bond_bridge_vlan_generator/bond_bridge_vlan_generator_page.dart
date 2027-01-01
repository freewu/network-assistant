import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_select.dart';
import 'bond_bridge_vlan_generator.dart';
import 'bond_bridge_vlan_generator_lang.dart';
import 'bond_bridge_vlan_generator_strings.dart';

class _VlanEdit {
  _VlanEdit(this.id);
  final String id;
  final vlanId = TextEditingController();
  final parent = TextEditingController(text: 'eth0');
  NetIpMode ipMode = NetIpMode.static;
  final address = TextEditingController();
  final gateway = TextEditingController();
  final dns = TextEditingController();
  final note = TextEditingController();

  void dispose() {
    for (final c in [vlanId, parent, address, gateway, dns, note]) {
      c.dispose();
    }
  }

  NetVlanConfig toModel() => NetVlanConfig(
    id: vlanId.text,
    parent: parent.text,
    note: note.text,
    ipMode: ipMode,
    address: address.text,
    gateway: gateway.text,
    dns: dns.text,
  );

  void fill(NetVlanConfig v) {
    vlanId.text = v.id;
    parent.text = v.parent;
    ipMode = v.ipMode;
    address.text = v.address;
    gateway.text = v.gateway;
    dns.text = v.dns;
    note.text = v.note;
  }
}

class BondBridgeVlanGeneratorPage extends StatefulWidget {
  const BondBridgeVlanGeneratorPage({super.key});
  @override
  State<BondBridgeVlanGeneratorPage> createState() =>
      _BondBridgeVlanGeneratorPageState();
}

class _BondBridgeVlanGeneratorPageState
    extends State<BondBridgeVlanGeneratorPage>
    with AppAppearanceAware {
  final ToolDraft _draft = ToolDraft('bond_bridge_vlan_generator');
  late final TextEditingController _nics;
  late final TextEditingController _bondName;
  late final TextEditingController _miimon;
  late final TextEditingController _hashPolicy;
  late final TextEditingController _bondAddress;
  late final TextEditingController _bondGateway;
  late final TextEditingController _bondDns;
  late final TextEditingController _brName;
  late final TextEditingController _brPriority;
  late final TextEditingController _brForwardDelay;
  late final TextEditingController _brHelloTime;
  late final TextEditingController _brAddress;
  late final TextEditingController _brGateway;
  late final TextEditingController _brDns;
  late bool _bondEnabled;
  late NetBondMode _bondMode;
  late NetLacpRate _lacpRate;
  late NetIpMode _bondIpMode;
  late Set<String> _slaves;
  late bool _brEnabled;
  late Set<String> _members;
  late bool _stp;
  late NetIpMode _brIpMode;
  late List<_VlanEdit> _vlans;
  String _tab = 'nmcli';
  int _seq = 1;

  String _t(String key) => toolStr(kNetBondBridgeVlanGeneratorStrings, key);
  String _tf(String key, List<Object?> args) =>
      toolStrF(kNetBondBridgeVlanGeneratorStrings, key, args);

  @override
  void initState() {
    super.initState();
    const d = NetInput();
    _nics = _draft.controller('nics', d.nics);
    _bondName = _draft.controller('bondName', d.bond.name);
    _miimon = _draft.controller('miimon', d.bond.miimon);
    _hashPolicy = _draft.controller('hashPolicy', d.bond.hashPolicy);
    _bondAddress = _draft.controller('bondAddress', d.bond.address);
    _bondGateway = _draft.controller('bondGateway', d.bond.gateway);
    _bondDns = _draft.controller('bondDns', d.bond.dns);
    _brName = _draft.controller('brName', d.bridge.name);
    _brPriority = _draft.controller('brPriority', d.bridge.priority);
    _brForwardDelay = _draft.controller(
      'brForwardDelay',
      d.bridge.forwardDelay,
    );
    _brHelloTime = _draft.controller('brHelloTime', d.bridge.helloTime);
    _brAddress = _draft.controller('brAddress', d.bridge.address);
    _brGateway = _draft.controller('brGateway', d.bridge.gateway);
    _brDns = _draft.controller('brDns', d.bridge.dns);
    _bondEnabled = _draft.flag('bondEnabled', fallback: true);
    _bondMode = NetBondMode.values.firstWhere(
      (m) => m.name == _draft.text('bondMode'),
      orElse: () => d.bond.mode,
    );
    _lacpRate = NetLacpRate.values.firstWhere(
      (r) => r.name == _draft.text('lacpRate'),
      orElse: () => d.bond.lacpRate,
    );
    _bondIpMode = NetIpMode.values.firstWhere(
      (m) => m.name == _draft.text('bondIpMode'),
      orElse: () => d.bond.ipMode,
    );
    final savedSlaves = _draft.text('slaves');
    _slaves = savedSlaves == null
        ? d.bond.slaves.toSet()
        : savedSlaves.split(',').where((s) => s.isNotEmpty).toSet();
    _brEnabled = _draft.flag('brEnabled');
    final savedMembers = _draft.text('members');
    _members = savedMembers == null
        ? d.bridge.members.toSet()
        : savedMembers.split(',').where((s) => s.isNotEmpty).toSet();
    _stp = _draft.flag('stp', fallback: true);
    _brIpMode = NetIpMode.values.firstWhere(
      (m) => m.name == _draft.text('brIpMode'),
      orElse: () => d.bridge.ipMode,
    );
    _vlans = [];
    final rawV = _draft.text('vlans');
    if (rawV != null && rawV.isNotEmpty) {
      for (final part in rawV.split('\u0001')) {
        final cols = part.split('\u0002');
        if (cols.length < 9) continue;
        final v = _VlanEdit('vlan-${_seq++}')
          ..vlanId.text = cols[0]
          ..parent.text = cols[1]
          ..address.text = cols[2]
          ..gateway.text = cols[3]
          ..dns.text = cols[4]
          ..note.text = cols[5];
        v.ipMode = NetIpMode.values.firstWhere(
          (m) => m.name == cols[6],
          orElse: () => NetIpMode.static,
        );
        _vlans.add(v);
      }
    }
    _tab = _draft.text('tab') ?? 'nmcli';
    _watchAll();
  }

  void _watchAll() {
    void watch(TextEditingController c) => c.addListener(_persist);
    for (final c in [
      _nics,
      _bondName,
      _miimon,
      _hashPolicy,
      _bondAddress,
      _bondGateway,
      _bondDns,
      _brName,
      _brPriority,
      _brForwardDelay,
      _brHelloTime,
      _brAddress,
      _brGateway,
      _brDns,
    ]) {
      watch(c);
    }
    for (final v in _vlans) {
      for (final c in [
        v.vlanId,
        v.parent,
        v.address,
        v.gateway,
        v.dns,
        v.note,
      ]) {
        watch(c);
      }
    }
  }

  void _persist() {
    _draft.set('nics', _nics.text);
    _draft.set(
      'vlans',
      _vlans
          .map((v) {
            final m = v.toModel();
            return [
              m.id,
              m.parent,
              m.address,
              m.gateway,
              m.dns,
              m.note,
              m.ipMode.name,
              '',
              '',
            ].join('\u0002');
          })
          .join('\u0001'),
    );
  }

  @override
  void dispose() {
    for (final c in [
      _nics,
      _bondName,
      _miimon,
      _hashPolicy,
      _bondAddress,
      _bondGateway,
      _bondDns,
      _brName,
      _brPriority,
      _brForwardDelay,
      _brHelloTime,
      _brAddress,
      _brGateway,
      _brDns,
    ]) {
      c.dispose();
    }
    for (final v in _vlans) {
      v.dispose();
    }
    super.dispose();
  }

  NetInput _input() => NetInput(
    nics: _nics.text,
    bond: NetBondConfig(
      enabled: _bondEnabled,
      name: _bondName.text,
      mode: _bondMode,
      miimon: _miimon.text,
      lacpRate: _lacpRate,
      hashPolicy: _hashPolicy.text,
      slaves: _slaves.toList(),
      ipMode: _bondIpMode,
      address: _bondAddress.text,
      gateway: _bondGateway.text,
      dns: _bondDns.text,
    ),
    bridge: NetBridgeConfig(
      enabled: _brEnabled,
      name: _brName.text,
      members: _members.toList(),
      stp: _stp,
      priority: _brPriority.text,
      forwardDelay: _brForwardDelay.text,
      helloTime: _brHelloTime.text,
      ipMode: _brIpMode,
      address: _brAddress.text,
      gateway: _brGateway.text,
      dns: _brDns.text,
    ),
    vlans: _vlans.map((v) => v.toModel()).toList(),
  );

  void _applyPreset(NetPreset p) {
    final i = p.input;
    for (final v in _vlans) {
      v.dispose();
    }
    setState(() {
      _nics.text = i.nics;
      _bondEnabled = i.bond.enabled;
      _bondName.text = i.bond.name;
      _bondMode = i.bond.mode;
      _miimon.text = i.bond.miimon;
      _lacpRate = i.bond.lacpRate;
      _hashPolicy.text = i.bond.hashPolicy;
      _slaves = i.bond.slaves.toSet();
      _bondIpMode = i.bond.ipMode;
      _bondAddress.text = i.bond.address;
      _bondGateway.text = i.bond.gateway;
      _bondDns.text = i.bond.dns;
      _brEnabled = i.bridge.enabled;
      _brName.text = i.bridge.name;
      _members = i.bridge.members.toSet();
      _stp = i.bridge.stp;
      _brPriority.text = i.bridge.priority;
      _brForwardDelay.text = i.bridge.forwardDelay;
      _brHelloTime.text = i.bridge.helloTime;
      _brIpMode = i.bridge.ipMode;
      _brAddress.text = i.bridge.address;
      _brGateway.text = i.bridge.gateway;
      _brDns.text = i.bridge.dns;
      _vlans = [for (final v in i.vlans) _VlanEdit('vlan-${_seq++}')..fill(v)];
    });
    _watchAll();
    _persist();
    _draft.set('bondEnabled', _bondEnabled);
    _draft.set('bondMode', _bondMode.name);
    _draft.set('lacpRate', _lacpRate.name);
    _draft.set('bondIpMode', _bondIpMode.name);
    _draft.set('slaves', _slaves.join(','));
    _draft.set('brEnabled', _brEnabled);
    _draft.set('members', _members.join(','));
    _draft.set('stp', _stp);
    _draft.set('brIpMode', _brIpMode.name);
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

  Widget _switch(String label, bool value, ValueChanged<bool> onChanged) =>
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        title: Text(label, style: const TextStyle(fontSize: 13)),
        value: value,
        onChanged: (v) => setState(() => onChanged(v)),
      );

  Widget _ipFields(
    NetIpMode mode,
    ValueChanged<NetIpMode> onMode,
    TextEditingController address,
    TextEditingController gateway,
    TextEditingController dns,
  ) => Column(
    children: [
      ToolSelect<NetIpMode>(
        label: _t('ipTitle'),
        value: mode,
        items: NetIpMode.values,
        labelOf: (m) => _t(netIpModeLabelKey(m)),
        onChanged: onMode,
      ),
      if (mode == NetIpMode.static) ...[
        const SizedBox(height: 8),
        ToolTextField(label: _t('address'), controller: address),
        const SizedBox(height: 8),
        ToolTextField(label: _t('gateway'), controller: gateway),
        const SizedBox(height: 8),
        ToolTextField(label: _t('dns'), controller: dns),
      ],
    ],
  );

  Color _riskColor(NetRiskLevel l) => switch (l) {
    NetRiskLevel.high => AppColors.error,
    NetRiskLevel.medium => AppColors.warning,
    _ => AppColors.primary,
  };

  String _riskLabel(NetRiskLevel l) => switch (l) {
    NetRiskLevel.high => _t('riskHigh'),
    NetRiskLevel.medium => _t('riskMedium'),
    _ => _t('riskLow'),
  };

  @override
  Widget build(BuildContext context) {
    final inp = _input();
    final errors = validateNetInput(inp);
    final risks = checkNetRisks(inp);
    final level = overallNetRisk(risks);
    final outputs = {
      'nmcli': buildNetNmcli(inp),
      'netplan': buildNetNetplan(inp),
      'ifcfg': buildNetIfcfg(inp),
      'networkd': buildNetNetworkd(inp),
      'deploy': buildNetDeploySteps(inp),
    };
    final content = outputs[_tab] ?? outputs['nmcli']!;
    final nics = parseNetNics(_nics.text);
    final bondName = _bondName.text.trim().isEmpty
        ? 'bond0'
        : _bondName.text.trim();
    final memberChoices = <String>[
      ...nics,
      if (_bondEnabled && !nics.contains(bondName)) bondName,
    ];

    return ToolPage(
      title: toolText(kNetBondBridgeVlanGeneratorLang).name,
      icon: Icons.hub_rounded,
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
              for (final p in kNetPresets)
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
          title: _t('nicsTitle'),
          icon: Icons.settings_ethernet_rounded,
          child: ToolTextField(label: _t('nics'), controller: _nics),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('bondTitle'),
          icon: Icons.link_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _switch(_t('bondEnabled'), _bondEnabled, (v) {
                _bondEnabled = v;
                _draft.set('bondEnabled', v);
              }),
              if (_bondEnabled) ...[
                ToolTextField(label: _t('bondName'), controller: _bondName),
                const SizedBox(height: 10),
                ToolSelect<NetBondMode>(
                  label: _t('bondMode'),
                  value: _bondMode,
                  items: NetBondMode.values,
                  labelOf: (m) => netBondModeValue(m),
                  onChanged: (v) {
                    _draft.set('bondMode', v.name);
                    setState(() => _bondMode = v);
                  },
                ),
                const SizedBox(height: 10),
                ToolTextField(label: _t('miimon'), controller: _miimon),
                const SizedBox(height: 10),
                if (_bondMode == NetBondMode.lacp8023ad) ...[
                  ToolSelect<NetLacpRate>(
                    label: _t('lacpRate'),
                    value: _lacpRate,
                    items: NetLacpRate.values,
                    labelOf: (r) =>
                        _t(r.name == 'fast' ? 'lacpFast' : 'lacpSlow'),
                    onChanged: (v) {
                      _draft.set('lacpRate', v.name);
                      setState(() => _lacpRate = v);
                    },
                  ),
                  const SizedBox(height: 10),
                ],
                if ([
                  NetBondMode.lacp8023ad,
                  NetBondMode.balanceXor,
                  NetBondMode.balanceTlb,
                  NetBondMode.balanceAlb,
                ].contains(_bondMode)) ...[
                  ToolTextField(
                    label: _t('hashPolicy'),
                    controller: _hashPolicy,
                  ),
                  const SizedBox(height: 10),
                ],
                Text(
                  _t('slaves'),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final n in nics)
                      FilterChip(
                        label: Text(n),
                        selected: _slaves.contains(n),
                        onSelected: (v) {
                          setState(() {
                            if (v) {
                              _slaves.add(n);
                            } else {
                              _slaves.remove(n);
                            }
                          });
                          _draft.set('slaves', _slaves.join(','));
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                _ipFields(
                  _bondIpMode,
                  (v) {
                    _draft.set('bondIpMode', v.name);
                    setState(() => _bondIpMode = v);
                  },
                  _bondAddress,
                  _bondGateway,
                  _bondDns,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('bridgeTitle'),
          icon: Icons.device_hub_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _switch(_t('bridgeEnabled'), _brEnabled, (v) {
                _brEnabled = v;
                _draft.set('brEnabled', v);
              }),
              if (_brEnabled) ...[
                ToolTextField(label: _t('bridgeName'), controller: _brName),
                const SizedBox(height: 10),
                Text(
                  _t('members'),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final m in memberChoices)
                      FilterChip(
                        label: Text(m),
                        selected: _members.contains(m),
                        onSelected: (v) {
                          setState(() {
                            if (v) {
                              _members.add(m);
                            } else {
                              _members.remove(m);
                            }
                          });
                          _draft.set('members', _members.join(','));
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                _switch(_t('stp'), _stp, (v) {
                  _stp = v;
                  _draft.set('stp', v);
                }),
                ToolTextField(label: _t('priority'), controller: _brPriority),
                const SizedBox(height: 8),
                ToolTextField(
                  label: _t('forwardDelay'),
                  controller: _brForwardDelay,
                ),
                const SizedBox(height: 8),
                ToolTextField(label: _t('helloTime'), controller: _brHelloTime),
                const SizedBox(height: 10),
                _ipFields(
                  _brIpMode,
                  (v) {
                    _draft.set('brIpMode', v.name);
                    setState(() => _brIpMode = v);
                  },
                  _brAddress,
                  _brGateway,
                  _brDns,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('vlansTitle'),
          icon: Icons.lan_outlined,
          trailing: TextButton.icon(
            onPressed: () {
              setState(() {
                final v = _VlanEdit('vlan-${_seq++}')
                  ..vlanId.text = ''
                  ..parent.text = nics.isEmpty ? 'eth0' : nics.first;
                _vlans.add(v);
                for (final c in [
                  v.vlanId,
                  v.parent,
                  v.address,
                  v.gateway,
                  v.dns,
                  v.note,
                ]) {
                  c.addListener(_persist);
                }
              });
              _persist();
            },
            icon: const Icon(Icons.add_rounded, size: 16),
            label: Text(_t('addVlan')),
          ),
          child: Column(
            children: [
              for (final (idx, v) in _vlans.indexed)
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
                                v.note.text.isEmpty
                                    ? 'VLAN ${v.vlanId.text}'
                                    : v.note.text,
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: _t('remove'),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                              ),
                              onPressed: () {
                                final removed = _vlans.removeAt(idx);
                                setState(() {});
                                removed.dispose();
                                _persist();
                              },
                            ),
                          ],
                        ),
                        ToolTextField(
                          label: _t('vlanId'),
                          controller: v.vlanId,
                        ),
                        const SizedBox(height: 8),
                        ToolSelect<String>(
                          label: _t('vlanParent'),
                          value:
                              memberChoices.contains(v.parent.text) ||
                                  (nics.isNotEmpty &&
                                      v.parent.text == nics.first) ||
                                  v.parent.text == bondName
                              ? v.parent.text
                              : (memberChoices.isEmpty
                                    ? ''
                                    : memberChoices.first),
                          items: memberChoices.isEmpty ? [''] : memberChoices,
                          labelOf: (s) => s.isEmpty ? '-' : s,
                          onChanged: (s) {
                            setState(() => v.parent.text = s);
                            _persist();
                          },
                        ),
                        const SizedBox(height: 8),
                        ToolTextField(
                          label: _t('vlanNote'),
                          controller: v.note,
                        ),
                        const SizedBox(height: 10),
                        _ipFields(
                          v.ipMode,
                          (m) {
                            setState(() => v.ipMode = m);
                            _persist();
                          },
                          v.address,
                          v.gateway,
                          v.dns,
                        ),
                      ],
                    ),
                  ),
                ),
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
                for (final e in errors.toSet())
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
                      for (final e in <(String, String)>[
                        ('nmcli', 'tabNmcli'),
                        ('netplan', 'tabNetplan'),
                        ('ifcfg', 'tabIfcfg'),
                        ('networkd', 'tabNetworkd'),
                        ('deploy', 'tabDeploy'),
                      ])
                        ButtonSegment(value: e.$1, label: Text(_t(e.$2))),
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
            title: _t('riskTitle'),
            icon: Icons.shield_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(_t('riskLevel')),
                    const SizedBox(width: 8),
                    Chip(
                      label: Text(_riskLabel(level)),
                      backgroundColor: _riskColor(
                        level,
                      ).withValues(alpha: 0.15),
                      labelStyle: TextStyle(color: _riskColor(level)),
                    ),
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
                          Chip(
                            label: Text(_riskLabel(r.level)),
                            backgroundColor: _riskColor(
                              r.level,
                            ).withValues(alpha: 0.15),
                            labelStyle: TextStyle(color: _riskColor(r.level)),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              r.args.isEmpty ? _t(r.key) : _tf(r.key, r.args),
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
