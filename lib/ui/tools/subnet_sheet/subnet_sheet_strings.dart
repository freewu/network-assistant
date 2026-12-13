import '../../../l10n/app_language.dart';
import '../widgets/tool_localization.dart';

/// 「子网速查表」页的文案。
const ToolStrings kSubnetSheetStrings = <AppLanguage, Map<String, String>>{
  AppLanguage.zhHans: <String, String>{
    'input': '参考地址',
    'ipHint': '例如 192.168.1.10',
    'table': '前缀速查',
    'prefix': '/前缀',
    'mask': '掩码',
    'network': '网段',
    'hosts': '主机数',
    'hint': '以输入地址为参照，列出各前缀对应的网段；点一行可复制该网段。',
    'copyAll': '复制全部',
  },
  AppLanguage.zhHant: <String, String>{
    'input': '參考位址',
    'ipHint': '例如 192.168.1.10',
    'table': '前綴速查',
    'prefix': '/前綴',
    'mask': '遮罩',
    'network': '網段',
    'hosts': '主機數',
    'hint': '以輸入位址為參照，列出各前綴對應的網段；點一行可複製該網段。',
    'copyAll': '複製全部',
  },
  AppLanguage.en: <String, String>{
    'input': 'Reference address',
    'ipHint': 'e.g. 192.168.1.10',
    'table': 'Prefix reference',
    'prefix': '/Prefix',
    'mask': 'Mask',
    'network': 'Network',
    'hosts': 'Hosts',
    'hint':
        'Networks for each prefix of the given address; tap a row to copy it.',
    'copyAll': 'Copy all',
  },
};
