import '../../../core/ipv4.dart';
import 'dhcp_pool.dart';

/// 生成华为 VRP 的 DHCP 地址池配置。
String huaweiDhcpConfig(
  DhcpPlan plan, {
  required String poolName,
  required List<String> dns,
  int leaseDays = 1,
}) {
  final mask = formatIpv4(plan.subnet.mask);
  final excluded = plan.excludedForConfig
      .map(
        (range) => range.start == range.end
            ? ' excluded-ip-address ${formatIpv4(range.start)}'
            : ' excluded-ip-address ${formatIpv4(range.start)} '
                  '${formatIpv4(range.end)}',
      )
      .join('\n');
  final dnsLine = dns.isEmpty ? '' : '\n dns-list ${dns.join(' ')}';
  return [
    'ip pool $poolName',
    ' gateway-list ${formatIpv4(plan.gateway)}',
    ' network ${plan.subnet.networkText} mask $mask',
    if (excluded.isNotEmpty) excluded,
    if (dnsLine.isNotEmpty) dnsLine.trimLeft(),
    ' lease day $leaseDays hour 0',
    'quit',
  ].join('\n');
}

/// 生成思科 IOS 的 DHCP 地址池配置（排除地址写在 pool 之前）。
String ciscoDhcpConfig(
  DhcpPlan plan, {
  required String poolName,
  required List<String> dns,
  int leaseHours = 8,
}) {
  final excluded = plan.excludedForConfig
      .map(
        (range) => range.start == range.end
            ? 'ip dhcp excluded-address ${formatIpv4(range.start)}'
            : 'ip dhcp excluded-address ${formatIpv4(range.start)} '
                  '${formatIpv4(range.end)}',
      )
      .join('\n');
  return [
    if (excluded.isNotEmpty) excluded,
    if (excluded.isNotEmpty) '!',
    'ip dhcp pool $poolName',
    ' network ${plan.subnet.networkText} ${formatIpv4(plan.subnet.mask)}',
    ' default-router ${formatIpv4(plan.gateway)}',
    if (dns.isNotEmpty) ' dns-server ${dns.join(' ')}',
    ' lease 0 $leaseHours',
    '!',
  ].join('\n');
}
