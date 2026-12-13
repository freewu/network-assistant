import '../../../core/ipv4.dart';

/// 速查表的一行：某个前缀下，输入地址落在哪个网段。
class SheetRow {
  const SheetRow({
    required this.prefix,
    required this.mask,
    required this.network,
    required this.firstHost,
    required this.lastHost,
    required this.usable,
  });

  final int prefix;
  final int mask;
  final int network;
  final int firstHost;
  final int lastHost;
  final int usable;

  String get maskText => formatIpv4(mask);
  String get networkText => formatIpv4(network);
  String get rangeText => firstHost == lastHost
      ? formatIpv4(firstHost)
      : '${formatIpv4(firstHost)} - ${formatIpv4(lastHost)}';
}

/// 生成前缀 1 ~ 32 的速查表：掩码、网段、可用范围、主机数。
List<SheetRow> subnetSheet(int address) {
  return [
    for (var prefix = 0; prefix <= 32; prefix++)
      SheetRow(
        prefix: prefix,
        mask: maskForPrefix(prefix),
        network: networkOf(address, prefix),
        firstHost: prefix >= 31
            ? networkOf(address, prefix)
            : networkOf(address, prefix) + 1,
        lastHost: prefix >= 31
            ? broadcastOf(address, prefix)
            : broadcastOf(address, prefix) - 1,
        usable: usableHosts(prefix),
      ),
  ];
}

/// 导出文本：每行 `掩码<TAB>前缀<TAB>网段<TAB>可用范围<TAB>主机数`。
String subnetSheetAsText(List<SheetRow> rows) => [
  for (final row in rows)
    '${row.maskText}\t/${row.prefix}\t${row.networkText}\t'
        '${row.rangeText}\t${row.usable}',
].join('\n');
