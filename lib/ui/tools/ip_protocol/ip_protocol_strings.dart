import '../../../l10n/app_language.dart';
import '../widgets/tool_localization.dart';

/// 「IP 协议号」页的文案。
const ToolStrings kIpProtocolStrings = <AppLanguage, Map<String, String>>{
  AppLanguage.zhHans: <String, String>{
    'search': '搜索协议号 / 名称',
    'searchHint': '例如 6、udp、ospf',
    'list': '协议号对照表',
    'count': '共 {0} 条',
    'empty': '没有匹配的协议号',
    'note': '抓包时看到的 protocol 字段就是这个号，ACL 里可用数字或关键字表示。',
  },
  AppLanguage.zhHant: <String, String>{
    'search': '搜尋協定號 / 名稱',
    'searchHint': '例如 6、udp、ospf',
    'list': '協定號對照表',
    'count': '共 {0} 筆',
    'empty': '沒有符合的協定號',
    'note': '抓包時看到的 protocol 欄位就是這個號，ACL 裡可用數字或關鍵字表示。',
  },
  AppLanguage.en: <String, String>{
    'search': 'Search number or name',
    'searchHint': 'e.g. 6, udp, ospf',
    'list': 'Protocol table',
    'count': '{0} entries',
    'empty': 'No matching protocol',
    'note':
        'This is the "protocol" field in packet captures; ACLs accept the number or keyword.',
  },
};
