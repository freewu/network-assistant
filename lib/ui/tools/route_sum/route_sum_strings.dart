import '../../../l10n/app_language.dart';
import '../widgets/tool_localization.dart';

/// 「路由汇总」页的文案。
const ToolStrings kRouteSumStrings = <AppLanguage, Map<String, String>>{
  AppLanguage.zhHans: <String, String>{
    'input': '路由明细',
    'hint': '一行一个网段，支持 # 注释',
    'result': '汇总结果',
    'summaryRoute': '汇总路由',
    'collapse': '精简后的条目',
    'exact': '正好覆盖全部明细，没有多余地址',
    'notExact': '汇总会多带 {0} 个地址（可用明细代替）',
    'invalid': '{0} 行无法识别',
    'empty': '还没有可汇总的网段',
    'detail': '明细',
    'copyAll': '复制汇总',
    'note': '汇总按最长公共前缀计算，要求明细尽量连续；不连续时会多带地址。',
  },
  AppLanguage.zhHant: <String, String>{
    'input': '路由明細',
    'hint': '一行一個網段，支援 # 註解',
    'result': '彙總結果',
    'summaryRoute': '彙總路由',
    'collapse': '精簡後的條目',
    'exact': '正好覆蓋全部明細，沒有多餘位址',
    'notExact': '彙總會多帶 {0} 個位址（可用明細代替）',
    'invalid': '{0} 行無法識別',
    'empty': '還沒有可彙總的網段',
    'detail': '明細',
    'copyAll': '複製彙總',
    'note': '彙總按最長共同前綴計算，要求明細盡量連續；不連續時會多帶位址。',
  },
  AppLanguage.en: <String, String>{
    'input': 'Route entries',
    'hint': 'One CIDR per line, # for comments',
    'result': 'Summary',
    'summaryRoute': 'Summary route',
    'collapse': 'Collapsed entries',
    'exact': 'Covers exactly the given routes',
    'notExact': 'The summary also covers {0} extra addresses',
    'invalid': '{0} lines unrecognised',
    'empty': 'No routes to summarise yet',
    'detail': 'Entries',
    'copyAll': 'Copy summary',
    'note':
        'The summary is the longest common prefix; contiguous entries summarise cleanly.',
  },
};
