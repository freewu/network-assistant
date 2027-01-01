/// 网卡 Bond / Bridge / VLAN 配置生成：纯逻辑层（预设、校验、配置生成与风险提示）。
library;

enum NetIpMode { none, static, dhcp }

enum NetBondMode {
  lacp8023ad,
  activeBackup,
  balanceRr,
  balanceXor,
  broadcast,
  balanceTlb,
  balanceAlb,
}

enum NetLacpRate { fast, slow }

enum NetRiskLevel { high, medium, low }

class NetIpConfig {
  const NetIpConfig({
    this.ipMode = NetIpMode.none,
    this.address = '',
    this.gateway = '',
    this.dns = '',
  });
  final NetIpMode ipMode;
  final String address;
  final String gateway;
  final String dns;

  NetIpConfig copyWith({
    NetIpMode? ipMode,
    String? address,
    String? gateway,
    String? dns,
  }) => NetIpConfig(
    ipMode: ipMode ?? this.ipMode,
    address: address ?? this.address,
    gateway: gateway ?? this.gateway,
    dns: dns ?? this.dns,
  );
}

class NetBondConfig extends NetIpConfig {
  const NetBondConfig({
    super.ipMode = NetIpMode.static,
    super.address = '192.168.10.10/24',
    super.gateway = '192.168.10.1',
    super.dns = '223.5.5.5, 119.29.29.29',
    this.enabled = true,
    this.name = 'bond0',
    this.mode = NetBondMode.lacp8023ad,
    this.miimon = '100',
    this.lacpRate = NetLacpRate.fast,
    this.hashPolicy = 'layer3+4',
    this.slaves = const ['eth0', 'eth1'],
  });
  final bool enabled;
  final String name;
  final NetBondMode mode;
  final String miimon;
  final NetLacpRate lacpRate;
  final String hashPolicy;
  final List<String> slaves;
}

class NetBridgeConfig extends NetIpConfig {
  const NetBridgeConfig({
    super.ipMode = NetIpMode.dhcp,
    super.address = '',
    super.gateway = '',
    super.dns = '',
    this.enabled = false,
    this.name = 'br0',
    this.members = const [],
    this.stp = true,
    this.priority = '32768',
    this.forwardDelay = '15',
    this.helloTime = '2',
  });
  final bool enabled;
  final String name;
  final List<String> members;
  final bool stp;
  final String priority;
  final String forwardDelay;
  final String helloTime;
}

class NetVlanConfig extends NetIpConfig {
  const NetVlanConfig({
    super.ipMode = NetIpMode.static,
    this.id = '',
    this.parent = 'eth0',
    this.note = '',
    super.address = '',
    super.gateway = '',
    super.dns = '',
  });
  final String id;
  final String parent;
  final String note;
}

class NetInput {
  const NetInput({
    this.nics = 'eth0, eth1',
    this.bond = const NetBondConfig(),
    this.bridge = const NetBridgeConfig(),
    this.vlans = const [],
  });
  final String nics;
  final NetBondConfig bond;
  final NetBridgeConfig bridge;
  final List<NetVlanConfig> vlans;
}

const NetIpConfig kNoIp = NetIpConfig();

class NetPreset {
  const NetPreset(this.key, this.labelKey, this.descKey, this.input);
  final String key;
  final String labelKey;
  final String descKey;
  final NetInput input;
}

const List<NetPreset> kNetPresets = [
  NetPreset('lacp', 'presetLacp', 'presetLacpDesc', NetInput()),
  NetPreset(
    'active-backup',
    'presetActiveBackup',
    'presetActiveBackupDesc',
    NetInput(
      bond: NetBondConfig(
        mode: NetBondMode.activeBackup,
        ipMode: NetIpMode.dhcp,
        address: '',
        gateway: '',
        dns: '',
      ),
    ),
  ),
  NetPreset(
    'bond-vlan',
    'presetBondVlan',
    'presetBondVlanDesc',
    NetInput(
      bond: NetBondConfig(
        ipMode: NetIpMode.none,
        address: '',
        gateway: '',
        dns: '',
      ),
      vlans: [
        NetVlanConfig(
          id: '100',
          parent: 'bond0',
          ipMode: NetIpMode.static,
          address: '192.168.100.10/24',
          gateway: '192.168.100.1',
          dns: '223.5.5.5, 119.29.29.29',
          note: '业务 VLAN 100',
        ),
        NetVlanConfig(
          id: '200',
          parent: 'bond0',
          ipMode: NetIpMode.static,
          address: '192.168.200.10/24',
          note: '业务 VLAN 200',
        ),
      ],
    ),
  ),
  NetPreset(
    'bond-bridge',
    'presetBondBridge',
    'presetBondBridgeDesc',
    NetInput(
      bond: NetBondConfig(
        ipMode: NetIpMode.none,
        address: '',
        gateway: '',
        dns: '',
      ),
      bridge: NetBridgeConfig(
        enabled: true,
        members: ['bond0'],
        ipMode: NetIpMode.static,
        address: '192.168.10.20/24',
        gateway: '192.168.10.1',
        dns: '223.5.5.5, 119.29.29.29',
      ),
    ),
  ),
  NetPreset(
    'single-vlan',
    'presetSingleVlan',
    'presetSingleVlanDesc',
    NetInput(
      nics: 'eth0',
      bond: NetBondConfig(enabled: false, slaves: []),
      vlans: [
        NetVlanConfig(
          id: '10',
          parent: 'eth0',
          ipMode: NetIpMode.static,
          address: '192.168.10.10/24',
          gateway: '192.168.10.1',
          dns: '223.5.5.5',
          note: 'VLAN 10',
        ),
        NetVlanConfig(
          id: '20',
          parent: 'eth0',
          ipMode: NetIpMode.static,
          address: '192.168.20.10/24',
          note: 'VLAN 20',
        ),
      ],
    ),
  ),
  NetPreset(
    'bridge-two',
    'presetBridgeTwo',
    'presetBridgeTwoDesc',
    NetInput(
      bond: NetBondConfig(enabled: false, slaves: []),
      bridge: NetBridgeConfig(enabled: true, members: ['eth0', 'eth1']),
    ),
  ),
];

String netIpModeLabelKey(NetIpMode m) => switch (m) {
  NetIpMode.none => 'ipNone',
  NetIpMode.static => 'ipStatic',
  NetIpMode.dhcp => 'ipDhcp',
};

String netBondModeValue(NetBondMode m) => switch (m) {
  NetBondMode.lacp8023ad => '802.3ad',
  NetBondMode.activeBackup => 'active-backup',
  NetBondMode.balanceRr => 'balance-rr',
  NetBondMode.balanceXor => 'balance-xor',
  NetBondMode.broadcast => 'broadcast',
  NetBondMode.balanceTlb => 'balance-tlb',
  NetBondMode.balanceAlb => 'balance-alb',
};

List<String> parseNetNics(String raw) {
  final out = <String>[];
  for (final s in raw.split(RegExp(r'[\s,]+')).map((x) => x.trim())) {
    if (s.isNotEmpty && !out.contains(s)) out.add(s);
  }
  return out;
}

final RegExp _ifaceRe = RegExp(r'^[A-Za-z_][A-Za-z0-9_.-]*$');
final RegExp _ipv4Re = RegExp(r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$');

bool isValidNetIpv4(String s) {
  final m = _ipv4Re.firstMatch(s);
  if (m == null) return false;
  for (var i = 1; i <= 4; i++) {
    final n = int.parse(m.group(i)!);
    if (n < 0 || n > 255) return false;
  }
  return true;
}

class ParsedNetCidr {
  const ParsedNetCidr(this.ip, this.prefix, this.value);
  final String ip;
  final int prefix;
  final int value;
}

ParsedNetCidr? parseNetCidr(String raw) {
  final parts = raw.trim().split('/');
  if (parts.length != 2) return null;
  final ip = parts[0];
  final p = parts[1];
  if (!isValidNetIpv4(ip)) return null;
  if (!RegExp(r'^\d{1,2}$').hasMatch(p)) return null;
  final prefix = int.parse(p);
  if (prefix < 0 || prefix > 32) return null;
  final o = ip.split('.').map(int.parse).toList();
  final value = ((o[0] << 24) | (o[1] << 16) | (o[2] << 8) | o[3]) >>> 0;
  return ParsedNetCidr(ip, prefix, value);
}

int? netIpv4ToInt(String ip) {
  if (!isValidNetIpv4(ip)) return null;
  final o = ip.split('.').map(int.parse).toList();
  return ((o[0] << 24) | (o[1] << 16) | (o[2] << 8) | o[3]) >>> 0;
}

bool netSameSubnet(String a, String b) {
  final x = parseNetCidr(a);
  final y = parseNetCidr(b);
  if (x == null || y == null) return false;
  final bits = x.prefix < y.prefix ? x.prefix : y.prefix;
  if (bits == 0) return true;
  final mask = bits == 32
      ? 0xffffffff
      : (~((1 << (32 - bits)) - 1) & 0xffffffff);
  return (x.value & mask) == (y.value & mask);
}

List<String> parseNetDns(String raw) => raw
    .split(RegExp(r'[\s,]+'))
    .map((x) => x.trim())
    .where((x) => x.isNotEmpty)
    .toList();

void _validateIpFields(NetIpConfig ip, List<String> errors) {
  if (ip.ipMode != NetIpMode.static) return;
  if (ip.address.trim().isEmpty) {
    errors.add('errStaticAddrEmpty');
  } else if (parseNetCidr(ip.address.trim()) == null) {
    errors.add('errStaticAddrInvalid');
  }
  if (ip.gateway.trim().isNotEmpty && !isValidNetIpv4(ip.gateway.trim())) {
    errors.add('errGatewayInvalid');
  }
  for (final d in parseNetDns(ip.dns)) {
    if (!isValidNetIpv4(d)) {
      errors.add('errDnsInvalid');
      break;
    }
  }
}

class EffectiveNetTopology {
  const EffectiveNetTopology(
    this.nics,
    this.bondActive,
    this.bondName,
    this.bridgeActive,
    this.bridgeName,
    this.bondInBridge,
    this.bondSlaves,
  );
  final List<String> nics;
  final bool bondActive;
  final String bondName;
  final bool bridgeActive;
  final String bridgeName;
  final bool bondInBridge;
  final List<String> bondSlaves;
}

EffectiveNetTopology effectiveNetTopology(NetInput inp) {
  final nics = parseNetNics(inp.nics);
  final bondActive = inp.bond.enabled;
  final bondName = inp.bond.name.trim();
  final bridgeActive = inp.bridge.enabled;
  final bridgeName = inp.bridge.name.trim();
  final bondInBridge =
      bondActive && bridgeActive && inp.bridge.members.contains(bondName);
  final bondSlaves = bondActive ? inp.bond.slaves : const <String>[];
  return EffectiveNetTopology(
    nics,
    bondActive,
    bondName,
    bridgeActive,
    bridgeName,
    bondInBridge,
    bondSlaves,
  );
}

bool _isIntIn(String s, int min, int max) {
  final t = s.trim();
  if (!RegExp(r'^\d+$').hasMatch(t)) return false;
  final n = int.tryParse(t);
  return n != null && n >= min && n <= max;
}

List<String> validateNetInput(NetInput inp) {
  final errors = <String>[];
  final nics = parseNetNics(inp.nics);
  if (nics.isEmpty) errors.add('errNicsEmpty');
  for (final n in nics) {
    if (n.length > 15) {
      errors.add('errNicTooLong');
    } else if (!_ifaceRe.hasMatch(n)) {
      errors.add('errNicInvalid');
    }
  }
  final bondName = inp.bond.name.trim();
  if (inp.bond.enabled) {
    if (bondName.isEmpty) {
      errors.add('errBondNameEmpty');
    } else if (bondName.length > 15) {
      errors.add('errBondNameTooLong');
    } else if (!_ifaceRe.hasMatch(bondName)) {
      errors.add('errBondNameInvalid');
    } else if (nics.contains(bondName)) {
      errors.add('errBondNameClash');
    }
    final slaves = inp.bond.slaves;
    if (slaves.length < 2) errors.add('errBondSlavesFew');
    if (slaves.any((s) => !nics.contains(s))) errors.add('errBondSlaveMissing');
    if (slaves.toSet().length != slaves.length) errors.add('errBondSlaveDup');
    if (!RegExp(r'^\d+$').hasMatch(inp.bond.miimon.trim()) ||
        int.parse(inp.bond.miimon.trim()) <= 0) {
      errors.add('errMiimon');
    }
    _validateIpFields(inp.bond, errors);
  }
  final bridgeName = inp.bridge.name.trim();
  final bondInBridge =
      inp.bond.enabled &&
      inp.bridge.enabled &&
      inp.bridge.members.contains(bondName);
  if (inp.bridge.enabled) {
    if (bridgeName.isEmpty) {
      errors.add('errBridgeNameEmpty');
    } else if (bridgeName.length > 15) {
      errors.add('errBridgeNameTooLong');
    } else if (!_ifaceRe.hasMatch(bridgeName)) {
      errors.add('errBridgeNameInvalid');
    } else if (nics.contains(bridgeName)) {
      errors.add('errBridgeNameClash');
    } else if (inp.bond.enabled && bridgeName == bondName) {
      errors.add('errBridgeBondClash');
    }
    if (inp.bridge.members.isEmpty) errors.add('errBridgeMembersEmpty');
    final seen = <String>{};
    for (final m in inp.bridge.members) {
      if (!seen.add(m)) errors.add('errBridgeMemberDup');
      final isBond = inp.bond.enabled && m == bondName;
      if (isBond) continue;
      if (inp.bond.enabled && inp.bond.slaves.contains(m)) {
        errors.add('errBridgeMemberUsedByBond');
      } else if (!nics.contains(m)) {
        errors.add('errBridgeMemberInvalid');
      }
    }
    if (!_isIntIn(inp.bridge.priority, 0, 65535)) errors.add('errPriority');
    if (!_isIntIn(inp.bridge.forwardDelay, 2, 30)) {
      errors.add('errForwardDelay');
    }
    if (!_isIntIn(inp.bridge.helloTime, 1, 10)) errors.add('errHelloTime');
    _validateIpFields(inp.bridge, errors);
  }
  final vlanIds = <String>{};
  for (final v in inp.vlans) {
    final id = v.id.trim();
    final idNum = int.tryParse(id);
    if (!RegExp(r'^\d+$').hasMatch(id) ||
        idNum == null ||
        idNum < 1 ||
        idNum > 4094) {
      errors.add('errVlanId');
    } else if (vlanIds.contains('${v.parent.trim()}:$id')) {
      errors.add('errVlanDup');
    } else {
      vlanIds.add('${v.parent.trim()}:$id');
    }
    final parent = v.parent.trim();
    if (parent.isEmpty) {
      errors.add('errVlanParentEmpty');
    } else if (inp.bond.enabled && inp.bond.slaves.contains(parent)) {
      errors.add('errVlanParentBondSlave');
    } else if (bondInBridge && parent == bondName) {
      errors.add('errVlanParentBridgeBond');
    } else {
      final ok =
          nics.contains(parent) ||
          (inp.bond.enabled && parent == bondName) ||
          (inp.bridge.enabled && parent == bridgeName);
      if (!ok) errors.add('errVlanParentInvalid');
    }
    if (parent.isNotEmpty && id.isNotEmpty && '$parent.$id'.length > 15) {
      errors.add('errVlanNameTooLong');
    }
    _validateIpFields(v, errors);
  }
  final entries = <({String name, String cidr, String gateway})>[];
  if (inp.bond.enabled &&
      !bondInBridge &&
      inp.bond.ipMode == NetIpMode.static &&
      parseNetCidr(inp.bond.address.trim()) != null) {
    entries.add((
      name: bondName,
      cidr: inp.bond.address.trim(),
      gateway: inp.bond.gateway.trim(),
    ));
  }
  if (inp.bridge.enabled &&
      inp.bridge.ipMode == NetIpMode.static &&
      parseNetCidr(inp.bridge.address.trim()) != null) {
    entries.add((
      name: bridgeName,
      cidr: inp.bridge.address.trim(),
      gateway: inp.bridge.gateway.trim(),
    ));
  }
  for (final v in inp.vlans) {
    if (v.ipMode == NetIpMode.static &&
        parseNetCidr(v.address.trim()) != null) {
      entries.add((
        name: '${v.parent.trim()}.${v.id.trim()}',
        cidr: v.address.trim(),
        gateway: v.gateway.trim(),
      ));
    }
  }
  final ips = entries.map((e) => e.cidr.split('/')[0]).toList();
  if (ips.toSet().length != ips.length) errors.add('errDupIp');
  var subnetClash = false;
  for (var i = 0; i < entries.length; i++) {
    for (var j = i + 1; j < entries.length; j++) {
      if (netSameSubnet(entries[i].cidr, entries[j].cidr)) subnetClash = true;
    }
  }
  if (subnetClash) errors.add('errSubnetClash');
  if (entries.where((e) => e.gateway.isNotEmpty).length > 1) {
    errors.add('errMultiGateway');
  }
  return errors;
}

String _bondOptionString(NetBondConfig b) {
  final opts = <String>[
    'mode=${netBondModeValue(b.mode)}',
    'miimon=${b.miimon.trim()}',
  ];
  if (b.mode == NetBondMode.lacp8023ad) {
    opts.add('lacp_rate=${b.lacpRate.name}');
  }
  if ([
    NetBondMode.lacp8023ad,
    NetBondMode.balanceXor,
    NetBondMode.balanceTlb,
    NetBondMode.balanceAlb,
  ].contains(b.mode)) {
    opts.add('xmit_hash_policy=${b.hashPolicy}');
  }
  return opts.join(',');
}

List<String> _nmcliIpLines(String name, NetIpConfig ip) {
  final lines = <String>[];
  if (ip.ipMode == NetIpMode.static) {
    var line =
        'nmcli connection modify "$name" ipv4.method manual ipv4.addresses ${ip.address.trim()}';
    if (ip.gateway.trim().isNotEmpty) {
      line += ' ipv4.gateway ${ip.gateway.trim()}';
    }
    final dns = parseNetDns(ip.dns);
    if (dns.isNotEmpty) line += ' ipv4.dns "${dns.join(' ')}"';
    lines.add(line);
  } else if (ip.ipMode == NetIpMode.dhcp) {
    lines.add('nmcli connection modify "$name" ipv4.method auto');
  } else {
    lines.add(
      'nmcli connection modify "$name" ipv4.method disabled ipv6.method disabled',
    );
  }
  lines.add('nmcli connection modify "$name" connection.autoconnect yes');
  return lines;
}

String buildNetNmcli(NetInput inp) {
  final bond = inp.bond;
  final br = inp.bridge;
  final bondName = bond.name.trim().isEmpty ? 'bond0' : bond.name.trim();
  final brName = br.name.trim().isEmpty ? 'br0' : br.name.trim();
  final bondInBridge =
      bond.enabled && br.enabled && br.members.contains(bondName);
  final vlanNames = inp.vlans
      .map(
        (v) =>
            '${v.parent.trim().isEmpty ? 'eth0' : v.parent.trim()}.${v.id.trim().isEmpty ? '0' : v.id.trim()}',
      )
      .toList();
  final slaveCons = bond.enabled
      ? bond.slaves.map((s) => 'bond-slave-$s').toList()
      : <String>[];
  final bridgePhys = br.enabled
      ? br.members.where((m) => !(bond.enabled && m == bondName)).toList()
      : <String>[];
  final bridgeCons = bridgePhys.map((m) => 'bridge-slave-$m').toList();
  final deleteCons = <String>[
    if (bond.enabled) bondName,
    if (br.enabled) brName,
    ...slaveCons,
    ...bridgeCons,
    ...vlanNames,
  ];
  final lines = <String>[
    '#!/usr/bin/env bash',
    '# 由网工助手「网卡 Bond/Bridge/VLAN 配置生成器」生成',
    '# 建议在 IPMI / 云控制台 / 本地终端执行，避免 SSH 断线',
    'set -euo pipefail',
    '# 1. 删除同名连接（可重复执行）',
    'for con in ${deleteCons.map((x) => '"$x"').join(' ')}; do',
    '  nmcli connection delete "\$con" 2>/dev/null || true',
    'done',
    '# 2. 删除占用物理网卡的旧连接（执行前可先用 nmcli connection show 确认）',
    'for dev in ${parseNetNics(inp.nics).join(' ')}; do',
    r'''  nmcli -t -f UUID,DEVICE connection show | awk -F: -v dev="$dev" '$2 == dev {print $1}' | while read -r uuid; do''',
    r'    [ -n "$uuid" ] && nmcli connection delete "$uuid" || true',
    '  done',
    'done',
  ];
  if (bond.enabled) {
    lines.add('# 3. 创建 Bond $bondName');
    lines.add(
      'nmcli connection add type bond con-name "$bondName" ifname "$bondName" bond.options "${_bondOptionString(bond)}"',
    );
    if (!bondInBridge) lines.addAll(_nmcliIpLines(bondName, bond));
    for (final s in bond.slaves) {
      lines.add(
        'nmcli connection add type ethernet con-name "bond-slave-$s" ifname "$s" master "$bondName"',
      );
      lines.add(
        'nmcli connection modify "bond-slave-$s" ipv4.method disabled ipv6.method disabled connection.autoconnect yes',
      );
    }
  }
  if (br.enabled) {
    lines.add('# 4. 创建 Bridge $brName');
    lines.add(
      'nmcli connection add type bridge con-name "$brName" ifname "$brName"',
    );
    final stp = br.stp ? 'yes' : 'no';
    lines.add(
      'nmcli connection modify "$brName" bridge.stp $stp bridge.priority ${br.priority.trim()} bridge.forward-delay ${br.forwardDelay.trim()} bridge.hello-time ${br.helloTime.trim()}',
    );
    lines.addAll(_nmcliIpLines(brName, br));
    if (bondInBridge) {
      lines.add('# Bond $bondName 作为 Bridge 成员，不单独配置 IP');
      lines.add('nmcli connection modify "$bondName" master "$brName"');
    }
    for (final m in bridgePhys) {
      lines.add(
        'nmcli connection add type ethernet con-name "bridge-slave-$m" ifname "$m" master "$brName"',
      );
      lines.add(
        'nmcli connection modify "bridge-slave-$m" ipv4.method disabled ipv6.method disabled connection.autoconnect yes',
      );
    }
  }
  if (inp.vlans.isNotEmpty) {
    lines.add('# 5. 创建 VLAN 子接口');
    for (final v in inp.vlans) {
      final parent = v.parent.trim().isEmpty ? 'eth0' : v.parent.trim();
      final id = v.id.trim().isEmpty ? '0' : v.id.trim();
      final name = '$parent.$id';
      lines.add(
        'nmcli connection add type vlan con-name "$name" ifname "$name" dev "$parent" id $id',
      );
      lines.addAll(_nmcliIpLines(name, v));
    }
  }
  lines.add('# 7. 激活连接（主设备与父接口在前）');
  final activate = <String>[
    if (bond.enabled) bondName,
    if (br.enabled) brName,
    ...slaveCons,
    ...bridgeCons,
    ...vlanNames,
  ];
  for (final c in activate) {
    lines.add('nmcli connection up "$c"');
  }
  lines.addAll(['# 8. 查看结果', 'nmcli device status', 'ip -br addr']);
  return lines.join('\n');
}

List<String> _yamlIpLines(NetIpConfig ip, String indent) {
  final out = <String>[];
  if (ip.ipMode == NetIpMode.static) {
    out.add('${indent}addresses: [${ip.address.trim()}]');
    if (ip.gateway.trim().isNotEmpty) {
      out.addAll([
        '${indent}routes:',
        '$indent  - to: default',
        '$indent    via: ${ip.gateway.trim()}',
      ]);
    }
    final dns = parseNetDns(ip.dns);
    if (dns.isNotEmpty) {
      out.addAll([
        '${indent}nameservers:',
        '$indent  addresses: [${dns.join(', ')}]',
      ]);
    }
  } else if (ip.ipMode == NetIpMode.dhcp) {
    out.add('${indent}dhcp4: true');
  }
  return out;
}

String buildNetNetplan(NetInput inp) {
  final bond = inp.bond;
  final br = inp.bridge;
  final bondName = bond.name.trim().isEmpty ? 'bond0' : bond.name.trim();
  final brName = br.name.trim().isEmpty ? 'br0' : br.name.trim();
  final bondInBridge =
      bond.enabled && br.enabled && br.members.contains(bondName);
  final nics = parseNetNics(inp.nics);
  final lines = <String>[
    '# 由网工助手生成 - netplan 配置（建议保存为 /etc/netplan/01-network-assistant.yaml）',
    'network:',
    '  version: 2',
    '  renderer: networkd',
    '  ethernets:',
  ];
  for (final n in nics) {
    lines.add('    $n: {}');
  }
  if (nics.isEmpty) lines.add('    {}');
  if (bond.enabled) {
    lines.addAll([
      '  bonds:',
      '    $bondName:',
      '      interfaces: [${bond.slaves.join(', ')}]',
      '      parameters:',
      '        mode: ${netBondModeValue(bond.mode)}',
      '        mii-monitor-interval: ${bond.miimon.trim()}',
      if (bond.mode == NetBondMode.lacp8023ad)
        '        lacp-rate: ${bond.lacpRate.name}',
      if ([
        NetBondMode.lacp8023ad,
        NetBondMode.balanceXor,
        NetBondMode.balanceTlb,
        NetBondMode.balanceAlb,
      ].contains(bond.mode))
        '        transmit-hash-policy: ${bond.hashPolicy}',
    ]);
    if (!bondInBridge) lines.addAll(_yamlIpLines(bond, '      '));
  }
  if (br.enabled) {
    lines.addAll([
      '  bridges:',
      '    $brName:',
      '      interfaces: [${br.members.join(', ')}]',
      '      parameters:',
      '        stp: ${br.stp ? 'true' : 'false'}',
      '        priority: ${br.priority.trim()}',
      '        forward-delay: ${br.forwardDelay.trim()}',
      '        hello-time: ${br.helloTime.trim()}',
    ]);
    lines.addAll(_yamlIpLines(br, '      '));
  }
  if (inp.vlans.isNotEmpty) {
    lines.add('  vlans:');
    for (final v in inp.vlans) {
      final parent = v.parent.trim().isEmpty ? 'eth0' : v.parent.trim();
      final id = v.id.trim().isEmpty ? '0' : v.id.trim();
      lines.addAll([
        '    $parent.$id:',
        '      id: $id',
        '      link: $parent',
      ]);
      lines.addAll(_yamlIpLines(v, '      '));
    }
  }
  return lines.join('\n');
}

List<String> _ifcfgIpLines(NetIpConfig ip) {
  final out = <String>[];
  if (ip.ipMode == NetIpMode.static) {
    final cidr = parseNetCidr(ip.address.trim());
    final ipOnly = cidr != null ? cidr.ip : ip.address.trim();
    out.add('BOOTPROTO=none');
    if (ipOnly.isNotEmpty) out.add('IPADDR=$ipOnly');
    if (cidr != null) out.add('PREFIX=${cidr.prefix}');
    if (ip.gateway.trim().isNotEmpty) out.add('GATEWAY=${ip.gateway.trim()}');
    final dns = parseNetDns(ip.dns);
    for (var i = 0; i < dns.length; i++) {
      out.add('DNS${i + 1}=${dns[i]}');
    }
  } else if (ip.ipMode == NetIpMode.dhcp) {
    out.add('BOOTPROTO=dhcp');
  } else {
    out.add('BOOTPROTO=none');
  }
  out.add('ONBOOT=yes');
  return out;
}

String buildNetIfcfg(NetInput inp) {
  final bond = inp.bond;
  final br = inp.bridge;
  final bondName = bond.name.trim().isEmpty ? 'bond0' : bond.name.trim();
  final brName = br.name.trim().isEmpty ? 'br0' : br.name.trim();
  final bondInBridge =
      bond.enabled && br.enabled && br.members.contains(bondName);
  final blocks = <String>[];
  if (bond.enabled) {
    final lines = <String>[
      '# /etc/sysconfig/network-scripts/ifcfg-$bondName',
      'DEVICE=$bondName',
      'NAME=$bondName',
      'TYPE=Bond',
      'BONDING_MASTER=yes',
      'BONDING_OPTS="${_bondOptionString(bond).replaceAll(',', ' ')}"',
    ];
    if (!bondInBridge) {
      lines.addAll(_ifcfgIpLines(bond));
    } else {
      lines.addAll(['BOOTPROTO=none', 'ONBOOT=yes']);
    }
    blocks.add(lines.join('\n'));
  }
  if (br.enabled) {
    blocks.add(
      [
        '# /etc/sysconfig/network-scripts/ifcfg-$brName',
        'DEVICE=$brName',
        'NAME=$brName',
        'TYPE=Bridge',
        'STP=${br.stp ? 'yes' : 'no'}',
        'PRIORITY=${br.priority.trim()}',
        'DELAY=${br.forwardDelay.trim()}',
        ..._ifcfgIpLines(br),
      ].join('\n'),
    );
  }
  if (bond.enabled) {
    for (final s in bond.slaves) {
      blocks.add(
        [
          '# /etc/sysconfig/network-scripts/ifcfg-$s',
          'DEVICE=$s',
          'NAME=$s',
          'TYPE=Ethernet',
          'MASTER=$bondName',
          'SLAVE=yes',
          'BOOTPROTO=none',
          'ONBOOT=yes',
        ].join('\n'),
      );
    }
  }
  if (br.enabled) {
    for (final m in br.members) {
      if (bond.enabled && m == bondName) {
        blocks.add(
          [
            '# 将 $bondName 桥接到 $brName（请在 $bondName 的 ifcfg 中追加下面一行）',
            'BRIDGE=$brName',
          ].join('\n'),
        );
      } else {
        blocks.add(
          [
            '# /etc/sysconfig/network-scripts/ifcfg-$m',
            'DEVICE=$m',
            'NAME=$m',
            'TYPE=Ethernet',
            'BRIDGE=$brName',
            'BOOTPROTO=none',
            'ONBOOT=yes',
          ].join('\n'),
        );
      }
    }
  }
  for (final v in inp.vlans) {
    final parent = v.parent.trim().isEmpty ? 'eth0' : v.parent.trim();
    final id = v.id.trim().isEmpty ? '0' : v.id.trim();
    final name = '$parent.$id';
    blocks.add(
      [
        '# /etc/sysconfig/network-scripts/ifcfg-$name',
        'DEVICE=$name',
        'NAME=$name',
        'TYPE=Vlan',
        'PHYSDEV=$parent',
        'VLAN=yes',
        'VID=$id',
        ..._ifcfgIpLines(v),
      ].join('\n'),
    );
  }
  return blocks.join('\n\n');
}

List<String> _networkIpLines(NetIpConfig ip) {
  final out = <String>[];
  if (ip.ipMode == NetIpMode.static) {
    out.add('Address=${ip.address.trim()}');
    if (ip.gateway.trim().isNotEmpty) {
      out.add('Gateway=${ip.gateway.trim()}');
    }
    final dns = parseNetDns(ip.dns);
    if (dns.isNotEmpty) out.add('DNS=${dns.join(' ')}');
  } else if (ip.ipMode == NetIpMode.dhcp) {
    out.add('DHCP=ipv4');
  }
  return out;
}

String buildNetNetworkd(NetInput inp) {
  final bond = inp.bond;
  final br = inp.bridge;
  final bondName = bond.name.trim().isEmpty ? 'bond0' : bond.name.trim();
  final brName = br.name.trim().isEmpty ? 'br0' : br.name.trim();
  final bondInBridge =
      bond.enabled && br.enabled && br.members.contains(bondName);
  final blocks = <String>[];
  if (bond.enabled) {
    final dev = <String>[
      '# /etc/systemd/network/10-$bondName.netdev',
      '[NetDev]',
      'Name=$bondName',
      'Kind=bond',
      '',
      '[Bond]',
      'Mode=${netBondModeValue(bond.mode)}',
      'MIIMonitorSec=${bond.miimon.trim()}ms',
      if (bond.mode == NetBondMode.lacp8023ad)
        'LACPTransmitRate=${bond.lacpRate.name}',
      if ([
        NetBondMode.lacp8023ad,
        NetBondMode.balanceXor,
        NetBondMode.balanceTlb,
        NetBondMode.balanceAlb,
      ].contains(bond.mode))
        'TransmitHashPolicy=${bond.hashPolicy}',
    ];
    blocks.add(dev.join('\n'));
    final net = <String>[
      '# /etc/systemd/network/10-$bondName.network',
      '[Match]',
      'Name=$bondName',
      '',
      '[Network]',
    ];
    if (!bondInBridge) {
      net.addAll(_networkIpLines(bond));
    } else {
      net.add('LinkLocalAddressing=no');
      net.add('Bridge=$brName');
    }
    blocks.add(net.join('\n'));
  }
  if (br.enabled) {
    blocks.add(
      [
        '# /etc/systemd/network/10-$brName.netdev',
        '[NetDev]',
        'Name=$brName',
        'Kind=bridge',
        '',
        '[Bridge]',
        'STP=${br.stp ? 'yes' : 'no'}',
        'Priority=${br.priority.trim()}',
        'ForwardDelaySec=${br.forwardDelay.trim()}',
        'HelloTimeSec=${br.helloTime.trim()}',
      ].join('\n'),
    );
    blocks.add(
      [
        '# /etc/systemd/network/10-$brName.network',
        '[Match]',
        'Name=$brName',
        '',
        '[Network]',
        ..._networkIpLines(br),
      ].join('\n'),
    );
  }
  if (bond.enabled) {
    for (final s in bond.slaves) {
      blocks.add(
        [
          '# /etc/systemd/network/10-$s.network',
          '[Match]',
          'Name=$s',
          '',
          '[Network]',
          'Bond=$bondName',
          'LinkLocalAddressing=no',
        ].join('\n'),
      );
    }
  }
  if (br.enabled) {
    for (final m in br.members) {
      if (bond.enabled && m == bondName) continue;
      blocks.add(
        [
          '# /etc/systemd/network/10-$m.network',
          '[Match]',
          'Name=$m',
          '',
          '[Network]',
          'Bridge=$brName',
          'LinkLocalAddressing=no',
        ].join('\n'),
      );
    }
  }
  for (final v in inp.vlans) {
    final parent = v.parent.trim().isEmpty ? 'eth0' : v.parent.trim();
    final id = v.id.trim().isEmpty ? '0' : v.id.trim();
    final name = '$parent.$id';
    blocks.add(
      [
        '# /etc/systemd/network/10-$name.netdev',
        '[NetDev]',
        'Name=$name',
        'Kind=vlan',
        '',
        '[VLAN]',
        'Id=$id',
      ].join('\n'),
    );
    blocks.add(
      [
        '# /etc/systemd/network/10-$name.network',
        '[Match]',
        'Name=$name',
        '',
        '[Network]',
        ..._networkIpLines(v),
      ].join('\n'),
    );
  }
  return blocks.join('\n\n');
}

String buildNetDeploySteps(NetInput inp) {
  final bondName = inp.bond.enabled
      ? (inp.bond.name.trim().isEmpty ? 'bond0' : inp.bond.name.trim())
      : '';
  final lines = <String>[
    '# 1. 备份现有网络配置',
    'sudo cp -a /etc/NetworkManager/system-connections /root/nm-backup-\$(date +%F) 2>/dev/null || true',
    'sudo cp -a /etc/netplan /root/netplan-backup-\$(date +%F) 2>/dev/null || true',
    'sudo cp -a /etc/sysconfig/network-scripts /root/ifcfg-backup-\$(date +%F) 2>/dev/null || true',
    'sudo cp -a /etc/systemd/network /root/networkd-backup-\$(date +%F) 2>/dev/null || true',
    '# 2. 请在 IPMI / 云控制台 / 本地终端操作，不要仅依赖 SSH',
    '# 3. 应用配置（按实际使用的网络管理后端选择一种，不要重复接管同一批网卡）',
    'sudo nmcli connection reload',
    'sudo netplan try   # 60 秒内不确认会自动回滚',
    'sudo netplan apply',
    'sudo systemctl restart systemd-networkd',
    '# 4. 验证结果',
    'ip -br link',
    'ip -br addr',
  ];
  if (bondName.isNotEmpty) lines.add('cat /proc/net/bonding/$bondName');
  lines.addAll([
    '# 5. 回滚（示例，按实际后端选择）',
    'sudo cp -a /root/nm-backup-\$(date +%F)/. /etc/NetworkManager/system-connections/',
    'sudo cp -a /root/netplan-backup-\$(date +%F)/. /etc/netplan/ && sudo netplan apply',
    'sudo cp -a /root/ifcfg-backup-\$(date +%F)/. /etc/sysconfig/network-scripts/ && sudo systemctl restart network',
  ]);
  return lines.join('\n');
}

class NetRisk {
  const NetRisk(this.level, this.key, [this.args = const []]);
  final NetRiskLevel level;
  final String key;
  final List<Object?> args;
}

List<NetRisk> checkNetRisks(NetInput inp) {
  final risks = <NetRisk>[];
  final bond = inp.bond;
  final br = inp.bridge;
  final bondName = bond.name.trim().isEmpty ? 'bond0' : bond.name.trim();
  final bondInBridge =
      bond.enabled && br.enabled && br.members.contains(bondName);
  if (bond.enabled && bond.mode == NetBondMode.lacp8023ad) {
    risks.add(const NetRisk(NetRiskLevel.medium, 'riskLacp'));
  }
  if (bond.enabled && bond.mode == NetBondMode.activeBackup) {
    risks.add(const NetRisk(NetRiskLevel.low, 'riskActiveBackup'));
  }
  if (bondInBridge && bond.ipMode != NetIpMode.none) {
    risks.add(NetRisk(NetRiskLevel.medium, 'riskBondInBridgeIp', [bondName]));
  }
  if (br.enabled && !br.stp) {
    risks.add(const NetRisk(NetRiskLevel.low, 'riskNoStp'));
  }
  if ((bond.enabled && !bondInBridge && bond.ipMode == NetIpMode.dhcp) ||
      (br.enabled && br.ipMode == NetIpMode.dhcp)) {
    risks.add(const NetRisk(NetRiskLevel.low, 'riskDhcp'));
  }
  if (inp.vlans.isNotEmpty) {
    risks.add(const NetRisk(NetRiskLevel.low, 'riskVlanTrunk'));
  }
  final gatewayChecks = <({String name, NetIpConfig ip})>[];
  if (bond.enabled && !bondInBridge) {
    gatewayChecks.add((name: bondName, ip: bond));
  }
  if (br.enabled) {
    gatewayChecks.add((
      name: br.name.trim().isEmpty ? 'br0' : br.name.trim(),
      ip: br,
    ));
  }
  for (final v in inp.vlans) {
    gatewayChecks.add((name: '${v.parent.trim()}.${v.id.trim()}', ip: v));
  }
  for (final g in gatewayChecks) {
    if (g.ip.ipMode != NetIpMode.static || g.ip.gateway.trim().isEmpty) {
      continue;
    }
    final cidr = parseNetCidr(g.ip.address.trim());
    final gw = g.ip.gateway.trim();
    if (cidr != null &&
        isValidNetIpv4(gw) &&
        !netSameSubnet(g.ip.address.trim(), '$gw/${cidr.prefix}')) {
      risks.add(NetRisk(NetRiskLevel.low, 'riskGatewayOutside', [gw, g.name]));
    }
  }
  return risks;
}

NetRiskLevel overallNetRisk(List<NetRisk> risks) {
  if (risks.any((r) => r.level == NetRiskLevel.high)) return NetRiskLevel.high;
  if (risks.any((r) => r.level == NetRiskLevel.medium)) {
    return NetRiskLevel.medium;
  }
  return NetRiskLevel.low;
}
