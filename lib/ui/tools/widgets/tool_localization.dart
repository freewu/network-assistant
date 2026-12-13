import '../../../l10n/app_i18n.dart';
import '../../../l10n/app_language.dart';

/// 网工工具页内部的文案表。
///
/// 写法比计算器 / 应用级文案更轻：一个 `Map<AppLanguage, Map<String, String>>`，
/// 键是稳定的英文 id，值是各语言文案。取不到当前语言时回落简体中文，
/// 再取不到就直接显示键名（测试会保证 zh-Hant / en 的键齐全）。
typedef ToolStrings = Map<AppLanguage, Map<String, String>>;

/// 取当前语言下的工具文案。
String toolStr(ToolStrings pack, String key) {
  final current = pack[appLanguage];
  final value = current?[key];
  if (value != null) return value;
  return pack[AppLanguage.zhHans]?[key] ?? key;
}

/// 取带 `{0}` 占位符的文案并填充参数。
String toolStrF(ToolStrings pack, String key, List<Object?> args) =>
    fill(toolStr(pack, key), args);

/// 跨工具共用的标签（复制、掩码、网络地址…），避免每个工具重复翻译。
ToolStrings get kToolCommon => const <AppLanguage, Map<String, String>>{
  AppLanguage.zhHans: <String, String>{
    'copy': '复制',
    'copied': '已复制',
    'address': 'IP 地址',
    'prefix': '前缀长度',
    'mask': '子网掩码',
    'wildcard': '反掩码',
    'network': '网络地址',
    'broadcast': '广播地址',
    'firstHost': '首个可用',
    'lastHost': '最后可用',
    'hosts': '可用主机数',
    'total': '地址总数',
    'invalidAddress': 'IP 地址不合法',
    'invalidPrefix': '前缀长度不合法（0 ~ 32）',
    'invalidMask': '掩码不合法或不是连续 1',
    'invalidInput': '请检查输入',
    'binary': '二进制',
    'hex': '十六进制',
    'decimal': '十进制',
    'cidr': 'CIDR 表示',
    'emptyHint': '填写后自动计算',
    'needNetwork': '需要联网',
    'query': '查询',
    'querying': '查询中…',
    'start': '开始',
    'running': '执行中…',
    'errNetwork': '网络不可用，或域名解析失败',
    'errTimeout': '请求超时，请稍后重试',
    'errStatus': '接口返回 {0}',
    'errUnsupported': '当前平台不支持该功能',
    'errParse': '返回数据无法解析',
    'count': '{0} 条',
  },
  AppLanguage.zhHant: <String, String>{
    'copy': '複製',
    'copied': '已複製',
    'address': 'IP 位址',
    'prefix': '前綴長度',
    'mask': '子網路遮罩',
    'wildcard': '反遮罩',
    'network': '網路位址',
    'broadcast': '廣播位址',
    'firstHost': '首個可用',
    'lastHost': '最後可用',
    'hosts': '可用主機數',
    'total': '位址總數',
    'invalidAddress': 'IP 位址不合法',
    'invalidPrefix': '前綴長度不合法（0 ~ 32）',
    'invalidMask': '遮罩不合法或不是連續 1',
    'invalidInput': '請檢查輸入',
    'binary': '二進位',
    'hex': '十六進位',
    'decimal': '十進位',
    'cidr': 'CIDR 表示',
    'emptyHint': '填寫後自動計算',
    'needNetwork': '需要連網',
    'query': '查詢',
    'querying': '查詢中…',
    'start': '開始',
    'running': '執行中…',
    'errNetwork': '網路不可用，或網域名稱解析失敗',
    'errTimeout': '請求逾時，請稍後重試',
    'errStatus': '介面回傳 {0}',
    'errUnsupported': '目前平台不支援此功能',
    'errParse': '回傳資料無法解析',
    'count': '{0} 筆',
  },
  AppLanguage.en: <String, String>{
    'copy': 'Copy',
    'copied': 'Copied',
    'address': 'IP address',
    'prefix': 'Prefix length',
    'mask': 'Subnet mask',
    'wildcard': 'Wildcard mask',
    'network': 'Network address',
    'broadcast': 'Broadcast address',
    'firstHost': 'First usable',
    'lastHost': 'Last usable',
    'hosts': 'Usable hosts',
    'total': 'Total addresses',
    'invalidAddress': 'Invalid IP address',
    'invalidPrefix': 'Invalid prefix length (0 - 32)',
    'invalidMask': 'Invalid or non-contiguous mask',
    'invalidInput': 'Please check the input',
    'binary': 'Binary',
    'hex': 'Hex',
    'decimal': 'Decimal',
    'cidr': 'CIDR',
    'emptyHint': 'Fill in the fields to calculate',
    'needNetwork': 'Needs network',
    'query': 'Query',
    'querying': 'Querying…',
    'start': 'Start',
    'running': 'Running…',
    'errNetwork': 'Network unavailable or DNS lookup failed',
    'errTimeout': 'Request timed out, please retry',
    'errStatus': 'API returned {0}',
    'errUnsupported': 'Not supported on this platform',
    'errParse': 'Unexpected response format',
    'count': '{0} records',
  },
};
