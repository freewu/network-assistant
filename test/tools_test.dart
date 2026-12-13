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
import 'package:network_assistant/ui/tools/ip_calc/ip_calc_strings.dart';
import 'package:network_assistant/ui/tools/ip_check/ip_check.dart';
import 'package:network_assistant/ui/tools/ip_check/ip_check_strings.dart';
import 'package:network_assistant/ui/tools/ip_protocol/ip_protocol.dart';
import 'package:network_assistant/ui/tools/ip_protocol/ip_protocol_strings.dart';
import 'package:network_assistant/ui/tools/ip_sort/ip_sort.dart';
import 'package:network_assistant/ui/tools/ip_sort/ip_sort_strings.dart';
import 'package:network_assistant/ui/tools/ipv6_tool/ipv6_tool.dart';
import 'package:network_assistant/ui/tools/ipv6_tool/ipv6_tool_strings.dart';
import 'package:network_assistant/ui/tools/mac_tool/mac_tool.dart';
import 'package:network_assistant/ui/tools/mac_tool/mac_tool_strings.dart';
import 'package:network_assistant/ui/tools/mask_tool/mask_tool.dart';
import 'package:network_assistant/ui/tools/mask_tool/mask_tool_strings.dart';
import 'package:network_assistant/ui/tools/route_priority/route_priority.dart';
import 'package:network_assistant/ui/tools/route_priority/route_priority_strings.dart';
import 'package:network_assistant/ui/tools/route_sum/route_sum.dart';
import 'package:network_assistant/ui/tools/route_sum/route_sum_strings.dart';
import 'package:network_assistant/ui/tools/subnet_sheet/subnet_sheet.dart';
import 'package:network_assistant/ui/tools/subnet_sheet/subnet_sheet_strings.dart';
import 'package:network_assistant/ui/tools/subnet_split/subnet_split.dart';
import 'package:network_assistant/ui/tools/subnet_split/subnet_split_strings.dart';
import 'package:network_assistant/ui/tools/tool_catalog.dart';
import 'package:network_assistant/ui/tools/tool_tabs.dart';
import 'package:network_assistant/ui/tools/vlan_check/vlan_check.dart';
import 'package:network_assistant/ui/tools/vlan_check/vlan_check_strings.dart';
import 'package:network_assistant/ui/tools/vlan_planner/vlan_planner.dart';
import 'package:network_assistant/ui/tools/vlan_planner/vlan_planner_strings.dart';
import 'package:network_assistant/ui/tools/vlsm/vlsm.dart';
import 'package:network_assistant/ui/tools/vlsm/vlsm_strings.dart';
import 'package:network_assistant/ui/tools/widgets/tool_localization.dart';

/// 所有工具的文案包，供完整性测试遍历。
final Map<String, ToolStrings> _packs = <String, ToolStrings>{
  'bandwidth': kBandwidthStrings,
  'bdp': kBdpStrings,
  'cidr_overlap': kCidrOverlapStrings,
  'dhcp_pool': kDhcpPoolStrings,
  'ip_calc': kIpCalcStrings,
  'ip_check': kIpCheckStrings,
  'ip_protocol': kIpProtocolStrings,
  'ip_sort': kIpSortStrings,
  'ipv6_tool': kIpv6ToolStrings,
  'mac_tool': kMacToolStrings,
  'mask_tool': kMaskToolStrings,
  'route_priority': kRoutePriorityStrings,
  'route_sum': kRouteSumStrings,
  'subnet_sheet': kSubnetSheetStrings,
  'subnet_split': kSubnetSplitStrings,
  'vlan_check': kVlanCheckStrings,
  'vlan_planner': kVlanPlannerStrings,
  'vlsm': kVlsmStrings,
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
}
