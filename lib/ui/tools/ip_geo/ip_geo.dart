import 'dart:convert';

import '../../../core/ipv4.dart';
import '../../../core/ipv6.dart';
import '../../../services/json_util.dart';

/// ipwho.is 的查询地址；[ip] 为空表示查本机出口 IP。
Uri ipGeoUri(String ip) => ip.isEmpty
    ? Uri.parse('https://ipwho.is/')
    : Uri.parse('https://ipwho.is/$ip');

/// 输入是否像个地址（空串表示查本机出口 IP，也算合法）。
bool isLookupAddress(String text) {
  final value = text.trim();
  if (value.isEmpty) return true;
  return parseIpv4(value) != null || parseIpv6(value) != null;
}

/// IP 归属地查询结果（只取 ipwho.is 里我们展示的字段）。
class IpGeoInfo {
  const IpGeoInfo({
    required this.ip,
    required this.type,
    required this.country,
    required this.countryCode,
    required this.flag,
    required this.region,
    required this.city,
    required this.postal,
    required this.timezone,
    required this.utcOffset,
    required this.isp,
    required this.org,
    required this.asn,
    required this.domain,
    this.latitude,
    this.longitude,
  });

  final String ip;

  /// IPv4 / IPv6。
  final String type;
  final String country;
  final String countryCode;

  /// 国旗 emoji，接口给了才显示。
  final String flag;
  final String region;
  final String city;
  final String postal;
  final String timezone;
  final String utcOffset;
  final String isp;
  final String org;
  final String asn;
  final String domain;
  final double? latitude;
  final double? longitude;

  /// 「国家  🇺🇸」这种人读的写法。
  String get countryLabel => flag.isEmpty ? country : '$country  $flag';

  /// 「省 · 市」；都没有时返回空串。
  String get regionLabel =>
      [region, city].where((part) => part.isNotEmpty).join(' · ');

  /// 经纬度；缺一个就返回空串。
  String get coordinates {
    final lat = latitude;
    final lng = longitude;
    if (lat == null || lng == null) return '';
    return '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
  }

  /// 解析接口返回的 JSON；`success: false` 或结构不对时返回 null。
  static IpGeoInfo? parse(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, Object?>) return null;
    if (decoded['success'] != true) return null;
    final connection = decoded['connection'];
    final timezone = decoded['timezone'];
    final flag = decoded['flag'];
    return IpGeoInfo(
      ip: jsonString(decoded['ip']),
      type: jsonString(decoded['type']),
      country: jsonString(decoded['country']),
      countryCode: jsonString(decoded['country_code']),
      flag: flag is Map<String, Object?> ? jsonString(flag['emoji']) : '',
      region: jsonString(decoded['region']),
      city: jsonString(decoded['city']),
      postal: jsonString(decoded['postal']),
      timezone: timezone is Map<String, Object?>
          ? jsonString(timezone['id'])
          : '',
      utcOffset: timezone is Map<String, Object?>
          ? jsonString(timezone['utc'])
          : '',
      isp: connection is Map<String, Object?>
          ? jsonString(connection['isp'])
          : '',
      org: connection is Map<String, Object?>
          ? jsonString(connection['org'])
          : '',
      asn: connection is Map<String, Object?>
          ? jsonString(connection['asn'])
          : '',
      domain: connection is Map<String, Object?>
          ? jsonString(connection['domain'])
          : '',
      latitude: jsonDouble(decoded['latitude']),
      longitude: jsonDouble(decoded['longitude']),
    );
  }
}
