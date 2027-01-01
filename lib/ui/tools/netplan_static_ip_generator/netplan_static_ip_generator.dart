/// netplan 静态 IP 配置生成：生成 Ubuntu / Debian Netplan YAML，附校验、风险与部署命令。
library;

enum NetplanRenderer { auto, networkd, networkManager }

enum IpFamily { v4, v6 }

enum NetplanRiskLevel { high, medium, low }

class NetplanIfaceInput {
  const NetplanIfaceInput({
    required this.id,
    this.name = 'eth0',
    this.mac = '',
    this.mtu = '',
    this.optional = false,
    this.addresses = '192.168.1.10/24',
    this.gateway = '192.168.1.1',
    this.gatewayMetric = '',
    this.dns = '223.5.5.5, 119.29.29.29',
    this.dnsSearch = '',
  });

  final String id;
  final String name;
  final String mac;
  final String mtu;
  final bool optional;
  final String addresses;
  final String gateway;
  final String gatewayMetric;
  final String dns;
  final String dnsSearch;

  NetplanIfaceInput copyWith({
    String? name,
    String? mac,
    String? mtu,
    bool? optional,
    String? addresses,
    String? gateway,
    String? gatewayMetric,
    String? dns,
    String? dnsSearch,
  }) => NetplanIfaceInput(
    id: id,
    name: name ?? this.name,
    mac: mac ?? this.mac,
    mtu: mtu ?? this.mtu,
    optional: optional ?? this.optional,
    addresses: addresses ?? this.addresses,
    gateway: gateway ?? this.gateway,
    gatewayMetric: gatewayMetric ?? this.gatewayMetric,
    dns: dns ?? this.dns,
    dnsSearch: dnsSearch ?? this.dnsSearch,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'mac': mac,
    'mtu': mtu,
    'optional': optional,
    'addresses': addresses,
    'gateway': gateway,
    'gatewayMetric': gatewayMetric,
    'dns': dns,
    'dnsSearch': dnsSearch,
  };

  factory NetplanIfaceInput.fromJson(Map<String, dynamic> j) =>
      NetplanIfaceInput(
        id: '${j['id']}',
        name: '${j['name'] ?? 'eth0'}',
        mac: '${j['mac'] ?? ''}',
        mtu: '${j['mtu'] ?? ''}',
        optional: j['optional'] == true,
        addresses: '${j['addresses'] ?? ''}',
        gateway: '${j['gateway'] ?? ''}',
        gatewayMetric: '${j['gatewayMetric'] ?? ''}',
        dns: '${j['dns'] ?? ''}',
        dnsSearch: '${j['dnsSearch'] ?? ''}',
      );
}

class NetplanRouteInput {
  const NetplanRouteInput({
    required this.id,
    required this.ifaceId,
    this.to = '',
    this.via = '',
    this.metric = '',
  });

  final String id;
  final String ifaceId;
  final String to;
  final String via;
  final String metric;

  NetplanRouteInput copyWith({
    String? ifaceId,
    String? to,
    String? via,
    String? metric,
  }) => NetplanRouteInput(
    id: id,
    ifaceId: ifaceId ?? this.ifaceId,
    to: to ?? this.to,
    via: via ?? this.via,
    metric: metric ?? this.metric,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'ifaceId': ifaceId,
    'to': to,
    'via': via,
    'metric': metric,
  };

  factory NetplanRouteInput.fromJson(Map<String, dynamic> j) =>
      NetplanRouteInput(
        id: '${j['id']}',
        ifaceId: '${j['ifaceId']}',
        to: '${j['to'] ?? ''}',
        via: '${j['via'] ?? ''}',
        metric: '${j['metric'] ?? ''}',
      );
}

class NetplanInput {
  const NetplanInput({
    this.filename = '01-netcfg.yaml',
    this.renderer = NetplanRenderer.auto,
    this.interfaces = const [NetplanIfaceInput(id: 'nic-1')],
    this.routes = const [],
  });

  final String filename;
  final NetplanRenderer renderer;
  final List<NetplanIfaceInput> interfaces;
  final List<NetplanRouteInput> routes;
}

class NetplanPreset {
  const NetplanPreset(this.key, this.labelKey, this.descKey, this.input);
  final String key;
  final String labelKey;
  final String descKey;
  final NetplanInput input;
}

const List<NetplanPreset> kNetplanPresets = [
  NetplanPreset('single', 'presetSingle', 'presetSingleDesc', NetplanInput()),
  NetplanPreset(
    'dual',
    'presetDual',
    'presetDualDesc',
    NetplanInput(
      interfaces: [
        NetplanIfaceInput(
          id: 'nic-1',
          name: 'eth0',
          addresses: '10.0.1.10/24',
          gateway: '10.0.1.1',
        ),
        NetplanIfaceInput(
          id: 'nic-2',
          name: 'eth1',
          addresses: '192.168.100.10/24',
          gateway: '',
          dns: '',
        ),
      ],
    ),
  ),
  NetplanPreset(
    'vip',
    'presetVip',
    'presetVipDesc',
    NetplanInput(
      interfaces: [
        NetplanIfaceInput(
          id: 'nic-1',
          addresses: '192.168.1.10/24\n192.168.1.20/24',
        ),
      ],
    ),
  ),
  NetplanPreset(
    'routes',
    'presetRoutes',
    'presetRoutesDesc',
    NetplanInput(
      routes: [
        NetplanRouteInput(
          id: 'route-1',
          ifaceId: 'nic-1',
          to: '10.10.0.0/16',
          via: '192.168.1.254',
          metric: '100',
        ),
        NetplanRouteInput(
          id: 'route-2',
          ifaceId: 'nic-1',
          to: '172.16.0.0/12',
          via: '192.168.1.254',
          metric: '100',
        ),
      ],
    ),
  ),
  NetplanPreset(
    'dualstack',
    'presetDualStack',
    'presetDualStackDesc',
    NetplanInput(
      interfaces: [
        NetplanIfaceInput(
          id: 'nic-1',
          addresses: '192.168.1.10/24\n2001:db8::10/64',
          gateway: '192.168.1.1\n2001:db8::1',
          dns: '223.5.5.5, 119.29.29.29, 2400:3200::1',
        ),
      ],
    ),
  ),
];

String netplanRendererLabelKey(NetplanRenderer r) => switch (r) {
  NetplanRenderer.auto => 'rendererAuto',
  NetplanRenderer.networkd => 'rendererNetworkd',
  NetplanRenderer.networkManager => 'rendererNetworkManager',
};

List<String> splitNetplanList(String raw) => raw
    .split(RegExp(r'[\s,;]+'))
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .toList();

List<String> splitNetplanLines(String raw) => raw
    .split(RegExp(r'[\n,]+'))
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .toList();

BigInt? parseNetplanIpv4(String s) {
  final parts = s.split('.');
  if (parts.length != 4) return null;
  var n = BigInt.zero;
  for (final p in parts) {
    if (!RegExp(r'^\d{1,3}$').hasMatch(p)) return null;
    if (p.length > 1 && p.startsWith('0')) return null;
    final v = int.parse(p);
    if (v > 255) return null;
    n = (n << 8) | BigInt.from(v);
  }
  return n;
}

BigInt? parseNetplanIpv6(String s) {
  if (!s.contains(':')) return null;
  if ('::'.allMatches(s).length > 1) return null;
  var full = s;
  if (s.contains('::')) {
    final idx = s.indexOf('::');
    final a = s.substring(0, idx);
    final b = s.substring(idx + 2);
    final ga = a.isEmpty ? <String>[] : a.split(':');
    final gb = b.isEmpty ? <String>[] : b.split(':');
    final missing = 8 - ga.length - gb.length;
    if (missing < 1) return null;
    full = [...ga, ...List.filled(missing, '0'), ...gb].join(':');
  }
  final groups = full.split(':');
  if (groups.length != 8) return null;
  var n = BigInt.zero;
  for (final g in groups) {
    if (!RegExp(r'^[0-9A-Fa-f]{1,4}$').hasMatch(g)) return null;
    n = (n << 16) | BigInt.parse(g, radix: 16);
  }
  return n;
}

class ParsedNetplanIp {
  const ParsedNetplanIp(this.family, this.value);
  final IpFamily family;
  final BigInt value;
}

ParsedNetplanIp? parseNetplanIp(String raw) {
  final s = raw.trim();
  if (s.isEmpty) return null;
  if (s.contains(':')) {
    final v6 = parseNetplanIpv6(s);
    return v6 == null ? null : ParsedNetplanIp(IpFamily.v6, v6);
  }
  final v4 = parseNetplanIpv4(s);
  return v4 == null ? null : ParsedNetplanIp(IpFamily.v4, v4);
}

int _bitsOf(IpFamily f) => f == IpFamily.v4 ? 32 : 128;

BigInt _maskOf(IpFamily f, int prefix) {
  final bits = _bitsOf(f);
  if (prefix <= 0) return BigInt.zero;
  final full = (BigInt.one << bits) - BigInt.one;
  return (full << (bits - prefix)) & full;
}

class ParsedNetplanCidr {
  const ParsedNetplanCidr(this.family, this.value, this.prefix, this.network);
  final IpFamily family;
  final BigInt value;
  final int prefix;
  final BigInt network;
}

ParsedNetplanCidr? parseNetplanCidr(String raw) {
  final s = raw.trim();
  final idx = s.lastIndexOf('/');
  if (idx <= 0) return null;
  final ip = parseNetplanIp(s.substring(0, idx));
  if (ip == null) return null;
  final prefixStr = s.substring(idx + 1);
  if (!RegExp(r'^\d{1,3}$').hasMatch(prefixStr)) return null;
  if (prefixStr.length > 1 && prefixStr.startsWith('0')) return null;
  final prefix = int.parse(prefixStr);
  final max = _bitsOf(ip.family);
  if (prefix < 0 || prefix > max) return null;
  final network = ip.value & _maskOf(ip.family, prefix);
  return ParsedNetplanCidr(ip.family, ip.value, prefix, network);
}

bool netplanCidrsOverlap(ParsedNetplanCidr a, ParsedNetplanCidr b) {
  if (a.family != b.family) return false;
  final minPrefix = a.prefix < b.prefix ? a.prefix : b.prefix;
  final mask = _maskOf(a.family, minPrefix);
  return (a.network & mask) == (b.network & mask);
}

int? _parseMetric(String raw) {
  final s = raw.trim();
  if (s.isEmpty || RegExp(r'^\d+$').hasMatch(s) == false) return null;
  final n = int.tryParse(s);
  if (n == null || n < 0 || n > 4294967295) return null;
  return n;
}

bool _metricInvalid(String raw) =>
    raw.trim().isNotEmpty && _parseMetric(raw) == null;

int? _parseMtu(String raw) {
  final s = raw.trim();
  if (s.isEmpty || RegExp(r'^\d+$').hasMatch(s) == false) return null;
  final n = int.tryParse(s);
  if (n == null || n < 68 || n > 65535) return null;
  return n;
}

bool _mtuInvalid(String raw) => raw.trim().isNotEmpty && _parseMtu(raw) == null;

final RegExp _ifnameRe = RegExp(r'^[A-Za-z0-9][A-Za-z0-9_.:-]{0,14}$');
final RegExp _macRe = RegExp(r'^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$');
final RegExp _domainRe = RegExp(
  r'^[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?(\.[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?)*$',
);
final RegExp _filenameRe = RegExp(r'^[A-Za-z0-9][A-Za-z0-9_.-]*\.ya?ml$');

class ParsedNetplanIface {
  final List<ParsedNetplanCidr> addresses = [];
  final List<String> badAddresses = [];
  final List<ParsedNetplanIp> gateways = [];
  final List<String> badGateways = [];
  final List<String> dns = [];
  final List<String> badDns = [];
  final List<String> search = [];
  final List<String> badSearch = [];
}

ParsedNetplanIface _parseIfaceFields(NetplanIfaceInput i) {
  final p = ParsedNetplanIface();
  for (final a in splitNetplanLines(i.addresses)) {
    final c = parseNetplanCidr(a);
    if (c != null) {
      p.addresses.add(c);
    } else {
      p.badAddresses.add(a);
    }
  }
  for (final g in splitNetplanLines(i.gateway)) {
    final ip = parseNetplanIp(g);
    if (ip != null && !g.contains('/')) {
      p.gateways.add(ip);
    } else {
      p.badGateways.add(g);
    }
  }
  for (final d in splitNetplanList(i.dns)) {
    if (parseNetplanIp(d) != null) {
      p.dns.add(d);
    } else {
      p.badDns.add(d);
    }
  }
  p.search.addAll(splitNetplanList(i.dnsSearch));
  p.badSearch.addAll(p.search.where((s) => !_domainRe.hasMatch(s)));
  return p;
}

List<String> validateNetplanInput(NetplanInput inp) {
  final errors = <String>[];
  final filename = inp.filename.trim();
  if (filename.isEmpty) {
    errors.add('errFilenameEmpty');
  } else if (filename.contains('/') ||
      filename.contains('\\') ||
      !_filenameRe.hasMatch(filename)) {
    errors.add('errFilenameInvalid');
  }
  if (inp.interfaces.isEmpty) errors.add('errNoIface');
  final names = <String, int>{};
  final allCidrs = <({int ifaceIdx, ParsedNetplanCidr cidr})>[];
  final defaultRoutes = <({IpFamily family, int? metric})>[];

  for (var idx = 0; idx < inp.interfaces.length; idx++) {
    final iface = inp.interfaces[idx];
    final name = iface.name.trim();
    if (name.isEmpty) {
      errors.add('errNameEmpty');
    } else if (!_ifnameRe.hasMatch(name)) {
      errors.add('errNameInvalid');
    } else {
      names[name] = (names[name] ?? 0) + 1;
    }
    if (iface.mac.trim().isNotEmpty && !_macRe.hasMatch(iface.mac.trim())) {
      errors.add('errMacInvalid');
    }
    if (_mtuInvalid(iface.mtu)) errors.add('errMtu');
    final parsed = _parseIfaceFields(iface);
    if (iface.addresses.trim().isEmpty) {
      errors.add('errAddrEmpty');
    } else if (parsed.badAddresses.isNotEmpty) {
      errors.add('errAddrInvalid');
    }
    if (parsed.badGateways.isNotEmpty) errors.add('errGatewayInvalid');
    if (parsed.badDns.isNotEmpty) errors.add('errDnsInvalid');
    if (parsed.badSearch.isNotEmpty) errors.add('errSearchInvalid');
    if (_metricInvalid(iface.gatewayMetric)) errors.add('errMetric');
    final metricVal = _parseMetric(iface.gatewayMetric);
    for (final gw in parsed.gateways) {
      final sameFamily = parsed.addresses
          .where((a) => a.family == gw.family)
          .toList();
      if (sameFamily.isEmpty) {
        errors.add('errGatewayFamily');
      } else if (!sameFamily.any(
        (a) => (gw.value & _maskOf(a.family, a.prefix)) == a.network,
      )) {
        errors.add('errGatewayOutside');
      }
      defaultRoutes.add((family: gw.family, metric: metricVal));
    }
    final seen = <String>{};
    for (final a in parsed.addresses) {
      final key = '${a.family.name}:${a.value}/$a.prefix';
      if (!seen.add(key)) errors.add('errAddrDuplicate');
      allCidrs.add((ifaceIdx: idx, cidr: a));
    }
  }
  if (names.values.any((c) => c > 1)) errors.add('errNameDuplicate');
  var overlap = false;
  for (var i = 0; i < allCidrs.length && !overlap; i++) {
    for (var j = i + 1; j < allCidrs.length; j++) {
      if (allCidrs[i].ifaceIdx == allCidrs[j].ifaceIdx) continue;
      if (netplanCidrsOverlap(allCidrs[i].cidr, allCidrs[j].cidr)) {
        overlap = true;
        break;
      }
    }
  }
  if (overlap) errors.add('errOverlap');

  final ifaceIds = inp.interfaces.map((i) => i.id).toSet();
  for (final r in inp.routes) {
    if (r.ifaceId.isEmpty || !ifaceIds.contains(r.ifaceId)) {
      errors.add('errRouteIface');
    }
    final to = parseNetplanCidr(r.to);
    if (to == null) errors.add('errRouteTo');
    final via = parseNetplanIp(r.via);
    if (via == null || r.via.contains('/')) errors.add('errRouteVia');
    if (to != null && via != null && to.family != via.family) {
      errors.add('errRouteFamily');
    }
    if (_metricInvalid(r.metric)) errors.add('errMetric');
    if (to != null && to.prefix == 0) {
      defaultRoutes.add((family: to.family, metric: _parseMetric(r.metric)));
    }
  }
  for (final family in IpFamily.values) {
    final list = defaultRoutes.where((r) => r.family == family).toList();
    if (list.length > 1) {
      final metrics = list.map((r) => r.metric).toList();
      final valid =
          metrics.every((m) => m != null) &&
          metrics.toSet().length == metrics.length;
      if (!valid) errors.add('errMultiDefaultMetric');
    }
  }
  return errors.toSet().toList();
}

String _yamlToken(String raw) {
  final v = raw.trim();
  if (RegExp(
        r'^[:#?&*!|>'
        '"%@`]',
      ).hasMatch(v) ||
      v.contains(': ') ||
      v.contains(' #')) {
    return '"$v"';
  }
  return v;
}

String formatNetplanIpv4(BigInt value) => [
  for (final shift in [24, 16, 8, 0])
    ((value >> shift) & BigInt.from(255)).toString(),
].join('.');

String formatNetplanIpv6(BigInt value) {
  final groups = <String>[];
  for (var i = 0; i < 8; i++) {
    groups.add(((value >> (i * 16)) & BigInt.from(0xffff)).toRadixString(16));
  }
  var bestStart = -1;
  var bestLen = 0;
  for (var i = 0; i < 8; i++) {
    if (groups[i] == '0') {
      var j = i;
      while (j < 8 && groups[j] == '0') {
        j++;
      }
      if (j - i > bestLen) {
        bestStart = i;
        bestLen = j - i;
      }
    }
  }
  if (bestLen >= 2) {
    final head = groups.sublist(0, bestStart).join(':');
    final tail = groups.sublist(bestStart + bestLen).join(':');
    return '$head::$tail';
  }
  return groups.join(':');
}

class _RouteOut {
  const _RouteOut(this.to, this.via, [this.metric]);
  final String to;
  final String via;
  final int? metric;
}

List<_RouteOut> _ifaceRoutes(
  NetplanIfaceInput iface,
  List<NetplanRouteInput> routes,
) {
  final out = <_RouteOut>[];
  final parsed = _parseIfaceFields(iface);
  final metric = _parseMetric(iface.gatewayMetric);
  for (final gw in parsed.gateways) {
    out.add(
      _RouteOut(
        gw.family == IpFamily.v4 ? 'default' : '"::/0"',
        gw.family == IpFamily.v4
            ? formatNetplanIpv4(gw.value)
            : formatNetplanIpv6(gw.value),
        metric,
      ),
    );
  }
  for (final r in routes) {
    if (r.ifaceId != iface.id) continue;
    final to = parseNetplanCidr(r.to);
    final via = parseNetplanIp(r.via);
    if (to == null || via == null) continue;
    out.add(
      _RouteOut(_yamlToken(r.to), _yamlToken(r.via), _parseMetric(r.metric)),
    );
  }
  return out;
}

String buildNetplanYaml(NetplanInput inp) {
  final filename = inp.filename.trim().isEmpty
      ? '01-netcfg.yaml'
      : inp.filename.trim();
  final lines = <String>[
    '# /etc/netplan/$filename',
    '# 由网工助手生成 - netplan 静态 IP 配置',
    '# 应用前先 ls /etc/netplan/ 检查是否与 cloud-init 等配置冲突',
    '# 验证与应用：sudo chmod 600 /etc/netplan/$filename && sudo netplan try',
    'network:',
    '  version: 2',
    if (inp.renderer == NetplanRenderer.networkd) '  renderer: networkd',
    if (inp.renderer == NetplanRenderer.networkManager)
      '  renderer: NetworkManager',
    '  ethernets:',
  ];
  for (final iface in inp.interfaces) {
    final name = iface.name.trim().isEmpty ? 'eth0' : iface.name.trim();
    final parsed = _parseIfaceFields(iface);
    final mtu = _parseMtu(iface.mtu);
    lines.addAll(['    $name:', '      dhcp4: false', '      dhcp6: false']);
    if (iface.mac.trim().isNotEmpty) {
      lines.addAll([
        '      match:',
        '        macaddress: "${iface.mac.trim()}"',
      ]);
    }
    if (mtu != null) lines.add('      mtu: $mtu');
    if (iface.optional) lines.add('      optional: true');
    if (parsed.addresses.isNotEmpty) {
      lines.add('      addresses:');
      for (final a in parsed.addresses) {
        final ip = a.family == IpFamily.v4
            ? formatNetplanIpv4(a.value)
            : formatNetplanIpv6(a.value);
        lines.add('        - $ip/${a.prefix}');
      }
    }
    final routes = _ifaceRoutes(iface, inp.routes);
    if (routes.isNotEmpty) {
      lines.add('      routes:');
      for (final r in routes) {
        lines.add('        - to: ${r.to}');
        lines.add('          via: ${r.via}');
        if (r.metric != null) lines.add('          metric: ${r.metric}');
      }
    }
    if (parsed.dns.isNotEmpty || parsed.search.isNotEmpty) {
      lines.add('      nameservers:');
      if (parsed.dns.isNotEmpty) {
        lines.add('        addresses:');
        for (final d in parsed.dns) {
          lines.add('          - ${_yamlToken(d)}');
        }
      }
      if (parsed.search.isNotEmpty) {
        lines.add('        search:');
        for (final s in parsed.search) {
          lines.add('          - ${_yamlToken(s)}');
        }
      }
    }
  }
  return lines.join('\n');
}

String buildNetplanCommands(NetplanInput inp) {
  final filename = inp.filename.trim().isEmpty
      ? '01-netcfg.yaml'
      : inp.filename.trim();
  final yaml = buildNetplanYaml(inp);
  var pingTarget = '223.5.5.5';
  for (final iface in inp.interfaces) {
    final parsed = _parseIfaceFields(iface);
    if (parsed.dns.isNotEmpty) {
      pingTarget = parsed.dns.first;
      break;
    }
  }
  return [
    '# 1. 查看现有配置，确认无 cloud-init 等冲突',
    'ls -l /etc/netplan/',
    '# 2. 备份当前 netplan 配置',
    r'sudo cp -a /etc/netplan /etc/netplan.bak.$(date +%Y%m%d%H%M%S)',
    '# 3. 写入新配置并收紧权限（属主 root，权限 600）',
    "sudo tee /etc/netplan/$filename > /dev/null <<'EOF'",
    yaml,
    'EOF',
    'sudo chown root:root /etc/netplan/$filename',
    'sudo chmod 600 /etc/netplan/$filename',
    '# 4. 检查 cloud-init 是否同时管理网络（如有冲突需禁用其网络配置）',
    'grep -R "network" /etc/cloud/cloud.cfg /etc/cloud/cloud.cfg.d/ 2>/dev/null',
    '# 5. 生成后端配置并校验 YAML 语法',
    'sudo netplan generate',
    '# 6. 试运行：60 秒内未确认会自动回滚',
    'sudo netplan try',
    '# 7. 确认无误后正式应用',
    'sudo netplan apply',
    '# 8. 验证地址、路由与 DNS',
    'ip -br addr show',
    'ip route show',
    'ip -6 route show',
    'resolvectl status 2>/dev/null || cat /etc/resolv.conf',
    'ping -c 3 $pingTarget',
    '# 9. 异常时回滚：恢复备份目录后重新应用',
    '# sudo cp -a /etc/netplan.bak.<时间戳>/. /etc/netplan/ && sudo netplan apply',
  ].join('\n');
}

class NetplanSummary {
  const NetplanSummary(
    this.interfaces,
    this.addresses,
    this.additionalRoutes,
    this.defaultRoutes,
  );
  final int interfaces;
  final int addresses;
  final int additionalRoutes;
  final int defaultRoutes;
}

NetplanSummary summarizeNetplan(NetplanInput inp) {
  var addresses = 0;
  var defaultRoutes = 0;
  for (final iface in inp.interfaces) {
    final parsed = _parseIfaceFields(iface);
    addresses += parsed.addresses.length;
    defaultRoutes += parsed.gateways.length;
  }
  for (final r in inp.routes) {
    final to = parseNetplanCidr(r.to);
    if (to != null && to.prefix == 0) defaultRoutes++;
  }
  return NetplanSummary(
    inp.interfaces.length,
    addresses,
    inp.routes.length,
    defaultRoutes,
  );
}

class NetplanRisk {
  const NetplanRisk(this.level, this.key);
  final NetplanRiskLevel level;
  final String key;
}

List<NetplanRisk> checkNetplanRisks(NetplanInput inp) {
  final risks = <NetplanRisk>[];
  if (inp.renderer == NetplanRenderer.auto) {
    risks.add(const NetplanRisk(NetplanRiskLevel.low, 'riskNoRenderer'));
  }
  final summary = summarizeNetplan(inp);
  if (summary.defaultRoutes > 1) {
    risks.add(const NetplanRisk(NetplanRiskLevel.low, 'riskMultiDefault'));
  }
  if (summary.defaultRoutes == 0) {
    risks.add(const NetplanRisk(NetplanRiskLevel.low, 'riskNoDefault'));
  }
  if (inp.interfaces.any((i) => splitNetplanList(i.dns).isEmpty)) {
    risks.add(const NetplanRisk(NetplanRiskLevel.low, 'riskNoDns'));
  }
  if (inp.interfaces.any((i) => i.mac.trim().isNotEmpty)) {
    risks.add(const NetplanRisk(NetplanRiskLevel.low, 'riskMacMatch'));
  }
  if (inp.routes.any((r) => r.metric.trim().isEmpty)) {
    risks.add(const NetplanRisk(NetplanRiskLevel.low, 'riskRouteMetric'));
  }
  if (inp.filename.trim().isNotEmpty &&
      inp.filename.trim() != '01-netcfg.yaml') {
    risks.add(const NetplanRisk(NetplanRiskLevel.low, 'riskFilename'));
  }
  return risks;
}

NetplanRiskLevel overallNetplanRisk(List<NetplanRisk> risks) {
  if (risks.any((r) => r.level == NetplanRiskLevel.high)) {
    return NetplanRiskLevel.high;
  }
  if (risks.any((r) => r.level == NetplanRiskLevel.medium)) {
    return NetplanRiskLevel.medium;
  }
  return NetplanRiskLevel.low;
}
