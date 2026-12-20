import '../../../l10n/app_language.dart';
import '../widgets/tool_localization.dart';

/// 「子网比特可视化」页的文案。
const ToolStrings kSubnetBitsStrings = <AppLanguage, Map<String, String>>{
  AppLanguage.zhHans: <String, String>{
    'input': '输入 IPv4/IPv6 地址（可带前缀）',
    'hint': '192.168.1.10/24 或 2001:db8::1/64',
    'invalid': '无法解析该地址，请输入合法 IPv4 或 IPv6 地址',
    'address': '地址',
    'totalBits': '总位数',
    'split': '网络位 / 主机位',
    'networkBits': '网络位',
    'hostBits': '主机位',
    'addressBinary': '地址二进制',
    'networkBinary': '网络二进制',
    'samples': '快速示例',
    'bitOf': '第 {0} 位',
  },
  AppLanguage.zhHant: <String, String>{
    'input': '輸入 IPv4/IPv6 位址（可帶前綴）',
    'hint': '192.168.1.10/24 或 2001:db8::1/64',
    'invalid': '無法解析該位址，請輸入合法 IPv4 或 IPv6 位址',
    'address': '位址',
    'totalBits': '總位數',
    'split': '網路位 / 主機位',
    'networkBits': '網路位',
    'hostBits': '主機位',
    'addressBinary': '位址二進位',
    'networkBinary': '網路二進位',
    'samples': '快速範例',
    'bitOf': '第 {0} 位',
  },
  AppLanguage.en: <String, String>{
    'input': 'Enter IPv4/IPv6 address (prefix optional)',
    'hint': '192.168.1.10/24 or 2001:db8::1/64',
    'invalid': 'Cannot parse the address. Enter a valid IPv4 or IPv6 address.',
    'address': 'Address',
    'totalBits': 'Total bits',
    'split': 'Network / Host bits',
    'networkBits': 'Network bits',
    'hostBits': 'Host bits',
    'addressBinary': 'Address binary',
    'networkBinary': 'Network binary',
    'samples': 'Quick examples',
    'bitOf': 'bit #{0}',
  },
};
