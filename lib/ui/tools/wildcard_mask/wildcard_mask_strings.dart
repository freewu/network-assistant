import '../../../l10n/app_language.dart';
import '../widgets/tool_localization.dart';

/// 「通配符掩码计算器」页的文案。
const ToolStrings kWildcardMaskStrings = <AppLanguage, Map<String, String>>{
  AppLanguage.zhHans: <String, String>{
    'input': '输入掩码 / 通配符 / 前缀',
    'hint': '例如 24、255.255.255.0 或 0.0.0.255',
    'invalid': '无法识别该掩码（非连续 1/0），请输入合法的 CIDR 前缀或点分掩码',
    'kind': '识别类型',
    'kindPrefix': '前缀 (CIDR)',
    'kindMask': '子网掩码 (mask)',
    'kindWildcard': '通配符 (wildcard)',
    'maskBinary': '掩码二进制',
    'wildcardBinary': '通配符二进制',
    'presets': '快速示例',
  },
  AppLanguage.zhHant: <String, String>{
    'input': '輸入遮罩 / 萬用字元 / 前綴',
    'hint': '例如 24、255.255.255.0 或 0.0.0.255',
    'invalid': '無法識別該遮罩（非連續 1/0），請輸入合法的 CIDR 前綴或點分遮罩',
    'kind': '識別類型',
    'kindPrefix': '前綴 (CIDR)',
    'kindMask': '子網路遮罩 (mask)',
    'kindWildcard': '萬用字元 (wildcard)',
    'maskBinary': '遮罩二進位',
    'wildcardBinary': '萬用字元二進位',
    'presets': '快速範例',
  },
  AppLanguage.en: <String, String>{
    'input': 'Enter mask / wildcard / prefix',
    'hint': 'e.g. 24, 255.255.255.0 or 0.0.0.255',
    'invalid':
        'Unrecognized mask (not contiguous 1/0). Enter a valid CIDR prefix or dotted mask.',
    'kind': 'Detected type',
    'kindPrefix': 'Prefix (CIDR)',
    'kindMask': 'Subnet mask',
    'kindWildcard': 'Wildcard mask',
    'maskBinary': 'Mask binary',
    'wildcardBinary': 'Wildcard binary',
    'presets': 'Quick examples',
  },
};
