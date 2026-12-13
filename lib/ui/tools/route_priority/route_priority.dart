/// 路由协议厂商（优先级 / 管理距离的定义不同）。
enum RouteVendor { huawei, cisco }

/// 一种路由协议在两个厂商下的优先级（华为叫「优先级」，思科叫
/// 「管理距离 AD」）。数值越小越优先；null 表示该厂商没有这一项。
class RouteDistance {
  const RouteDistance(this.id, {this.huawei, this.cisco});

  /// 稳定的协议 id，页面按它取多语言名称与说明。
  final String id;

  final int? huawei;
  final int? cisco;

  int? valueFor(RouteVendor vendor) => switch (vendor) {
    RouteVendor.huawei => huawei,
    RouteVendor.cisco => cisco,
  };
}

/// 常见协议在两个厂商下的优先级。
const List<RouteDistance> kRouteDistances = <RouteDistance>[
  RouteDistance('direct', huawei: 0, cisco: 0),
  RouteDistance('static', huawei: 60, cisco: 1),
  RouteDistance('ebgp', huawei: 255, cisco: 20),
  RouteDistance('eigrp', cisco: 90),
  RouteDistance('ospf', huawei: 10, cisco: 110),
  RouteDistance('isis', huawei: 15, cisco: 115),
  RouteDistance('rip', huawei: 100, cisco: 120),
  RouteDistance('ospfAse', huawei: 150),
  RouteDistance('eigrpExternal', cisco: 170),
  RouteDistance('ibgp', huawei: 255, cisco: 200),
  RouteDistance('bgp', huawei: 255),
  RouteDistance('unreachable', huawei: 255, cisco: 255),
];

/// 按某厂商的优先级升序排列（没有该协议的排在最后）。
List<RouteDistance> routeDistancesFor(RouteVendor vendor) {
  final list = [...kRouteDistances];
  list.sort((a, b) {
    final va = a.valueFor(vendor);
    final vb = b.valueFor(vendor);
    if (va == null && vb == null) return a.id.compareTo(b.id);
    if (va == null) return 1;
    if (vb == null) return -1;
    final byValue = va.compareTo(vb);
    return byValue != 0 ? byValue : a.id.compareTo(b.id);
  });
  return list;
}
