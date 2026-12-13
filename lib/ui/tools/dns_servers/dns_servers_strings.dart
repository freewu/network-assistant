import '../../../l10n/app_language.dart';
import '../widgets/tool_localization.dart';

/// 「DNS 服务器」页的文案。
const ToolStrings kDnsServersStrings = <AppLanguage, Map<String, String>>{
  AppLanguage.zhHans: <String, String>{
    'public': '公共 DNS',
    'aliDns': '阿里 DNS',
    'tencentDns': '腾讯 DNS',
    'baiduDns': '百度 DNS',
    'dns114': '114 DNS',
    'googleDns': 'Google Public DNS',
    'cloudflareDns': 'Cloudflare 1.1.1.1',
    'quad9': 'Quad9',
    'openDns': 'OpenDNS',
    'telecom': '电信',
    'unicom': '联通',
    'mobile': '移动',
    'primary': '主用',
    'note': '运营商 DNS 按省份列出，实际以本地拨号 / DHCP 下发为准；主用不通时再试备用。',
    'publicNote': '公共 DNS 适合做备用或跨网解析，国内首选阿里、腾讯、114。',
  },
  AppLanguage.zhHant: <String, String>{
    'public': '公用 DNS',
    'aliDns': '阿里 DNS',
    'tencentDns': '騰訊 DNS',
    'baiduDns': '百度 DNS',
    'dns114': '114 DNS',
    'googleDns': 'Google Public DNS',
    'cloudflareDns': 'Cloudflare 1.1.1.1',
    'quad9': 'Quad9',
    'openDns': 'OpenDNS',
    'telecom': '電信',
    'unicom': '聯通',
    'mobile': '行動',
    'primary': '主用',
    'note': '電信商 DNS 依省份列出，實際以本地撥接 / DHCP 派送為準；主用不通時再試備用。',
    'publicNote': '公用 DNS 適合當備用或跨網解析，國內首選阿里、騰訊、114。',
  },
  AppLanguage.en: <String, String>{
    'public': 'Public DNS',
    'aliDns': 'AliDNS',
    'tencentDns': 'Tencent DNS',
    'baiduDns': 'Baidu DNS',
    'dns114': '114 DNS',
    'googleDns': 'Google Public DNS',
    'cloudflareDns': 'Cloudflare 1.1.1.1',
    'quad9': 'Quad9',
    'openDns': 'OpenDNS',
    'telecom': 'China Telecom',
    'unicom': 'China Unicom',
    'mobile': 'China Mobile',
    'primary': 'Primary',
    'note':
        'Carrier resolvers are listed per province; what your DHCP hands out is authoritative. Try the secondary when the primary fails.',
    'publicNote':
        'Public resolvers work well as backups; AliDNS, Tencent and 114 are the usual picks in China.',
  },
};
