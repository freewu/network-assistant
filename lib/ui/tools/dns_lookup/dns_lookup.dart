import 'dart:convert';

import '../../../services/json_util.dart';

/// DoH 接口：都是 Google 风格的 JSON 应答。
///
/// 国内默认走阿里 / 腾讯 / 360，`dns.google` 与 Cloudflare 在部分网络下
/// 会连不上，只作为备选。
enum DohServer {
  aliDns('AliDNS', 'https://dns.alidns.com/resolve'),
  tencentDns('DNSPod', 'https://doh.pub/dns-query'),
  dns360('360', 'https://doh.360.cn/resolve'),
  cloudflare('Cloudflare', 'https://cloudflare-dns.com/dns-query');

  const DohServer(this.label, this.endpoint);

  final String label;
  final String endpoint;

  /// 拼接查询 URL。
  Uri uri(String name, DnsRecordType type) => Uri.parse(
    '$endpoint?name=${Uri.encodeQueryComponent(name)}&type=${type.label}',
  );

  /// 各家的 JSON 接口都认这个头（Cloudflare 必须带）。
  Map<String, String> get headers => const <String, String>{
    'accept': 'application/dns-json',
  };
}

/// DNS 记录类型（只放常用几种）。
enum DnsRecordType {
  a('A', 1),
  aaaa('AAAA', 28),
  cname('CNAME', 5),
  mx('MX', 15),
  txt('TXT', 16),
  ns('NS', 2),
  soa('SOA', 6),
  srv('SRV', 33),
  caa('CAA', 257),
  ptr('PTR', 12);

  const DnsRecordType(this.label, this.code);

  /// 记录类型名，同时是查询参数。
  final String label;

  /// IANA 类型编号，接口在答复里用它。
  final int code;

  static DnsRecordType? ofCode(int code) {
    for (final type in values) {
      if (type.code == code) return type;
    }
    return null;
  }
}

/// 一条答复记录。
class DnsAnswer {
  const DnsAnswer({
    required this.name,
    required this.type,
    required this.ttl,
    required this.data,
  });

  final String name;

  /// 记录类型名；不认识的类型显示编号。
  final String type;
  final int ttl;
  final String data;

  static DnsAnswer? parse(Object? value) {
    if (value is! Map<String, Object?>) return null;
    final data = jsonString(value['data']);
    if (data.isEmpty) return null;
    final code = value['type'];
    final type = code is num ? DnsRecordType.ofCode(code.toInt()) : null;
    return DnsAnswer(
      name: jsonString(value['name']),
      type: type?.label ?? (code is num ? 'TYPE${code.toInt()}' : ''),
      ttl: (value['TTL'] is num) ? (value['TTL']! as num).toInt() : 0,
      data: data,
    );
  }
}

/// 一次 DoH 查询的结果。
class DnsLookupResult {
  const DnsLookupResult({
    required this.status,
    required this.answers,
    required this.authorities,
  });

  /// DNS 状态码：0 NOERROR、3 NXDOMAIN、2 SERVFAIL…
  final int status;
  final List<DnsAnswer> answers;

  /// 权威段，NXDOMAIN 时里面通常有 SOA，用于说明「域名不存在」。
  final List<DnsAnswer> authorities;

  bool get isNoError => status == 0;

  /// 状态码对应的文案键；0 返回 null（页面不显示提示）。
  String? get statusKey => switch (status) {
    0 => null,
    1 => 'statusFormErr',
    2 => 'statusServFail',
    3 => 'statusNxDomain',
    4 => 'statusNotImp',
    5 => 'statusRefused',
    _ => 'statusOther',
  };

  static DnsLookupResult? parse(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, Object?>) return null;
    final status = decoded['Status'];
    if (status is! num) return null;
    List<DnsAnswer> parseList(Object? value) => <DnsAnswer>[
      for (final item in value is List ? value : const <Object?>[])
        ?DnsAnswer.parse(item),
    ];
    return DnsLookupResult(
      status: status.toInt(),
      answers: parseList(decoded['Answer']),
      authorities: parseList(decoded['Authority']),
    );
  }
}

/// 输入是否像个域名 / 主机名（IP 也允许，DoH 支持直接查）。
bool isLookupName(String text) {
  final value = text.trim();
  if (value.isEmpty || value.length > 253) return false;
  if (value.contains(' ')) return false;
  return RegExp(r'^[A-Za-z0-9._:\-]+$').hasMatch(value);
}
