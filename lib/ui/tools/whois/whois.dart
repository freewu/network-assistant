import 'dart:convert';

import '../../../core/ipv4.dart';
import '../../../core/ipv6.dart';
import '../../../services/json_util.dart';

/// 一次 WHOIS 查询的对象类型。
enum WhoisTarget { domain, ip }

/// 判断输入是域名还是 IP，并给出对应的 RDAP 地址。
///
/// rdap.org 会把请求 302 到对应的注册局 RDAP 服务，所以只需要这一个入口。
({WhoisTarget kind, Uri uri})? rdapRequest(String text) {
  final value = text
      .trim()
      .replaceFirst(RegExp(r'^[a-zA-Z]+://'), '')
      .split('/')
      .first;
  if (value.isEmpty) return null;
  final isIp = parseIpv4(value) != null || parseIpv6(value) != null;
  final base = 'https://rdap.org';
  if (isIp) {
    return (kind: WhoisTarget.ip, uri: Uri.parse('$base/ip/$value'));
  }
  // 域名只允许字母数字、点、短横线，挡掉明显不是域名的输入
  if (!RegExp(r'^[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$').hasMatch(value)) {
    return null;
  }
  return (kind: WhoisTarget.domain, uri: Uri.parse('$base/domain/$value'));
}

/// RDAP 返回的注册信息（域名与 IP 段的字段取并集）。
class WhoisInfo {
  const WhoisInfo({
    required this.name,
    required this.handle,
    required this.ipRange,
    required this.country,
    required this.status,
    required this.registrar,
    required this.nameservers,
    required this.events,
  });

  /// 域名（`EXAMPLE.COM`）或网络名称。
  final String name;

  /// RDAP handle，如 `233679` 或 `NET-8-8-8-0-1`。
  final String handle;

  /// IP 段的起止地址，域名查询时为空串。
  final String ipRange;
  final String country;

  /// 状态标记（client transfer prohibited 之类），接口原文。
  final List<String> status;

  /// 注册商名称，接口没给就空串。
  final String registrar;

  /// 域名服务器列表。
  final List<String> nameservers;

  /// 事件：`注册` / `到期` … 的键（[eventKeys]）对应日期（只要 yyyy-MM-dd）。
  final Map<String, String> events;

  /// 展示顺序固定，接口里的其它事件不展示。
  static const List<String> eventKeys = <String>[
    'registration',
    'expiration',
    'last changed',
    'last update of rdap database',
    'transfer',
  ];

  static WhoisInfo? parse(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, Object?>) return null;

    final status = <String>[
      for (final item
          in decoded['status'] is List
              ? decoded['status']! as List
              : const <Object?>[])
        if (item is String) item,
    ];

    final events = <String, String>{};
    for (final event in jsonObjects(decoded['events'])) {
      final action = jsonString(event['eventAction']).toLowerCase();
      final date = _dateOnly(jsonString(event['eventDate']));
      if (action.isNotEmpty && date.isNotEmpty) events[action] = date;
    }

    final nameservers = <String>[
      for (final server in jsonObjects(decoded['nameservers']))
        if (jsonString(server['ldhName']).isNotEmpty)
          jsonString(server['ldhName']).toUpperCase()
        else if (jsonString(server['unicodeName']).isNotEmpty)
          jsonString(server['unicodeName']),
    ];

    final start = jsonString(decoded['startAddress']);
    final end = jsonString(decoded['endAddress']);

    return WhoisInfo(
      name: _firstNonEmpty(<String>[
        jsonString(decoded['ldhName']),
        jsonString(decoded['name']),
        jsonString(decoded['handle']),
      ]),
      handle: jsonString(decoded['handle']),
      ipRange: start.isEmpty || end.isEmpty ? '' : '$start - $end',
      country: jsonString(decoded['country']),
      status: status,
      registrar: _registrarOf(decoded['entities']),
      nameservers: nameservers,
      events: events,
    );
  }

  /// 按 [eventKeys] 的顺序取出有值的事件。
  List<(String, String)> get orderedEvents => <(String, String)>[
    for (final key in eventKeys)
      if (events[key] case final date?) (key, date),
  ];

  static String _registrarOf(Object? entities) {
    for (final entity in jsonObjects(entities)) {
      final roles = entity['roles'];
      final isRegistrar =
          roles is List && roles.any((role) => role == 'registrar');
      if (!isRegistrar) continue;
      final vcard = entity['vcardArray'];
      if (vcard is! List || vcard.length < 2) continue;
      final name = _vcardField(vcard, 'fn');
      if (name.isNotEmpty) return name;
    }
    return '';
  }

  /// vcardArray 里取某个字段的文本值（`["fn", {}, "text", "名称"]`）。
  static String _vcardField(List<Object?> vcard, String key) {
    final entries = vcard.length > 1 ? vcard[1] : null;
    if (entries is! List) return '';
    for (final entry in entries) {
      if (entry is! List || entry.length < 4) continue;
      if (entry[0] != key) continue;
      return jsonString(entry[3]);
    }
    return '';
  }

  static String _firstNonEmpty(List<String> values) {
    for (final value in values) {
      if (value.isNotEmpty) return value;
    }
    return '';
  }

  /// `2024-01-01T00:00:00Z` → `2024-01-01`。
  static String _dateOnly(String text) {
    final index = text.indexOf('T');
    return index < 0 ? text : text.substring(0, index);
  }
}
