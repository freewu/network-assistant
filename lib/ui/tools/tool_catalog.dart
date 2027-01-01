import '../../l10n/app_language.dart';
import 'bandwidth/defined.dart';
import 'bdp/defined.dart';
import 'cidr_overlap/defined.dart';
import 'dhcp_pool/defined.dart';
import 'dns_lookup/defined.dart';
import 'dns_servers/defined.dart';
import 'ip_calc/defined.dart';
import 'ip_geo/defined.dart';
import 'ip_check/defined.dart';
import 'ip_protocol/defined.dart';
import 'ip_sort/defined.dart';
import 'ipv6_tool/defined.dart';
import 'mac_tool/defined.dart';
import 'mac_vendor/defined.dart';
import 'net_diag/defined.dart';
import 'mask_tool/defined.dart';
import 'route_priority/defined.dart';
import 'route_sum/defined.dart';
import 'subnet_sheet/defined.dart';
import 'subnet_split/defined.dart';
import 'mask_binary/defined.dart';
import 'mask_numberline/defined.dart';
import 'subnet_bits/defined.dart';
import 'wildcard_mask/defined.dart';
import 'cidr_visualizer/defined.dart';
import 'route_draw/defined.dart';
import 'vlan_visualizer/defined.dart';
import 'port_duplex/defined.dart';
import 'as_check/defined.dart';
import 'acl_tool/defined.dart';
import 'dns_record_check/defined.dart';
import 'ipam/defined.dart';
import 'mtu_fragment/defined.dart';
import 'packet_header/defined.dart';
import 'tool_info.dart';
import 'vlan_check/defined.dart';
import 'vlan_planner/defined.dart';
import 'vlsm/defined.dart';
import 'whois/defined.dart';
import 'chmod/defined.dart';
import 'umask_calc/defined.dart';
import 'disk_watermark/defined.dart';
import 'fstab_gen/defined.dart';
import 'sysctl_gen/defined.dart';
import 'systemd_gen/defined.dart';
import 'config_generator/defined.dart';
import 'dmesg_filter/defined.dart';
import 'lvm_calc/defined.dart';
import 'nvr_calc/defined.dart';
import 'quota_planner/defined.dart';
import 'raid_calc/defined.dart';
import 'lsblk_parser/defined.dart';
import 'sshd_gen/defined.dart';
import 'nginx_config/defined.dart';
import 'htpasswd_generator/defined.dart';
import 'tc_rules/defined.dart';
import 'iptables_rules/defined.dart';
import 'ssh_key_gen/defined.dart';
import 'backup_window_calc/defined.dart';
import 'disk_iops_calc/defined.dart';
import 'log_capacity_calc/defined.dart';
import 'k8s_resource_calc/defined.dart';
import 'fail2ban_generator/defined.dart';
import 'firewall_generator/defined.dart';
import 'sudoers_generator/defined.dart';
import 'docker_daemon_json_generator/defined.dart';
import 'auditd_rules_generator/defined.dart';
import 'tls_security_config_generator/defined.dart';
import 'netplan_static_ip_generator/defined.dart';
import 'bond_bridge_vlan_generator/defined.dart';
import 'prometheus_storage_calc/defined.dart';
import 'server_concurrency_calc/defined.dart';
import 'port_planning/defined.dart';
import 'ss_netstat_parser/defined.dart';
import 'swap_ulimit_planner/defined.dart';

/// 全部工具，顺序即工具页里的展示顺序。
///
/// 新增工具：在自己的目录里建 `defined.dart` + `<tool>_lang.dart` + 页面，
/// 再在这里追加一行（带 tab 的工具还要在 `tool_tabs.dart` 里登记默认 tab）。
final List<ToolInfo> kTools = <ToolInfo>[
  ipCalcTool,
  subnetSplitTool,
  vlsmTool,
  subnetSheetTool,
  maskTool,
  cidrOverlapTool,
  dhcpPoolTool,
  ipv6Tool,
  ipCheckTool,
  ipSortTool,
  ipProtocolTool,
  routeSumTool,
  routePriorityTool,
  vlanPlannerTool,
  vlanCheckTool,
  macTool,
  macVendorTool,
  bandwidthTool,
  bdpTool,
  ipGeoTool,
  dnsLookupTool,
  dnsServersTool,
  whoisTool,
  netDiagTool,
  maskBinaryTool,
  maskNumberlineTool,
  subnetBitsTool,
  wildcardMaskTool,
  cidrVisualizerTool,
  routeDrawTool,
  vlanVisualizerTool,
  portDuplexTool,
  asCheckTool,
  aclToolInfo,
  dnsRecordCheckTool,
  ipamTool,
  mtuFragmentTool,
  packetHeaderTool,
  chmodTool,
  umaskCalcTool,
  diskWatermarkTool,
  fstabGenTool,
  sysctlGenTool,
  systemdGenTool,
  configGeneratorTool,
  dmesgFilterTool,
  lvmCalcTool,
  nvrCalcTool,
  quotaPlannerTool,
  raidCalcTool,
  lsblkParserTool,
  sshdGenTool,
  nginxConfigTool,
  htpasswdGeneratorTool,
  tcRulesTool,
  iptablesRulesTool,
  sshKeyGenTool,
  backupWindowCalcTool,
  diskIopsCalcTool,
  logCapacityCalcTool,
  k8sResourceCalcTool,
  fail2banGeneratorTool,
  firewallGeneratorTool,
  sudoersGeneratorTool,
  prometheusStorageCalcTool,
  serverConcurrencyCalcTool,
  ssNetstatParserTool,
  portPlanningTool,
  swapUlimitPlannerTool,
  dockerDaemonJsonGeneratorTool,
  auditdRulesGeneratorTool,
  tlsSecurityConfigGeneratorTool,
  netplanStaticIpGeneratorTool,
  bondBridgeVlanGeneratorTool,
];

/// 按 id 找工具，找不到返回 null（深链参数可能已失效）。
ToolInfo? toolById(String id) {
  for (final tool in kTools) {
    if (tool.id == id) return tool;
  }
  return null;
}

/// 当前语言下可展示的工具。
List<ToolInfo> get visibleTools =>
    kTools.where((tool) => tool.isAvailable).toList(growable: false);

/// 深链 `?tool=<id>` 是否指向一个当前语言下可用的工具。
bool isKnownTool(String id) => visibleTools.any((tool) => tool.id == id);

/// 工具里是否只提供一个语言版本（用于测试与文档）。
Set<AppLanguage> get toolLanguages => {
  for (final tool in kTools) ...tool.lang.keys,
};
