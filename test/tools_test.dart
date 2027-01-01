import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:network_assistant/core/ipv4.dart';
import 'package:network_assistant/l10n/app_language.dart';
import 'package:network_assistant/ui/tools/bandwidth/bandwidth.dart';
import 'package:network_assistant/ui/tools/bandwidth/bandwidth_strings.dart';
import 'package:network_assistant/ui/tools/bdp/bdp.dart';
import 'package:network_assistant/ui/tools/bdp/bdp_strings.dart';
import 'package:network_assistant/ui/tools/cidr_overlap/cidr_overlap.dart';
import 'package:network_assistant/ui/tools/cidr_overlap/cidr_overlap_strings.dart';
import 'package:network_assistant/ui/tools/dhcp_pool/dhcp_config.dart';
import 'package:network_assistant/ui/tools/dhcp_pool/dhcp_pool.dart';
import 'package:network_assistant/ui/tools/dhcp_pool/dhcp_pool_strings.dart';
import 'package:network_assistant/ui/tools/dns_lookup/dns_lookup.dart';
import 'package:network_assistant/ui/tools/dns_lookup/dns_lookup_strings.dart';
import 'package:network_assistant/ui/tools/dns_servers/dns_servers.dart';
import 'package:network_assistant/ui/tools/dns_servers/dns_servers_strings.dart';
import 'package:network_assistant/ui/tools/ip_calc/ip_calc_strings.dart';
import 'package:network_assistant/ui/tools/ip_check/ip_check.dart';
import 'package:network_assistant/ui/tools/ip_check/ip_check_strings.dart';
import 'package:network_assistant/ui/tools/ip_geo/ip_geo.dart';
import 'package:network_assistant/ui/tools/ip_geo/ip_geo_strings.dart';
import 'package:network_assistant/ui/tools/ip_protocol/ip_protocol.dart';
import 'package:network_assistant/ui/tools/ip_protocol/ip_protocol_strings.dart';
import 'package:network_assistant/ui/tools/ip_sort/ip_sort.dart';
import 'package:network_assistant/ui/tools/ip_sort/ip_sort_strings.dart';
import 'package:network_assistant/ui/tools/ipv6_tool/ipv6_tool.dart';
import 'package:network_assistant/ui/tools/ipv6_tool/ipv6_tool_strings.dart';
import 'package:network_assistant/ui/tools/mac_tool/mac_tool.dart';
import 'package:network_assistant/ui/tools/mac_tool/mac_tool_strings.dart';
import 'package:network_assistant/ui/tools/mac_vendor/mac_vendor.dart';
import 'package:network_assistant/ui/tools/mac_vendor/mac_vendor_strings.dart';
import 'package:network_assistant/ui/tools/mask_tool/mask_tool.dart';
import 'package:network_assistant/ui/tools/mask_tool/mask_tool_strings.dart';
import 'package:network_assistant/ui/tools/net_diag/net_diag.dart';
import 'package:network_assistant/ui/tools/net_diag/net_diag_strings.dart';
import 'package:network_assistant/ui/tools/route_priority/route_priority.dart';
import 'package:network_assistant/ui/tools/route_priority/route_priority_strings.dart';
import 'package:network_assistant/ui/tools/route_sum/route_sum.dart';
import 'package:network_assistant/ui/tools/route_sum/route_sum_strings.dart';
import 'package:network_assistant/ui/tools/subnet_sheet/subnet_sheet.dart';
import 'package:network_assistant/ui/tools/subnet_sheet/subnet_sheet_strings.dart';
import 'package:network_assistant/ui/tools/subnet_split/subnet_split.dart';
import 'package:network_assistant/ui/tools/subnet_split/subnet_split_strings.dart';
import 'package:network_assistant/ui/tools/mask_binary/mask_binary_strings.dart';
import 'package:network_assistant/ui/tools/mask_numberline/mask_numberline_strings.dart';
import 'package:network_assistant/ui/tools/subnet_bits/subnet_bits_strings.dart';
import 'package:network_assistant/ui/tools/wildcard_mask/wildcard_mask_strings.dart';
import 'package:network_assistant/ui/tools/cidr_visualizer/cidr_visualizer_strings.dart';
import 'package:network_assistant/ui/tools/route_draw/route_draw_strings.dart';
import 'package:network_assistant/ui/tools/vlan_visualizer/vlan_visualizer_strings.dart';
import 'package:network_assistant/ui/tools/port_duplex/port_duplex_strings.dart';
import 'package:network_assistant/ui/tools/as_check/as_check_strings.dart';
import 'package:network_assistant/ui/tools/acl_tool/acl_tool_strings.dart';
import 'package:network_assistant/ui/tools/dns_record_check/dns_record_check_strings.dart';
import 'package:network_assistant/ui/tools/ipam/ipam_strings.dart';
import 'package:network_assistant/ui/tools/mtu_fragment/mtu_fragment_strings.dart';
import 'package:network_assistant/ui/tools/packet_header/packet_header_strings.dart';
import 'package:network_assistant/ui/tools/chmod/chmod_strings.dart';
import 'package:network_assistant/ui/tools/umask_calc/umask_calc_strings.dart';
import 'package:network_assistant/ui/tools/disk_watermark/disk_watermark_strings.dart';
import 'package:network_assistant/ui/tools/fstab_gen/fstab_gen_strings.dart';
import 'package:network_assistant/ui/tools/sysctl_gen/sysctl_gen_strings.dart';
import 'package:network_assistant/ui/tools/systemd_gen/systemd_gen_strings.dart';
import 'package:network_assistant/ui/tools/config_generator/config_generator_strings.dart';
import 'package:network_assistant/ui/tools/dmesg_filter/dmesg_filter_strings.dart';
import 'package:network_assistant/ui/tools/lvm_calc/lvm_calc_strings.dart';
import 'package:network_assistant/ui/tools/nvr_calc/nvr_calc_strings.dart';
import 'package:network_assistant/ui/tools/quota_planner/quota_planner_strings.dart';
import 'package:network_assistant/ui/tools/raid_calc/raid_calc_strings.dart';
import 'package:network_assistant/ui/tools/lsblk_parser/lsblk_parser_strings.dart';
import 'package:network_assistant/ui/tools/sshd_gen/sshd_gen_strings.dart';
import 'package:network_assistant/ui/tools/nginx_config/nginx_config_strings.dart';
import 'package:network_assistant/ui/tools/htpasswd_generator/htpasswd_generator.dart';
import 'package:network_assistant/ui/tools/htpasswd_generator/htpasswd_generator_strings.dart';
import 'package:network_assistant/ui/tools/tc_rules/tc_rules_strings.dart';
import 'package:network_assistant/ui/tools/iptables_rules/iptables_rules.dart';
import 'package:network_assistant/ui/tools/iptables_rules/iptables_rules_strings.dart';
import 'package:network_assistant/ui/tools/ssh_key_gen/ssh_key_gen.dart';
import 'package:network_assistant/ui/tools/ssh_key_gen/ssh_key_gen_strings.dart';
import 'package:network_assistant/ui/tools/backup_window_calc/backup_window_calc_strings.dart';
import 'package:network_assistant/ui/tools/disk_iops_calc/disk_iops_calc_strings.dart';
import 'package:network_assistant/ui/tools/fail2ban_generator/fail2ban_generator_strings.dart';
import 'package:network_assistant/ui/tools/firewall_generator/firewall_generator_strings.dart';
import 'package:network_assistant/ui/tools/k8s_resource_calc/k8s_resource_calc_strings.dart';
import 'package:network_assistant/ui/tools/log_capacity_calc/log_capacity_calc_strings.dart';
import 'package:network_assistant/ui/tools/sudoers_generator/sudoers_generator_strings.dart';
import 'package:network_assistant/ui/tools/prometheus_storage_calc/prometheus_storage_calc_strings.dart';
import 'package:network_assistant/ui/tools/server_concurrency_calc/server_concurrency_calc_strings.dart';
import 'package:network_assistant/ui/tools/port_planning/port_planning_strings.dart';
import 'package:network_assistant/ui/tools/ss_netstat_parser/ss_netstat_parser_strings.dart';
import 'package:network_assistant/ui/tools/swap_ulimit_planner/swap_ulimit_planner_strings.dart';
import 'package:network_assistant/ui/tools/docker_daemon_json_generator/docker_daemon_json_generator_strings.dart';
import 'package:network_assistant/ui/tools/auditd_rules_generator/auditd_rules_generator_strings.dart';
import 'package:network_assistant/ui/tools/tls_security_config_generator/tls_security_config_generator_strings.dart';
import 'package:network_assistant/ui/tools/netplan_static_ip_generator/netplan_static_ip_generator_strings.dart';
import 'package:network_assistant/ui/tools/bond_bridge_vlan_generator/bond_bridge_vlan_generator_strings.dart';
import 'package:network_assistant/ui/tools/backup_window_calc/backup_window_calc.dart'
    as backup_calc;
import 'package:network_assistant/ui/tools/disk_iops_calc/disk_iops_calc.dart'
    as iops_calc;
import 'package:network_assistant/ui/tools/fail2ban_generator/fail2ban_generator.dart'
    as f2b;
import 'package:network_assistant/ui/tools/firewall_generator/firewall_generator.dart'
    as fw;
import 'package:network_assistant/ui/tools/k8s_resource_calc/k8s_resource_calc.dart'
    as k8s_calc;
import 'package:network_assistant/ui/tools/log_capacity_calc/log_capacity_calc.dart'
    as log_calc;
import 'package:network_assistant/ui/tools/sudoers_generator/sudoers_generator.dart'
    as sudo_calc;
import 'package:network_assistant/ui/tools/tool_catalog.dart';
import 'package:network_assistant/ui/tools/tool_category.dart';
import 'package:network_assistant/ui/tools/tool_tabs.dart';
import 'package:network_assistant/ui/tools/vlan_check/vlan_check.dart';
import 'package:network_assistant/ui/tools/vlan_check/vlan_check_strings.dart';
import 'package:network_assistant/ui/tools/vlan_planner/vlan_planner.dart';
import 'package:network_assistant/ui/tools/vlan_planner/vlan_planner_strings.dart';
import 'package:network_assistant/ui/tools/vlsm/vlsm.dart';
import 'package:network_assistant/ui/tools/vlsm/vlsm_strings.dart';
import 'package:network_assistant/ui/tools/whois/whois.dart';
import 'package:network_assistant/ui/tools/whois/whois_strings.dart';
import 'package:network_assistant/ui/tools/widgets/tool_localization.dart';

/// 所有工具的文案包，供完整性测试遍历。
final Map<String, ToolStrings> _packs = <String, ToolStrings>{
  'bandwidth': kBandwidthStrings,
  'bdp': kBdpStrings,
  'cidr_overlap': kCidrOverlapStrings,
  'dhcp_pool': kDhcpPoolStrings,
  'dns_lookup': kDnsLookupStrings,
  'dns_servers': kDnsServersStrings,
  'ip_calc': kIpCalcStrings,
  'ip_check': kIpCheckStrings,
  'ip_geo': kIpGeoStrings,
  'ip_protocol': kIpProtocolStrings,
  'ip_sort': kIpSortStrings,
  'ipv6_tool': kIpv6ToolStrings,
  'mac_tool': kMacToolStrings,
  'mac_vendor': kMacVendorStrings,
  'mask_tool': kMaskToolStrings,
  'net_diag': kNetDiagStrings,
  'route_priority': kRoutePriorityStrings,
  'route_sum': kRouteSumStrings,
  'subnet_sheet': kSubnetSheetStrings,
  'subnet_split': kSubnetSplitStrings,
  'vlan_check': kVlanCheckStrings,
  'vlan_planner': kVlanPlannerStrings,
  'vlsm': kVlsmStrings,
  'whois': kWhoisStrings,
  'mask_binary': kMaskBinaryStrings,
  'mask_numberline': kMaskNumberlineStrings,
  'subnet_bits': kSubnetBitsStrings,
  'wildcard_mask': kWildcardMaskStrings,
  'cidr_visualizer': kCidrVisualizerStrings,
  'route_draw': kRouteDrawStrings,
  'vlan_visualizer': kVlanVisualizerStrings,
  'port_duplex': kPortDuplexStrings,
  'as_check': kAsCheckStrings,
  'acl_tool': kAclToolStrings,
  'dns_record_check': kDnsRecordCheckStrings,
  'ipam': kIpamStrings,
  'mtu_fragment': kMtuFragmentStrings,
  'packet_header': kPacketHeaderStrings,
  'chmod': kChmodStrings,
  'umask_calc': kUmaskCalcStrings,
  'disk_watermark': kDiskWatermarkStrings,
  'fstab_gen': kFstabGenStrings,
  'sysctl_gen': kSysctlGenStrings,
  'systemd_gen': kSystemdGenStrings,
  'config_generator': kConfigGeneratorStrings,
  'dmesg_filter': kDmesgFilterStrings,
  'lvm_calc': kLvmCalcStrings,
  'nvr_calc': kNvrCalcStrings,
  'quota_planner': kQuotaPlannerStrings,
  'raid_calc': kRaidCalcStrings,
  'lsblk_parser': kLsblkParserStrings,
  'sshd_gen': kSshdGenStrings,
  'nginx_config': kNginxConfigStrings,
  'htpasswd_generator': kHtpasswdGeneratorStrings,
  'tc_rules': kTcRulesStrings,
  'iptables_rules': kIptablesRulesStrings,
  'ssh_key_gen': kSshKeyGenStrings,
  'backup_window_calc': kBackupWindowCalcStrings,
  'disk_iops_calc': kDiskIopsCalcStrings,
  'fail2ban_generator': kFail2banGeneratorStrings,
  'firewall_generator': kFirewallGeneratorStrings,
  'k8s_resource_calc': kK8sResourceCalcStrings,
  'log_capacity_calc': kLogCapacityCalcStrings,
  'sudoers_generator': kSudoersGeneratorStrings,
  'prometheus_storage_calc': kPrometheusStorageCalcStrings,
  'server_concurrency_calc': kServerConcurrencyCalcStrings,
  'ss_netstat_parser': kSsNetstatParserStrings,
  'port_planning': kPortPlanningStrings,
  'swap_ulimit_planner': kSwapUlimitPlannerStrings,
  'docker_daemon_json_generator': kDockerDaemonJsonGeneratorStrings,
  'auditd_rules_generator': kAuditdRulesGeneratorStrings,
  'tls_security_config_generator': kTlsSecurityConfigGeneratorStrings,
  'netplan_static_ip_generator': kNetplanStaticIpGeneratorStrings,
  'bond_bridge_vlan_generator': kNetBondBridgeVlanGeneratorStrings,
};

void main() {
  group('工具目录', () {
    test('id 唯一', () {
      final ids = kTools.map((tool) => tool.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('每个工具都有五种语言的名字与图标', () {
      for (final tool in kTools) {
        for (final language in AppLanguage.values) {
          final text = tool.lang[language];
          expect(text, isNotNull, reason: '${tool.id} 缺 ${language.code}');
          expect(text!.name, isNotEmpty);
          expect(text.tagline, isNotEmpty);
        }
      }
    });

    test('每个分类都有五种语言名称且至少有一个工具', () {
      for (final category in ToolCategory.values) {
        for (final language in AppLanguage.values) {
          final name = kToolCategoryNames[language]?[category];
          expect(
            name,
            isNotNull,
            reason: '${category.name} 缺 ${language.code}',
          );
          expect(name, isNotEmpty);
        }
      }
      for (final tool in kTools) {
        expect(
          ToolCategory.values,
          contains(tool.category),
          reason: '${tool.id} 分类不合法',
        );
      }
      expect(
        kTools.map((tool) => tool.category).toSet(),
        ToolCategory.values.toSet(),
      );
    });

    test('带 tab 的工具数量与登记表一致', () {
      for (final id in kToolTabCounts.keys) {
        expect(toolById(id), isNotNull, reason: id);
      }
      expect(
        kToolTabs.map((tab) => tab.toolId).toSet(),
        kToolTabCounts.keys.toSet(),
      );
      for (final tab in kToolTabs) {
        expect(tab.labels().length, kToolTabCounts[tab.toolId]);
      }
    });
  });

  group('工具文案', () {
    test('繁中与英文的键和简中一致', () {
      for (final entry in _packs.entries) {
        final zhHans = entry.value[AppLanguage.zhHans]!;
        for (final language in [AppLanguage.zhHant, AppLanguage.en]) {
          final pack = entry.value[language];
          expect(pack, isNotNull, reason: '${entry.key} 缺 ${language.code}');
          for (final key in zhHans.keys) {
            expect(
              pack!.containsKey(key),
              isTrue,
              reason: '${entry.key} / ${language.code} 缺 $key',
            );
            expect(pack[key], isNotEmpty);
          }
        }
      }
    });

    test('取不到当前语言时回落简中', () {
      expect(toolStrF(_packs['vlsm']!, 'summary', [2, 30]), contains('2'));
    });
  });

  group('子网切分与速查', () {
    test('按新前缀切分', () {
      final result = splitSubnet('10.0.0.0/24', '26');
      expect(result, isNotNull);
      expect(result!.count, 4);
      expect(result.subnets.length, 4);
      expect(result.subnets.first.label, '10.0.0.0/26');
      expect(result.subnets.last.label, '10.0.0.192/26');
    });

    test('新前缀比原前缀小时返回空', () {
      expect(splitSubnet('10.0.0.0/24', '20'), isNull);
      expect(splitSubnet('10.0.0.0/24', '33'), isNull);
    });

    test('速查表覆盖所有前缀', () {
      final rows = subnetSheet(24);
      expect(rows, isNotEmpty);
      expect(rows.length, 33);
      expect(rows.first.prefix, 0);
      expect(rows.last.prefix, 32);
      expect(rows.first.usable, totalAddresses(0) - 2);
    });
  });

  group('VLSM', () {
    test('按主机数从大到小分配', () {
      final result = planVlsm(
        baseText: '10.0.0.0/22',
        requirements: '办公区 200\n研发 100\n会议室 50\n服务器 20',
      )!;
      expect(result.entries.length, 4);
      expect(result.entries.first.name, '办公区');
      expect(result.entries.first.subnet.prefix, 24);
      expect(result.entries[1].subnet.prefix, 25);
      expect(result.overflow, isEmpty);
      // 各段互不重叠
      for (var i = 0; i < result.entries.length; i++) {
        for (var j = i + 1; j < result.entries.length; j++) {
          expect(
            result.entries[i].subnet.overlaps(result.entries[j].subnet),
            isFalse,
          );
        }
      }
    });

    test('装不下的需求进 overflow', () {
      final result = planVlsm(
        baseText: '192.168.0.0/24',
        requirements: 'A 300',
      )!;
      expect(result.entries, isEmpty);
      expect(result.overflow, isNotEmpty);
    });

    test('无法识别的行', () {
      final result = planVlsm(
        baseText: '192.168.0.0/24',
        requirements: '坏行 abc\nB 10',
      )!;
      expect(result.invalid.length, 1);
      expect(result.entries.length, 1);
    });
  });

  group('DHCP 地址池', () {
    test('扣掉网关与静态占用', () {
      final plan = planDhcp(
        subnetText: '192.168.10.0/24',
        gatewayText: '',
        reservedText: '192.168.10.10\n192.168.10.20-192.168.10.30',
      )!;
      expect(plan.poolStart, greaterThan(0));
      expect(plan.excludedForConfig.length, 3);
      expect(plan.assignableCount, 254 - 1 - 1 - 11);
      expect(plan.freeRanges.first.text, startsWith('192.168.10.2'));
    });

    test('/30 以下没有可用主机', () {
      expect(
        planDhcp(subnetText: '10.0.0.0/31', gatewayText: '', reservedText: ''),
        isNull,
      );
    });

    test('配置模板包含关键行', () {
      final plan = planDhcp(
        subnetText: '10.0.0.0/24',
        gatewayText: '10.0.0.254',
        reservedText: '10.0.0.1-10.0.0.10',
      )!;
      final huawei = huaweiDhcpConfig(
        plan,
        poolName: 'OFFICE',
        dns: ['223.5.5.5'],
      );
      expect(huawei, contains('ip pool OFFICE'));
      expect(huawei, contains('gateway-list 10.0.0.254'));
      expect(huawei, contains('network 10.0.0.0 mask 255.255.255.0'));
      expect(huawei, contains('dns-list 223.5.5.5'));
      expect(huawei, contains('excluded-ip-address'));

      final cisco = ciscoDhcpConfig(
        plan,
        poolName: 'OFFICE',
        dns: ['223.5.5.5'],
      );
      expect(cisco, contains('ip dhcp excluded-address 10.0.0.1 10.0.0.10'));
      expect(cisco, contains('default-router 10.0.0.254'));
      expect(cisco, contains('lease 0 8'));
    });
  });

  group('网段重叠检测', () {
    test('分组并找出所有重叠对', () {
      final report = buildOverlapReport(
        '10.0.0.0/24\n10.0.0.128/25\n10.1.0.0/24\n10.0.0.0/24',
      );
      expect(report.entries.length, 3, reason: '重复项被去掉');
      expect(report.pairs.length, 1);
      expect(report.groups.length, 1);
      expect(report.groups.first.length, 2);
      expect(report.hasOverlap, isTrue);
    });

    test('无重叠', () {
      final report = buildOverlapReport('10.0.0.0/24\n10.0.1.0/24');
      expect(report.hasOverlap, isFalse);
      expect(report.pairs, isEmpty);
    });

    test('关系判断与非法行', () {
      final report = buildOverlapReport('10.0.0.0/16\n10.0.0.0/24\nbad');
      expect(report.invalid.length, 1);
      final relation = overlapRelation(
        report.entries.first,
        report.entries.last,
      );
      expect(relation, 'contains');
      expect(overlapReportAsText(report), contains('Group 1'));
    });
  });

  group('IP 排序去重', () {
    test('按数值排序并去重', () {
      final result = sortIpLines('192.168.1.10\n10.0.0.2\n9.0.0.1\n10.0.0.2');
      expect(result.sorted.map((entry) => entry.label).toList(), [
        '9.0.0.1/32',
        '10.0.0.2/32',
        '192.168.1.10/32',
      ]);
      expect(result.duplicates, 1);
      expect(result.invalid, isEmpty);
    });

    test('IPv6 排在 IPv4 之后', () {
      final result = sortIpLines('2001:db8::1\n10.0.0.1');
      expect(result.sorted.first.isV6, isFalse);
      expect(result.sorted.last.isV6, isTrue);
    });

    test('非法行单独列出', () {
      final result = sortIpLines('10.0.0.1\n# 注释\nbad');
      expect(result.sorted.length, 1);
      expect(result.invalid, ['bad']);
    });
  });

  group('IP 属性判断', () {
    test('公网 / 私网', () {
      expect(isPublicIpv4(parseIpv4('8.8.8.8')!), isTrue);
      expect(isPublicIpv4(parseIpv4('192.168.1.1')!), isFalse);
      expect(isPublicIpv4(parseIpv4('10.1.2.3')!), isFalse);
      expect(isPublicIpv4(parseIpv4('172.16.0.1')!), isFalse);
      expect(ipv4RangeIdsOf(parseIpv4('127.0.0.1')!), contains('loopback'));
    });
  });

  group('IPv6 工具', () {
    test('网段与可用范围', () {
      final summary = Ipv6Summary.fromText('2001:db8::1', '64')!;
      expect(summary.compressed, '2001:db8::1');
      expect(summary.networkCompressed, '2001:db8::');
      expect(summary.firstUsable, '2001:db8::1');
      expect(summary.lastUsable, '2001:db8::ffff:ffff:ffff:ffff');
      expect(summary.totalText, '18446744073709551616');
      expect(summary.interfaceId, '0000:0000:0000:0001');
      expect(summary.kind.id, 'documentation');
    });

    test('前缀越界返回 null', () {
      expect(Ipv6Summary.fromText('2001:db8::1', '129'), isNull);
      expect(Ipv6Summary.fromText('bad', '64'), isNull);
    });
  });

  group('路由', () {
    test('汇总相邻网段', () {
      final result = summarizeRoutes('10.0.0.0/25\n10.0.0.128/25');
      expect(result.summary!.label, '10.0.0.0/24');
      expect(result.exact, isTrue);
    });

    test('优先级排序', () {
      final huawei = routeDistancesFor(RouteVendor.huawei);
      expect(huawei.first.id, 'direct');
      expect(huawei.first.huawei, 0);
      final cisco = routeDistancesFor(RouteVendor.cisco);
      expect(cisco.first.id, 'direct');
      expect(cisco.first.cisco, 0);
      // 华为没有 EIGRP 条目
      expect(
        cisco.any((row) => row.id == 'eigrp' && row.cisco != null),
        isTrue,
      );
      expect(
        huawei.any((row) => row.id == 'eigrp' && row.huawei != null),
        isFalse,
      );
    });
  });

  group('VLAN', () {
    test('规划结果不重叠且够用', () {
      final plan = planVlans(
        baseText: '10.0.0.0/16',
        startVlan: 10,
        vlanCount: 3,
        hostsPerVlan: 100,
      );
      expect(plan, isNotNull);
      expect(plan!.entries.length, 3);
      expect(plan.entries.first.vlanId, 10);
      expect(plan.entries.first.subnet.prefix, 25);
      for (var i = 0; i < plan.entries.length; i++) {
        for (var j = i + 1; j < plan.entries.length; j++) {
          expect(
            plan.entries[i].subnet.overlaps(plan.entries[j].subnet),
            isFalse,
          );
        }
      }
      expect(prefixForHosts(100), 25);
    });

    test('VLAN ID 校验', () {
      expect(checkVlan('0')?.kind, 'zero');
      expect(checkVlan('1')?.kind, 'default');
      expect(checkVlan('2')?.kind, 'normal');
      expect(checkVlan('1002')?.kind, 'legacy');
      expect(checkVlan('4095')?.kind, 'reserved');
      expect(checkVlan('4094')?.kind, 'extended');
      expect(checkVlan('5000')?.kind, isNot('normal'));
      expect(checkVlan('abc'), isNull);
      expect(checkVlan(''), isNull);
    });
  });

  group('MAC 工具', () {
    test('多种写法互转', () {
      final mac = parseMac('a4:5e:60:12:34:56')!;
      expect(mac.colon.toUpperCase(), 'A4:5E:60:12:34:56');
      expect(mac.hyphen.toUpperCase(), 'A4-5E-60-12-34-56');
      expect(mac.plain.toUpperCase(), 'A45E60123456');
      expect(mac.cisco.toLowerCase(), 'a45e.6012.3456');
      expect(mac.oui.toUpperCase(), 'A4:5E:60');
    });

    test('非法 MAC', () {
      expect(parseMac('a4:5e:60:12:34'), isNull);
      expect(parseMac('zz:5e:60:12:34:56'), isNull);
      expect(parseMac('a45e.6012.345g'), isNull);
    });
  });

  group('掩码与带宽', () {
    test('单条掩码解析', () {
      expect(parseMaskInput('/24')?.prefix, 24);
      expect(parseMaskInput('/24')?.inputKind, 'prefix');
      expect(parseMaskInput('255.255.255.252')?.prefix, 30);
      expect(parseMaskInput('0.0.0.3')?.prefix, 30);
      expect(parseMaskInput('0.0.0.3')?.inputKind, 'wildcard');
      expect(parseMaskInput('abc'), isNull);
    });

    test('批量掩码导出', () {
      final rows = parseMaskBatch('/24\n/26\nabc');
      expect(rows.length, 3);
      expect(rows.where((row) => row.ok).length, 2);
      expect(rows.last.error, isNotNull);
      expect(maskBatchAsText(rows), contains('24'));
    });

    test('速率与传输时间', () {
      expect(
        convertSpeed(100, SpeedUnit.mbps)[SpeedUnit.gbps]!,
        closeTo(0.1, 1e-9),
      );
      final seconds = transferSeconds(
        size: 1000,
        sizeUnit: SizeUnit.mb,
        speed: 100,
        speedUnit: SpeedUnit.mbps,
      );
      expect(seconds, closeTo(80, 1e-6));
      expect(splitDuration(80).hours, 0);
      expect(splitDuration(0).seconds, 0);
    });
  });

  group('带宽时延积', () {
    test('BDP 与所需窗口', () {
      final bdp = BdpResult(bitsPerSecond: 100e6, rttMs: 40);
      expect(bdp.bits, closeTo(4e6, 1));
      expect(bdp.bytes, closeTo(5e5, 1));
      expect(bdp.kib, closeTo(488.28, 0.01));
      expect(bdp.segments, closeTo(342.5, 0.1));
      // 65535 × 2³ = 524280 ≥ 500000
      expect(bdp.windowScale, 3);
    });

    test('窗口缩放位数', () {
      expect(windowScaleBits(60000), 0);
      expect(windowScaleBits(65535), 0);
      expect(windowScaleBits(131070), 1);
      expect(windowScaleBits(1e12), kMaxWindowScale);
    });

    test('给定窗口的吞吐与显示单位', () {
      final bdp = BdpResult(bitsPerSecond: 1e9, rttMs: 50);
      expect(bdp.throughputWithWindow(65536), closeTo(10485760, 1));
      expect(
        BdpResult(bitsPerSecond: 1e9, rttMs: 0).throughputWithWindow(1024),
        double.infinity,
      );
      expect(formatBitRate(94.5e6), '94.5 Mbps');
      expect(formatBitRate(800), '800 bps');
    });
  });

  group('IP 协议号', () {
    test('搜索数字与名称', () {
      expect(searchIpProtocols('6').first.number, 6);
      expect(searchIpProtocols('17').map((p) => p.number), contains(17));
      expect(searchIpProtocols('udp').first.number, 17);
      expect(searchIpProtocols('ospf').first.number, 89);
      expect(searchIpProtocols('zzz'), isEmpty);
      expect(searchIpProtocols('').length, kIpProtocols.length);
    });

    test('按语言给名字', () {
      final tcp = kIpProtocols.firstWhere((p) => p.number == 6);
      expect(tcp.nameFor(AppLanguage.en), 'TCP');
      expect(tcp.nameFor(AppLanguage.zhHans), contains('TCP'));
      expect(tcp.nameFor(AppLanguage.zhHant), contains('TCP'));
    });
  });

  group('IP 归属地', () {
    test('解析 ipwho.is 的应答', () {
      const body = """
      {"ip":"8.8.8.8","success":true,"type":"IPv4","country":"United States",
       "country_code":"US","region":"California","city":"Mountain View",
       "postal":"94043","latitude":37.4,"longitude":-122.1,
       "flag":{"emoji":"\u{1F1FA}\u{1F1F8}"},
       "connection":{"asn":15169,"org":"Google LLC","isp":"Google LLC",
       "domain":"google.com"},
       "timezone":{"id":"America/Los_Angeles","utc":"-07:00"}}
      """;
      final info = IpGeoInfo.parse(body)!;
      expect(info.ip, '8.8.8.8');
      expect(info.type, 'IPv4');
      expect(info.countryLabel, startsWith('United States'));
      expect(info.regionLabel, 'California · Mountain View');
      expect(info.asn, '15169');
      expect(info.isp, 'Google LLC');
      expect(info.timezone, 'America/Los_Angeles');
      expect(info.coordinates, '37.4000, -122.1000');
    });

    test('失败应答返回 null', () {
      expect(
        IpGeoInfo.parse('{"success":false,"message":"invalid IP"}'),
        isNull,
      );
      expect(IpGeoInfo.parse('[]'), isNull);
    });

    test('输入校验与查询地址', () {
      expect(isLookupAddress(''), isTrue);
      expect(isLookupAddress('8.8.8.8'), isTrue);
      expect(isLookupAddress('2001:4860::8888'), isTrue);
      expect(isLookupAddress('not an ip'), isFalse);
      expect(ipGeoUri('').toString(), 'https://ipwho.is/');
      expect(ipGeoUri('1.1.1.1').toString(), 'https://ipwho.is/1.1.1.1');
    });
  });

  group('DNS 查询', () {
    test('解析 DoH 应答', () {
      const body = """
      {"Status":0,"Answer":[
        {"name":"example.com.","type":1,"TTL":3600,"data":"93.184.216.34"},
        {"name":"example.com.","type":28,"TTL":3600,"data":"2606:2800::1"}
      ]}
      """;
      final result = DnsLookupResult.parse(body)!;
      expect(result.isNoError, isTrue);
      expect(result.answers.length, 2);
      expect(result.answers.first.type, 'A');
      expect(result.answers.last.type, 'AAAA');
      expect(result.answers.first.ttl, 3600);
      expect(result.statusKey, isNull);
    });

    test('无法解析时返回 null', () {
      expect(DnsLookupResult.parse('{}'), isNull);
      expect(DnsLookupResult.parse('null'), isNull);
    });

    test('状态码映射到文案键', () {
      const nxdomain = '{"Status":3,"Authority":[]}';
      final result = DnsLookupResult.parse(nxdomain)!;
      expect(result.statusKey, 'statusNxDomain');
      expect(result.answers, isEmpty);
      expect(
        DnsLookupResult.parse('{"Status":2}')!.statusKey,
        'statusServFail',
      );
      expect(DnsLookupResult.parse('{"Status":99}')!.statusKey, 'statusOther');
    });

    test('域名校验与查询地址', () {
      expect(isLookupName('example.com'), isTrue);
      expect(isLookupName('_sip._tcp.example.com'), isTrue);
      expect(isLookupName(''), isFalse);
      expect(isLookupName('has space.com'), isFalse);
      final uri = DohServer.aliDns.uri('example.com', DnsRecordType.mx);
      expect(uri.host, 'dns.alidns.com');
      expect(uri.queryParameters['name'], 'example.com');
      expect(uri.queryParameters['type'], 'MX');
      expect(DohServer.cloudflare.headers['accept'], 'application/dns-json');
    });
  });

  group('WHOIS 查询', () {
    test('域名应答解析注册商与时间', () {
      const body = """
      {"objectClassName":"domain","ldhName":"EXAMPLE.COM","handle":"233679",
       "status":["client transfer prohibited"],
       "events":[{"eventAction":"registration","eventDate":"1995-08-14T04:00:00Z"},
                 {"eventAction":"expiration","eventDate":"2025-08-13T04:00:00Z"}],
       "nameservers":[{"ldhName":"a.iana-servers.net"}],
       "entities":[{"roles":["registrar"],
         "vcardArray":["vcard",[["version",{},"text","4.0"],
                                ["fn",{},"text","RESERVED-Internet Assigned Numbers Authority"]]]}]}
      """;
      final info = WhoisInfo.parse(body)!;
      expect(info.name, 'EXAMPLE.COM');
      expect(info.handle, '233679');
      expect(info.registrar, contains('Internet Assigned'));
      expect(info.status.single, 'client transfer prohibited');
      expect(info.nameservers.single, 'A.IANA-SERVERS.NET');
      expect(info.orderedEvents.length, 2);
      expect(info.orderedEvents.first, ('registration', '1995-08-14'));
      expect(info.orderedEvents.last, ('expiration', '2025-08-13'));
    });

    test('IP 段的地址范围', () {
      const body = """
      {"objectClassName":"ip network","handle":"NET-8-8-8-0-1",
       "name":"LVLT-GOGL-8-8-8","startAddress":"8.8.8.0","endAddress":"8.8.8.255",
       "country":"US","status":["active"]}
      """;
      final info = WhoisInfo.parse(body)!;
      expect(info.ipRange, '8.8.8.0 - 8.8.8.255');
      expect(info.country, 'US');
      expect(info.registrar, isEmpty);
    });

    test('输入判断与 RDAP 地址', () {
      expect(
        rdapRequest('example.com')!.uri.toString(),
        'https://rdap.org/domain/example.com',
      );
      expect(rdapRequest('https://example.com/path')!.kind, WhoisTarget.domain);
      final ip = rdapRequest('8.8.8.8')!;
      expect(ip.kind, WhoisTarget.ip);
      expect(ip.uri.toString(), 'https://rdap.org/ip/8.8.8.8');
      expect(rdapRequest('not a domain'), isNull);
      expect(rdapRequest(''), isNull);
    });
  });

  group('DNS 服务器表', () {
    test('公共 DNS 都有主用地址', () {
      expect(kPublicDns, isNotEmpty);
      for (final server in kPublicDns) {
        expect(server.primary, isNotEmpty);
        expect(parseIpv4(server.primary), isNotNull, reason: server.id);
        if (server.secondary.isNotEmpty) {
          expect(parseIpv4(server.secondary), isNotNull, reason: server.id);
        }
      }
    });

    test('运营商分组都有地址', () {
      expect(kCarrierDns.length, 3);
      for (final group in kCarrierDns) {
        expect(group.servers, isNotEmpty, reason: group.id);
        for (final server in group.servers) {
          expect(parseIpv4(server.primary), isNotNull, reason: server.city);
        }
        for (final language in [
          AppLanguage.zhHans,
          AppLanguage.zhHant,
          AppLanguage.en,
        ]) {
          expect(kDnsServersStrings[language]!.containsKey(group.id), isTrue);
        }
      }
      expect(dnsPairText('1.1.1.1', ''), '1.1.1.1');
      expect(dnsPairText('1.1.1.1', '1.0.0.1'), '1.1.1.1  /  1.0.0.1');
    });
  });

  group('网络诊断', () {
    test('丢包与统计', () {
      final stats = PingStats([1.0, null, 3.0]);
      expect(stats.sent, 3);
      expect(stats.received, 2);
      expect(stats.loss, closeTo(1 / 3, 1e-9));
      expect(stats.min, 1.0);
      expect(stats.max, 3.0);
      expect(stats.avg, 2.0);

      final lost = PingStats([null, null]);
      expect(lost.loss, 1);
      expect(lost.avg, isNull);
      expect(PingStats(const []).loss, 0);
    });

    test('端口列表解析', () {
      expect(parsePortList('22,80,443'), [22, 80, 443]);
      expect(parsePortList('1-4'), [1, 2, 3, 4]);
      expect(parsePortList('80 443,80'), [80, 443]);
      expect(parsePortList('0'), isNull);
      expect(parsePortList('65536'), isNull);
      expect(parsePortList('5-1'), isNull);
      expect(parsePortList('1-1024'), isNull);
      expect(parsePortList('22,a'), isNull);
      expect(parsePortList(''), isNull);
    });

    test('测速地址拼接', () {
      expect(
        speedTestUri(kDefaultSpeedUrl, 1024).toString(),
        'https://speed.cloudflare.com/__down?bytes=1024',
      );
      expect(
        speedTestUri('https://example.com/down?x=1', 10).toString(),
        'https://example.com/down?x=1&bytes=10',
      );
    });
  });

  group('htpasswd 生成', () {
    test('MD5 / APR1 / SHA1 已知向量', () {
      expect(
        base64.encode(md5Bytes(utf8.encode('password'))),
        'X03MO1qnZdYdgyfeuILPmQ==',
      );
      expect(
        apr1Hash('password', 'saltstr'),
        r'$apr1$saltstr$eaFFXp.WAyy3TdCdMgjvx.',
      );
      expect(sha1Base64('password'), 'W6ph5Mm5Pz8GgiULbPgzG37mj9g=');
    });

    test('输出行格式与校验', () {
      expect(
        buildHtpasswdLine(
          'alice',
          'secret',
          const HtpasswdOptions(method: 'plain'),
        ),
        'alice:secret',
      );
      expect(
        buildHtpasswdLine(
          'alice',
          'secret',
          const HtpasswdOptions(method: 'sha1'),
        ),
        'alice:{SHA}5en6G6MezRroT3XKqkdPOmY/BfQ=',
      );
      expect(
        () => buildHtpasswdLine(
          'bad:user',
          'secret',
          const HtpasswdOptions(method: 'plain'),
        ),
        throwsFormatException,
      );
    });
  });

  group('iptables 规则解析', () {
    test('解析常见规则与非法行', () {
      final result = parseIptables('''
# 测试
*filter
-A INPUT -p tcp --dport 22 -j ACCEPT
-A INPUT -s 10.0.0.0/8 -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
-A INPUT -j DROP
COMMIT
bad line here
''');
      expect(result.rules.length, 3);
      expect(result.errors, isNotEmpty);
      expect(result.rules[0].table, 'filter');
      expect(result.rules[0].chain, 'INPUT');
      expect(result.rules[0].protocol, 'tcp');
      expect(result.rules[0].dport, '22');
      expect(result.rules[0].target, 'ACCEPT');
      expect(result.rules[1].source, '10.0.0.0/8');
      expect(result.rules[1].states, contains('ESTABLISHED'));
      expect(result.rules[2].target, 'DROP');
    });
  });

  group('MAC 地址厂商', () {
    test('解析各种 MAC 写法并标注管理方式', () {
      for (final raw in [
        '00:1a:2b:3c:4d:5e',
        '00-1A-2B-3C-4D-5E',
        '001a.2b3c.4d5e',
        '001A2B3C4D5E',
      ]) {
        final input = parseMacVendorInput(raw);
        expect(input.status, MacVendorInputStatus.valid, reason: raw);
        expect(input.hex, '001A2B3C4D5E');
        expect(input.normalized, '00:1a:2b:3c:4d:5e');
        expect(input.ouiDisplay, '00:1A:2B');
        expect(input.isLocallyAdministered, isFalse);
        expect(input.isMulticast, isFalse);
      }
      expect(parseMacVendorInput('').status, MacVendorInputStatus.empty);
      expect(
        parseMacVendorInput('00:1a:2b').status,
        MacVendorInputStatus.incomplete,
      );
      expect(
        parseMacVendorInput('00:1a:2b:3c:4d:5e:6f').status,
        MacVendorInputStatus.invalid,
      );
      expect(
        parseMacVendorInput('00:1a:2b:3c:4d:zz').status,
        MacVendorInputStatus.invalid,
      );
      final local = parseMacVendorInput('02:1a:2b:3c:4d:5e');
      expect(local.isLocallyAdministered, isTrue);
      expect(local.isMulticast, isFalse);
      final multicast = parseMacVendorInput('01:1a:2b:3c:4d:5e');
      expect(multicast.isMulticast, isTrue);
    });

    test('最长前缀优先并保留同前缀多条记录', () {
      final db = MacVendorDatabase.fromTsv('''
001A2B\tMA-L\tVendor L\tAddr L
001A2BC\tMA-M\tVendor M\tAddr M
001A2BCDE\tMA-S\tVendor S\tAddr S
080030\tMA-L\tVendor A\tAddr A
080030\tMA-L\tVendor B\t
''');
      expect(db.entryCount, 5);
      final longest = db.lookup('001A2BCDE012');
      expect(longest.single.organization, 'Vendor S');
      expect(longest.single.assignmentBits, 36);
      final medium = db.lookup('001A2BC00012');
      expect(medium.single.organization, 'Vendor M');
      expect(medium.single.assignmentBits, 28);
      final base = db.lookup('001A2B000012');
      expect(base.single.organization, 'Vendor L');
      expect(base.single.assignmentBits, 24);
      final duplicate = db.lookup('080030000001');
      expect(duplicate.length, 2);
      expect(duplicate.map((entry) => entry.organization), [
        'Vendor A',
        'Vendor B',
      ]);
      expect(db.lookup('FFFFFF000001'), isEmpty);
    });

    test('内置 IEEE OUI 数据可用且包含常见厂商', () {
      final bytes = File('assets/db/ieee_oui.tsv.gz').readAsBytesSync();
      final db = MacVendorDatabase.fromTsv(utf8.decode(gzip.decode(bytes)));
      expect(db.entryCount, greaterThan(59000));
      final apple = db.lookup('001B63FFFFFF');
      expect(apple.single.organization, 'Apple, Inc.');
      expect(apple.single.registry, 'MA-L');
      final nokia = db.lookup('286FB9000001');
      expect(nokia.single.organization, contains('Nokia Shanghai Bell'));
      expect(nokia.single.address, isNotEmpty);
      expect(db.lookup('080030000001').length, 3);
    });
  });

  group('SSH 密钥生成', () {
    test('SHA-256 已知向量', () {
      expect(
        base64.encode(sha256Bytes(utf8.encode('abc'))),
        'ungWv48Bz+pBQUDeXa4iI7ADYaOWF3qctBD/YfIAFa0=',
      );
    });

    test('Ed25519 输出 OpenSSH 格式', () {
      final key = generateSshKey('ed25519', comment: 'test@host');
      expect(key.keyType, 'ssh-ed25519');
      expect(key.bits, 256);
      expect(key.publicKey, startsWith('ssh-ed25519 '));
      expect(key.publicKey, endsWith(' test@host'));
      expect(key.privateKey, startsWith('-----BEGIN OPENSSH PRIVATE KEY-----'));
      expect(key.fingerprint, startsWith('SHA256:'));
      expect(key.fingerprint.endsWith('='), isFalse);
      expect(key.fileName, 'id_ed25519');
    });
  });

  group('运维与安全工具', () {
    test('备份窗口与 RPO/RTO 计算', () {
      final r = backup_calc.calcBackup(backup_calc.kDefaultBackupInput);
      expect(r.fullDataGb, closeTo(400, 0.01));
      expect(r.fullDurationMin, greaterThan(0));
      expect(r.retentionTotalGb, greaterThan(0));
      expect(r.windowUsagePct, greaterThan(0));
      expect(
        backup_calc.validateBackup(
          backup_calc.kDefaultBackupInput.copyWith(dataTb: 0),
        ),
        contains('errData'),
      );
      expect(backup_calc.formatGb(1500), '1.50 TB');
      expect(backup_calc.formatMinutes(90), '1 小时 30 分钟');
    });

    test('磁盘 IOPS / RAID 性能估算', () {
      final inp = iops_calc.kDefaultIopsInput;
      expect(inp.level, iops_calc.RaidLevel.raid5);
      final r = iops_calc.calcIops(inp);
      expect(r.maxReadIops, greaterThan(0));
      expect(r.maxWriteIops, greaterThan(0));
      expect(r.seqReadMbps, greaterThan(0));
      final layout = iops_calc.calcLayout(
        inp.level,
        inp.disks,
        inp.capGb,
        inp.groupSize,
      );
      expect(layout.dataDisks, 3);
      expect(iops_calc.validateIops(inp.copyWith(disks: 1)), isNotEmpty);
      expect(iops_calc.formatIops(12345), '12.3K');
    });

    test('fail2ban 配置生成', () {
      final cfg = f2b.kDefaultF2bConfig;
      expect(f2b.enabledJailNames(cfg), ['sshd']);
      expect(f2b.validateF2b(cfg), isEmpty);
      final text = f2b.buildJailLocal(cfg);
      expect(text, contains('[DEFAULT]'));
      expect(text, contains('[sshd]'));
      expect(text, contains('maxretry = 5'));
      expect(f2b.parseCustomJails('foo\nbar\nfoo\n# 注释'), ['foo', 'bar']);
      expect(
        f2b.validateF2b(
          cfg.copyWith(jails: const f2b.Fail2banJails(sshd: false)),
        ),
        contains('errNoJail'),
      );
    });

    test('防火墙规则生成（iptables / nftables）', () {
      expect(fw.isValidSource('10.0.0.0/8'), isTrue);
      expect(fw.isValidSource('192.168.1.10'), isTrue);
      expect(fw.isValidSource('300.1.1.1'), isFalse);
      expect(fw.isValidSource(''), isTrue);
      final cfg = fw.kDefaultFwConfig;
      expect(fw.validateFirewall(cfg), isEmpty);
      final ipt = fw.buildFirewallScript(cfg);
      expect(ipt, contains('iptables -P INPUT DROP'));
      expect(ipt, contains('--dport 22'));
      final nft = fw.buildFirewallScript(
        cfg.copyWith(backend: fw.FirewallBackend.nftables),
      );
      expect(nft, contains('table inet'));
      expect(nft, contains('hook input'));
      expect(fw.validateFirewall(cfg.copyWith(sshPort: '70000')), isNotEmpty);
    });

    test('K8s 节点与 Pod 资源规划', () {
      final inp = k8s_calc.kDefaultK8sInput;
      expect(k8s_calc.validateK8s(inp), isEmpty);
      final r = k8s_calc.calcK8s(inp);
      expect(r.podsPerNode, greaterThan(0));
      expect(r.minNodes, greaterThan(0));
      expect(r.recommendedNodes, greaterThanOrEqualTo(r.minNodes));
      expect(k8s_calc.cpuQuantity(0.5), '500m');
      expect(k8s_calc.cpuQuantity(2), '2');
      expect(k8s_calc.memQuantity(1.5), '1.5Gi');
      final yaml = k8s_calc.buildDeploymentYaml(inp, r.qos);
      expect(yaml, contains('apiVersion: apps/v1'));
      expect(
        k8s_calc.validateK8s(inp.copyWith(nodes: 0)),
        contains('errNodes'),
      );
    });

    test('日志容量与保留估算', () {
      final inp = log_calc.kDefaultLogCapacityInput;
      expect(log_calc.validateLogCapacity(inp), isEmpty);
      final r = log_calc.calcLogCapacity(inp);
      expect(r.dailyRawGb, greaterThan(0));
      expect(r.storageGb, greaterThan(0));
      expect(r.totalShardsWithReplicas, greaterThan(0));
      final ilm = log_calc.buildEsIlm(inp);
      expect(ilm, startsWith('PUT _ilm/policy/app-logs\n'));
      final body = jsonDecode(ilm.substring(ilm.indexOf('\n') + 1));
      expect(body, containsPair('policy', isA<Map>()));
      expect(log_calc.buildLogrotate(inp, r.rotateFiles), contains('compress'));
      expect(log_calc.buildLokiConfig(inp, 2), contains('retention_period'));
      expect(
        log_calc.validateLogCapacity(inp.copyWith(hosts: 0)),
        contains('errHosts'),
      );
    });

    test('sudoers 配置生成', () {
      final inp = sudo_calc.kDefaultSudoersInput;
      expect(sudo_calc.sudoAliasPrefix('app-ops'), 'APP_OPS');
      expect(sudo_calc.validateSudoers(inp), isEmpty);
      final host = sudo_calc.parseSudoHosts('web01, web02');
      expect(host.lines, ['web01', 'web02']);
      expect(sudo_calc.parseSudoHosts('all').isAll, isTrue);
      final parsed = sudo_calc.parseSudoCommands(inp.commands);
      expect(parsed.commands.length, 4);
      final cfg = sudo_calc.buildSudoers(inp);
      expect(cfg, contains('Host_Alias APP_OPS_HOSTS = web01, web02'));
      expect(cfg, contains('Cmnd_Alias APP_OPS_CMDS ='));
      expect(cfg, contains('deploy APP_OPS_HOSTS=(root) APP_OPS_CMDS'));
      expect(
        sudo_calc.buildSudoers(
          inp.copyWith(mode: sudo_calc.SudoCommandMode.all),
        ),
        contains('deploy APP_OPS_HOSTS=(root) ALL'),
      );
      expect(sudo_calc.validateSudoers(inp.copyWith(commands: '')), isNotEmpty);
      expect(sudo_calc.parseSudoHosts('bad host!').invalid, isNotEmpty);
    });
  });
}
