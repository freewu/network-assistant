import '../../../l10n/app_language.dart';
import '../widgets/tool_localization.dart';

/// 「IP 排序去重」页的文案。
const ToolStrings kIpSortStrings = <AppLanguage, Map<String, String>>{
  AppLanguage.zhHans: <String, String>{
    'input': '地址列表',
    'hint': '一行一个，支持 IPv4 / IPv6 / CIDR，# 开头为注释',
    'result': '排序结果',
    'summary': '{0} 条，去重后 {1} 条',
    'duplicates': '重复 {0} 条',
    'invalid': '{0} 行无法识别',
    'empty': '还没有地址',
    'copyAll': '复制全部',
    'ascending': '升序（从小到大）',
  },
  AppLanguage.zhHant: <String, String>{
    'input': '位址清單',
    'hint': '一行一個，支援 IPv4 / IPv6 / CIDR，# 開頭為註解',
    'result': '排序結果',
    'summary': '{0} 筆，去重後 {1} 筆',
    'duplicates': '重複 {0} 筆',
    'invalid': '{0} 行無法識別',
    'empty': '還沒有位址',
    'copyAll': '複製全部',
    'ascending': '升冪（從小到大）',
  },
  AppLanguage.en: <String, String>{
    'input': 'Address list',
    'hint': 'One per line, IPv4 / IPv6 / CIDR, # for comments',
    'result': 'Sorted',
    'summary': '{0} entries, {1} after de-duplication',
    'duplicates': '{0} duplicates removed',
    'invalid': '{0} lines unrecognised',
    'empty': 'No addresses yet',
    'copyAll': 'Copy all',
    'ascending': 'Ascending',
  },
};
