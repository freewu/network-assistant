import '../../../l10n/app_language.dart';

/// IP 协议号（IANA protocol numbers）常用条目。
///
/// 名称本身就是各语言的通用写法（TCP / OSPF…），所以把中文名一起放在数据里，
/// 避免为每个协议号写三份字符串表。
class IpProtocol {
  const IpProtocol(this.number, this.abbr, this.zhHans, this.zhHant, this.note);

  final int number;

  /// 通用缩写，也是英文名。
  final String abbr;

  final String zhHans;
  final String zhHant;

  /// 简单说明（中文，便于记）。
  final String note;

  String nameFor(AppLanguage language) => switch (language) {
    AppLanguage.zhHans => '$abbr · $zhHans',
    AppLanguage.zhHant => '$abbr · $zhHant',
    _ => abbr,
  };
}

/// 常用 IP 协议号。
const List<IpProtocol> kIpProtocols = <IpProtocol>[
  IpProtocol(0, 'HOPOPT', 'IPv6 逐跳选项', 'IPv6 逐跳選項', 'IPv6 hop-by-hop options'),
  IpProtocol(1, 'ICMP', '互联网控制报文', '網際網路控制報文', 'ping 用的就是它'),
  IpProtocol(2, 'IGMP', '互联网组管理', '網際網路群組管理', '组播成员管理'),
  IpProtocol(4, 'IP-in-IP', 'IP 封装 IP', 'IP 封裝 IP', '隧道封装'),
  IpProtocol(6, 'TCP', '传输控制协议', '傳輸控制協定', '面向连接'),
  IpProtocol(8, 'EGP', '外部网关协议', '外部閘道協定', '早期协议'),
  IpProtocol(9, 'IGP', '内部网关协议', '內部閘道協定', '早期协议'),
  IpProtocol(17, 'UDP', '用户数据报协议', '使用者資料報協定', '无连接'),
  IpProtocol(41, 'IPv6', 'IPv6 封装', 'IPv6 封裝', '6in4 隧道'),
  IpProtocol(43, 'IPv6-Route', 'IPv6 路由头', 'IPv6 路由標頭', '扩展头'),
  IpProtocol(44, 'IPv6-Frag', 'IPv6 分片头', 'IPv6 分片標頭', '扩展头'),
  IpProtocol(47, 'GRE', '通用路由封装', '通用路由封裝', 'GRE 隧道'),
  IpProtocol(50, 'ESP', '封装安全载荷', '封裝安全載荷', 'IPsec ESP'),
  IpProtocol(51, 'AH', '认证头', '認證標頭', 'IPsec AH'),
  IpProtocol(58, 'ICMPv6', 'IPv6 控制报文', 'IPv6 控制報文', 'ND、ping6'),
  IpProtocol(59, 'IPv6-NoNxt', 'IPv6 无下一个头', 'IPv6 無下一個標頭', '扩展头'),
  IpProtocol(60, 'IPv6-Opts', 'IPv6 目的选项', 'IPv6 目的選項', '扩展头'),
  IpProtocol(88, 'EIGRP', '增强内部网关路由', '增強內部閘道路由', '思科私有'),
  IpProtocol(89, 'OSPF', '开放最短路径优先', '開放最短路徑優先', '链路状态路由'),
  IpProtocol(94, 'IPIP', 'IP 隧道', 'IP 隧道', '常见于 Linux'),
  IpProtocol(103, 'PIM', '协议无关组播', '協定無關群播', '组播路由'),
  IpProtocol(112, 'VRRP', '虚拟路由冗余', '虛擬路由冗餘', '网关冗余'),
  IpProtocol(115, 'L2TP', '二层隧道协议', '二層隧道協定', 'VPN 拨号'),
  IpProtocol(132, 'SCTP', '流控制传输协议', '流控制傳輸協定', '电信信令常用'),
  IpProtocol(137, 'MPLS-in-IP', 'MPLS 封装 IP', 'MPLS 封裝 IP', 'MPLS over IP'),
  IpProtocol(143, 'Ethernet', '以太网封装', '乙太網路封裝', 'L2 over IP'),
  IpProtocol(253, 'RFC3692-1', '实验用途 1', '實驗用途 1', '测试/实验'),
  IpProtocol(254, 'RFC3692-2', '实验用途 2', '實驗用途 2', '测试/实验'),
  IpProtocol(255, 'Reserved', '保留', '保留', '保留号'),
];

/// 按协议号或名称搜索。
List<IpProtocol> searchIpProtocols(String keyword) {
  final trimmed = keyword.trim().toLowerCase();
  if (trimmed.isEmpty) return kIpProtocols;
  final matches = kIpProtocols.where((protocol) {
    return protocol.number.toString() == trimmed ||
        protocol.abbr.toLowerCase().contains(trimmed) ||
        protocol.zhHans.contains(trimmed) ||
        protocol.zhHant.contains(trimmed) ||
        protocol.note.toLowerCase().contains(trimmed);
  }).toList();
  // 搜数字时把精确命中的协议号排在最前面（搜 6 先看到 TCP 而不是「IPv6 相关」）
  final exact = int.tryParse(trimmed);
  if (exact != null) {
    matches.sort((a, b) {
      final aExact = a.number == exact ? 0 : 1;
      final bExact = b.number == exact ? 0 : 1;
      return aExact != bExact ? aExact - bExact : a.number.compareTo(b.number);
    });
  }
  return matches;
}
