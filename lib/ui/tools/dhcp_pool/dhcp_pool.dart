import '../../../core/ipv4.dart';

/// 「DHCP 地址池」的两个 tab：计算 / 配置模板。
const int kDhcpTabCount = 2;

/// 一段连续的地址区间。
class AddressRange {
  const AddressRange(this.start, this.end);

  final int start;
  final int end;

  int get size => end - start + 1;
  String get text => start == end
      ? formatIpv4(start)
      : '${formatIpv4(start)} - ${formatIpv4(end)}';
}

/// DHCP 地址池的计算结果。
class DhcpPlan {
  const DhcpPlan({
    required this.subnet,
    required this.gateway,
    required this.reserved,
    required this.poolStart,
    required this.poolEnd,
    required this.freeRanges,
  });

  /// 地址池所在网段（已对齐）。
  final Cidr subnet;

  /// 网关地址。
  final int gateway;

  /// 已规划出去的静态地址（主机、网关由调用方另外排除）。
  final List<AddressRange> reserved;

  /// 动态分配的首尾地址（含被排除的地址，便于展示整段）。
  final int poolStart;
  final int poolEnd;

  /// 去掉静态占用后的可分配区间。
  final List<AddressRange> freeRanges;

  int get assignableCount =>
      freeRanges.fold(0, (sum, range) => sum + range.size);

  int get poolSize => poolEnd - poolStart + 1;

  String get poolText => poolStart == poolEnd
      ? formatIpv4(poolStart)
      : '${formatIpv4(poolStart)} - ${formatIpv4(poolEnd)}';

  /// 配置模板里要排除的地址（网关 + 已规划 + 网段/广播）。
  List<AddressRange> get excludedForConfig {
    final ranges = <AddressRange>[AddressRange(gateway, gateway), ...reserved]
      ..sort((a, b) => a.start.compareTo(b.start));
    // 合并相邻区间
    final merged = <AddressRange>[];
    for (final range in ranges) {
      if (merged.isNotEmpty && range.start <= merged.last.end + 1) {
        final last = merged.removeLast();
        merged.add(
          AddressRange(last.start, range.end > last.end ? range.end : last.end),
        );
      } else {
        merged.add(range);
      }
    }
    return merged;
  }
}

/// 解析静态占用：每行支持 `10.0.0.10`、`10.0.0.0/28`、`10.0.0.10-10.0.0.20`。
List<AddressRange> parseReservations(String text) {
  final ranges = <AddressRange>[];
  for (final raw in text.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    if (line.contains('-') && !line.contains('/')) {
      final parts = line.split('-');
      if (parts.length == 2) {
        final start = parseIpv4(parts[0]);
        final end = parseIpv4(parts[1]);
        if (start != null && end != null && start <= end) {
          ranges.add(AddressRange(start, end));
          continue;
        }
      }
    }
    final cidr = parseCidr(line);
    if (cidr != null) {
      ranges.add(AddressRange(cidr.network, cidr.broadcast));
      continue;
    }
    final single = parseIpv4(line);
    if (single != null) ranges.add(AddressRange(single, single));
  }
  ranges.sort((a, b) => a.start.compareTo(b.start));
  return ranges;
}

/// 计算 DHCP 地址池。
///
/// 地址池默认取网段的第一个可用地址到最后一个可用地址；网关与静态占用会被
/// 扣除，剩下的就是动态可分配区间。[gatewayText] 为空时默认用网段地址 + 1。
DhcpPlan? planDhcp({
  required String subnetText,
  required String gatewayText,
  required String reservedText,
}) {
  final subnet = parseCidr(subnetText);
  if (subnet == null) return null;
  final network = subnet.network;
  final broadcast = subnet.broadcast;
  if (subnet.prefix > 30) return null;
  final first = network + 1;
  final last = broadcast - 1;
  final gateway = gatewayText.trim().isEmpty
      ? first
      : parseIpv4(gatewayText.trim());
  if (gateway == null) return null;

  final reserved = parseReservations(reservedText);

  // 从池里扣掉网关与静态占用
  final blocked = <AddressRange>[AddressRange(gateway, gateway), ...reserved]
    ..sort((a, b) => a.start.compareTo(b.start));

  final free = <AddressRange>[];
  var cursor = first;
  for (final range in blocked) {
    if (range.end < first || range.start > last) continue;
    final start = range.start < first ? first : range.start;
    final end = range.end > last ? last : range.end;
    if (start > cursor) free.add(AddressRange(cursor, start - 1));
    if (end + 1 > cursor) cursor = end + 1;
  }
  if (cursor <= last) free.add(AddressRange(cursor, last));

  return DhcpPlan(
    subnet: Cidr(network, subnet.prefix),
    gateway: gateway,
    reserved: reserved,
    poolStart: first,
    poolEnd: last,
    freeRanges: free,
  );
}
