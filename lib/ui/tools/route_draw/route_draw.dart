/// 路由路径绘图器的计算部分（纯 Dart）。
library;

import '../../../core/ipv4.dart';

/// 解析后的路由表条目。
class RouteEntry {
  const RouteEntry({
    required this.input,
    required this.cidr,
    required this.network,
    required this.networkInt,
    required this.prefix,
    required this.nextHop,
    required this.metric,
    required this.iface,
  });

  final String input;
  final String cidr;
  final String network;
  final int networkInt;
  final int prefix;
  final String nextHop;
  final int metric;
  final String iface;
}

/// 候选路由的匹配状态。
class RouteCandidate {
  const RouteCandidate({
    required this.route,
    required this.matched,
    required this.longest,
  });

  final RouteEntry route;
  final bool matched;
  final bool longest;
}

/// 路由表解析结果。
class RouteParseResult {
  const RouteParseResult({
    required this.routes,
    required this.invalid,
    required this.duplicateCidrs,
  });

  final List<RouteEntry> routes;
  final List<String> invalid;
  final List<String> duplicateCidrs;
}

/// 最长前缀匹配查找结果。
class RouteLookupResult {
  const RouteLookupResult({
    required this.destination,
    required this.destinationInt,
    required this.candidates,
    required this.matched,
    required this.invalidDestination,
  });

  final String destination;
  final int? destinationInt;
  final List<RouteCandidate> candidates;
  final RouteEntry? matched;
  final bool invalidDestination;
}

/// 示例路由表。
const String kRouteDrawSample =
    '0.0.0.0/0 10.0.0.254 10 eth0\n'
    '10.0.0.0/8 10.0.0.1 1 eth0\n'
    '10.1.0.0/16 10.1.0.1 2 eth1\n'
    '10.1.2.0/24 10.1.2.254 3 eth2\n'
    '192.168.1.0/24 192.168.1.1 1 eth0\n'
    '192.168.1.128/25 192.168.1.254 2 eth1';

/// 解析路由表行 "CIDR 下一跳 [度量值] [接口]"。
RouteParseResult parseRouteLines(String text) {
  final routes = <RouteEntry>[];
  final invalid = <String>[];
  final cidrCount = <String, int>{};
  for (final raw in text.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final parts = line.split(RegExp(r'\s+'));
    if (parts.length < 2) {
      invalid.add(line);
      continue;
    }
    final cidr = parseCidr(parts[0]);
    final nextHop = parseIpv4(parts[1]);
    if (cidr == null || nextHop == null) {
      invalid.add(line);
      continue;
    }
    var metric = 0;
    var iface = '';
    final rest = parts.sublist(2);
    if (rest.isNotEmpty) {
      final parsedMetric = int.tryParse(rest[0]);
      if (parsedMetric != null && parsedMetric >= 0) {
        metric = parsedMetric;
        iface = rest.length > 1 ? rest[1] : '';
      } else {
        iface = rest[0];
        if (rest.length > 1) metric = int.tryParse(rest[1]) ?? 0;
      }
    }
    final networkInt = cidr.network;
    final normalized = cidr.label;
    cidrCount[normalized] = (cidrCount[normalized] ?? 0) + 1;
    routes.add(
      RouteEntry(
        input: line,
        cidr: normalized,
        network: formatIpv4(networkInt),
        networkInt: networkInt,
        prefix: cidr.prefix,
        nextHop: formatIpv4(nextHop),
        metric: metric,
        iface: iface,
      ),
    );
  }
  final duplicateCidrs = <String>[
    for (final entry in cidrCount.entries)
      if (entry.value > 1) entry.key,
  ];
  return RouteParseResult(
    routes: routes,
    invalid: invalid,
    duplicateCidrs: duplicateCidrs,
  );
}

/// 最长前缀匹配：返回所有匹配项（按前缀长度降序、度量值升序）与最佳路由。
RouteLookupResult lookupRoute(String destinationText, List<RouteEntry> routes) {
  final dest = parseIpv4(destinationText.trim());
  if (dest == null) {
    return RouteLookupResult(
      destination: destinationText.trim(),
      destinationInt: null,
      candidates: [
        for (final route in routes)
          RouteCandidate(route: route, matched: false, longest: false),
      ],
      matched: null,
      invalidDestination: true,
    );
  }
  final matched =
      routes
          .where((route) => networkOf(dest, route.prefix) == route.networkInt)
          .toList()
        ..sort((a, b) {
          final byPrefix = b.prefix.compareTo(a.prefix);
          return byPrefix != 0 ? byPrefix : a.metric.compareTo(b.metric);
        });
  final best = matched.isEmpty ? null : matched.first;
  final candidates =
      <RouteCandidate>[
        for (final route in routes)
          RouteCandidate(
            route: route,
            matched: matched.contains(route),
            longest: identical(best, route),
          ),
      ]..sort((a, b) {
        if (a.longest != b.longest) return a.longest ? -1 : 1;
        if (a.matched != b.matched) return a.matched ? -1 : 1;
        return b.route.prefix.compareTo(a.route.prefix);
      });
  return RouteLookupResult(
    destination: formatIpv4(dest),
    destinationInt: dest,
    candidates: candidates,
    matched: best,
    invalidDestination: false,
  );
}

/// 转发路径步骤（已本地化）。
List<String> routePathSteps(
  String dest,
  RouteEntry? matched, {
  required String Function(String key) t,
  required String Function(String key, List<Object> args) tf,
}) {
  if (matched == null) {
    return [
      tf('stepDest', [dest]),
      t('noMatch'),
    ];
  }
  final steps = [
    tf('stepDest', [dest]),
    tf('stepMatch', [matched.cidr, matched.prefix]),
  ];
  if (matched.iface.isNotEmpty) {
    steps.add(tf('stepIface', [matched.iface]));
  }
  steps.add(
    tf('stepNextHop', [matched.prefix == 32 ? t('direct') : matched.nextHop]),
  );
  return steps;
}
