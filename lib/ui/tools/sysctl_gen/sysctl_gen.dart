/// Sysctl 参数生成器的计算与数据部分（纯 Dart）。
library;

/// 参数分组。
enum SysctlGroup { net, mem, fs, kernel, security }

/// 分组顺序。
const List<SysctlGroup> kSysctlGroups = <SysctlGroup>[
  SysctlGroup.net,
  SysctlGroup.mem,
  SysctlGroup.fs,
  SysctlGroup.kernel,
  SysctlGroup.security,
];

/// 分组显示名所用的文案键。
const Map<SysctlGroup, String> kSysctlGroupKeys = <SysctlGroup, String>{
  SysctlGroup.net: 'groupNet',
  SysctlGroup.mem: 'groupMem',
  SysctlGroup.fs: 'groupFs',
  SysctlGroup.kernel: 'groupKernel',
  SysctlGroup.security: 'groupSecurity',
};

/// 一条内核参数。
class SysctlParam {
  const SysctlParam({
    required this.key,
    required this.group,
    required this.value,
    required this.descKey,
  });

  final String key;
  final SysctlGroup group;
  final String value;
  final String descKey;
}

/// 场景预设。
class SysctlPreset {
  const SysctlPreset({
    required this.key,
    required this.labelKey,
    required this.descKey,
    required this.params,
  });

  final String key;
  final String labelKey;
  final String descKey;
  final Map<String, String> params;
}

/// 内置参数。
const List<SysctlParam> kSysctlParams = <SysctlParam>[
  SysctlParam(
    key: 'net.core.somaxconn',
    group: SysctlGroup.net,
    value: '4096',
    descKey: 'd_somaxconn',
  ),
  SysctlParam(
    key: 'net.core.netdev_max_backlog',
    group: SysctlGroup.net,
    value: '16384',
    descKey: 'd_netdev_max_backlog',
  ),
  SysctlParam(
    key: 'net.ipv4.tcp_max_syn_backlog',
    group: SysctlGroup.net,
    value: '8192',
    descKey: 'd_tcp_max_syn_backlog',
  ),
  SysctlParam(
    key: 'net.ipv4.ip_local_port_range',
    group: SysctlGroup.net,
    value: '1024 65000',
    descKey: 'd_ip_local_port_range',
  ),
  SysctlParam(
    key: 'net.ipv4.tcp_tw_reuse',
    group: SysctlGroup.net,
    value: '1',
    descKey: 'd_tcp_tw_reuse',
  ),
  SysctlParam(
    key: 'net.ipv4.tcp_fin_timeout',
    group: SysctlGroup.net,
    value: '30',
    descKey: 'd_tcp_fin_timeout',
  ),
  SysctlParam(
    key: 'net.ipv4.tcp_keepalive_time',
    group: SysctlGroup.net,
    value: '600',
    descKey: 'd_tcp_keepalive_time',
  ),
  SysctlParam(
    key: 'net.ipv4.tcp_congestion_control',
    group: SysctlGroup.net,
    value: 'bbr',
    descKey: 'd_tcp_congestion_control',
  ),
  SysctlParam(
    key: 'net.core.rmem_max',
    group: SysctlGroup.net,
    value: '16777216',
    descKey: 'd_rmem_max',
  ),
  SysctlParam(
    key: 'net.core.wmem_max',
    group: SysctlGroup.net,
    value: '16777216',
    descKey: 'd_wmem_max',
  ),
  SysctlParam(
    key: 'net.ipv4.tcp_rmem',
    group: SysctlGroup.net,
    value: '4096 87380 16777216',
    descKey: 'd_tcp_rmem',
  ),
  SysctlParam(
    key: 'net.ipv4.tcp_wmem',
    group: SysctlGroup.net,
    value: '4096 65536 16777216',
    descKey: 'd_tcp_wmem',
  ),
  SysctlParam(
    key: 'net.ipv4.ip_forward',
    group: SysctlGroup.net,
    value: '1',
    descKey: 'd_ip_forward',
  ),
  SysctlParam(
    key: 'net.bridge.bridge-nf-call-iptables',
    group: SysctlGroup.net,
    value: '1',
    descKey: 'd_bridge_nf',
  ),
  SysctlParam(
    key: 'vm.swappiness',
    group: SysctlGroup.mem,
    value: '10',
    descKey: 'd_swappiness',
  ),
  SysctlParam(
    key: 'vm.overcommit_memory',
    group: SysctlGroup.mem,
    value: '1',
    descKey: 'd_overcommit_memory',
  ),
  SysctlParam(
    key: 'vm.max_map_count',
    group: SysctlGroup.mem,
    value: '262144',
    descKey: 'd_max_map_count',
  ),
  SysctlParam(
    key: 'vm.dirty_ratio',
    group: SysctlGroup.mem,
    value: '20',
    descKey: 'd_dirty_ratio',
  ),
  SysctlParam(
    key: 'vm.dirty_background_ratio',
    group: SysctlGroup.mem,
    value: '10',
    descKey: 'd_dirty_background_ratio',
  ),
  SysctlParam(
    key: 'fs.file-max',
    group: SysctlGroup.fs,
    value: '1048576',
    descKey: 'd_file_max',
  ),
  SysctlParam(
    key: 'fs.inotify.max_user_watches',
    group: SysctlGroup.fs,
    value: '524288',
    descKey: 'd_inotify_watches',
  ),
  SysctlParam(
    key: 'fs.inotify.max_user_instances',
    group: SysctlGroup.fs,
    value: '1024',
    descKey: 'd_inotify_instances',
  ),
  SysctlParam(
    key: 'kernel.pid_max',
    group: SysctlGroup.kernel,
    value: '4194304',
    descKey: 'd_pid_max',
  ),
  SysctlParam(
    key: 'kernel.panic',
    group: SysctlGroup.kernel,
    value: '10',
    descKey: 'd_panic',
  ),
  SysctlParam(
    key: 'kernel.panic_on_oops',
    group: SysctlGroup.kernel,
    value: '1',
    descKey: 'd_panic_on_oops',
  ),
  SysctlParam(
    key: 'net.ipv4.conf.all.rp_filter',
    group: SysctlGroup.security,
    value: '1',
    descKey: 'd_rp_filter',
  ),
  SysctlParam(
    key: 'net.ipv4.conf.all.accept_redirects',
    group: SysctlGroup.security,
    value: '0',
    descKey: 'd_accept_redirects',
  ),
  SysctlParam(
    key: 'net.ipv4.conf.all.send_redirects',
    group: SysctlGroup.security,
    value: '0',
    descKey: 'd_send_redirects',
  ),
  SysctlParam(
    key: 'net.ipv4.conf.default.accept_source_route',
    group: SysctlGroup.security,
    value: '0',
    descKey: 'd_accept_source_route',
  ),
  SysctlParam(
    key: 'net.ipv4.icmp_echo_ignore_broadcasts',
    group: SysctlGroup.security,
    value: '1',
    descKey: 'd_icmp_ignore_broadcasts',
  ),
  SysctlParam(
    key: 'net.ipv4.tcp_syncookies',
    group: SysctlGroup.security,
    value: '1',
    descKey: 'd_tcp_syncookies',
  ),
  SysctlParam(
    key: 'kernel.dmesg_restrict',
    group: SysctlGroup.security,
    value: '1',
    descKey: 'd_dmesg_restrict',
  ),
  SysctlParam(
    key: 'kernel.kptr_restrict',
    group: SysctlGroup.security,
    value: '2',
    descKey: 'd_kptr_restrict',
  ),
];

/// 参数键到定义的映射。
final Map<String, SysctlParam> kSysctlParamMap = <String, SysctlParam>{
  for (final p in kSysctlParams) p.key: p,
};

/// 场景预设。
const List<SysctlPreset> kSysctlPresets = <SysctlPreset>[
  SysctlPreset(
    key: 'basic',
    labelKey: 'presetBasic',
    descKey: 'presetBasicDesc',
    params: {
      'fs.file-max': '1048576',
      'net.core.somaxconn': '4096',
      'net.ipv4.tcp_tw_reuse': '1',
      'vm.swappiness': '10',
      'vm.dirty_ratio': '20',
      'vm.dirty_background_ratio': '10',
      'kernel.pid_max': '4194304',
      'kernel.panic': '10',
    },
  ),
  SysctlPreset(
    key: 'web',
    labelKey: 'presetWeb',
    descKey: 'presetWebDesc',
    params: {
      'net.core.somaxconn': '8192',
      'net.core.netdev_max_backlog': '16384',
      'net.ipv4.tcp_max_syn_backlog': '8192',
      'net.ipv4.ip_local_port_range': '1024 65000',
      'net.ipv4.tcp_tw_reuse': '1',
      'net.ipv4.tcp_fin_timeout': '30',
      'net.ipv4.tcp_keepalive_time': '600',
      'net.core.rmem_max': '16777216',
      'net.core.wmem_max': '16777216',
      'net.ipv4.tcp_rmem': '4096 87380 16777216',
      'net.ipv4.tcp_wmem': '4096 65536 16777216',
      'fs.file-max': '1048576',
    },
  ),
  SysctlPreset(
    key: 'db',
    labelKey: 'presetDb',
    descKey: 'presetDbDesc',
    params: {
      'vm.swappiness': '1',
      'vm.overcommit_memory': '1',
      'vm.max_map_count': '262144',
      'vm.dirty_ratio': '20',
      'vm.dirty_background_ratio': '10',
      'net.core.somaxconn': '8192',
      'net.ipv4.tcp_tw_reuse': '1',
      'fs.file-max': '1048576',
    },
  ),
  SysctlPreset(
    key: 'k8s',
    labelKey: 'presetK8s',
    descKey: 'presetK8sDesc',
    params: {
      'net.ipv4.ip_forward': '1',
      'net.bridge.bridge-nf-call-iptables': '1',
      'vm.max_map_count': '262144',
      'net.core.somaxconn': '4096',
      'vm.swappiness': '10',
      'net.core.netdev_max_backlog': '16384',
    },
  ),
  SysctlPreset(
    key: 'security',
    labelKey: 'presetSecurity',
    descKey: 'presetSecurityDesc',
    params: {
      'net.ipv4.conf.all.rp_filter': '1',
      'net.ipv4.conf.all.accept_redirects': '0',
      'net.ipv4.conf.all.send_redirects': '0',
      'net.ipv4.conf.default.accept_source_route': '0',
      'net.ipv4.icmp_echo_ignore_broadcasts': '1',
      'net.ipv4.tcp_syncookies': '1',
      'kernel.dmesg_restrict': '1',
    },
  ),
];

/// 追加预设建议值（不取消已有选择）。
Map<String, String> applySysctlPreset(
  Map<String, String> selected,
  SysctlPreset preset,
) => <String, String>{...selected, ...preset.params};

/// 校验单个参数值；返回错误信息，合法返回 null。
({String code, List<Object> args})? validateSysctlValue(
  String key,
  String value,
) {
  final v = value.trim();
  if (v.isEmpty) return (code: 'errEmpty', args: [key]);
  if (value.contains('\n') || value.contains('\r')) {
    return (code: 'errNewline', args: [key]);
  }
  if (key == 'net.ipv4.ip_local_port_range') {
    final parts = v.split(RegExp(r'\s+'));
    if (parts.length != 2 ||
        !parts.every((x) => RegExp(r'^\d+$').hasMatch(x))) {
      return (code: 'errPortFormat', args: const []);
    }
    final a = int.parse(parts[0]);
    final b = int.parse(parts[1]);
    if (a < 1 || b > 65535 || a >= b) {
      return (code: 'errPortRange', args: const []);
    }
  }
  return null;
}

/// 生成 sysctl.d 配置内容。
String buildSysctlConfig(
  Map<String, String> selected,
  String Function(String) t,
) {
  final keys = selected.keys.where(kSysctlParamMap.containsKey).toList();
  final lines = <String>[
    '# /etc/sysctl.d/99-tuning.conf',
    '# 生效: sysctl --system',
  ];
  if (keys.isEmpty) {
    lines.add('# 尚未选择任何参数');
    return lines.join('\n');
  }
  for (final group in kSysctlGroups) {
    final groupKeys =
        keys.where((k) => kSysctlParamMap[k]!.group == group).toList()..sort();
    if (groupKeys.isEmpty) continue;
    lines.add('');
    lines.add('# ${t(kSysctlGroupKeys[group]!)}');
    for (final k in groupKeys) {
      lines.add('$k = ${selected[k]!.trim()}');
    }
  }
  return lines.join('\n');
}

/// 生成 sysctl -w 命令。
String buildSysctlCommand(Map<String, String> selected) {
  final keys = selected.keys.where(kSysctlParamMap.containsKey).toList()
    ..sort();
  if (keys.isEmpty) return 'sysctl -w';
  final args = keys
      .map((k) => '$k=${_jsString(selected[k]!.trim())}')
      .join(' ');
  return 'sysctl -w $args';
}

String _jsString(String value) {
  final escaped = value.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
  return '"$escaped"';
}

/// 收集全部校验错误。
List<({String code, List<Object> args})> validateSysctlSelection(
  Map<String, String> selected,
) {
  final errors = <({String code, List<Object> args})>[];
  final keys = selected.keys.where(kSysctlParamMap.containsKey).toList()
    ..sort();
  for (final k in keys) {
    final err = validateSysctlValue(k, selected[k]!);
    if (err != null) errors.add(err);
  }
  return errors;
}
