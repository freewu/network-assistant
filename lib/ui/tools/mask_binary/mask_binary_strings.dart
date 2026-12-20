import '../../../l10n/app_language.dart';
import '../widgets/tool_localization.dart';

/// 「掩码二进制可视化」页的文案。
const ToolStrings kMaskBinaryStrings = <AppLanguage, Map<String, String>>{
  AppLanguage.zhHans: <String, String>{
    'input': '输入 CIDR',
    'hint': '例如 192.168.1.10/24',
    'invalid': '无法解析 CIDR',
    'tip': '点击下方掩码位可切换前缀长度',
    'networkBits': '网络位',
    'hostBits': '主机位',
    'ipBinary': 'IP 二进制',
    'networkBinary': '网络二进制',
    'maskBinary': '掩码二进制',
    'bitTip': '点击位 {0} 设置为 /{1}',
  },
  AppLanguage.zhHant: <String, String>{
    'input': '輸入 CIDR',
    'hint': '例如 192.168.1.10/24',
    'invalid': '無法解析 CIDR',
    'tip': '點擊下方遮罩位可切換前綴長度',
    'networkBits': '網路位',
    'hostBits': '主機位',
    'ipBinary': 'IP 二進位',
    'networkBinary': '網路二進位',
    'maskBinary': '遮罩二進位',
    'bitTip': '點擊位 {0} 設定為 /{1}',
  },
  AppLanguage.en: <String, String>{
    'input': 'Enter CIDR',
    'hint': 'e.g. 192.168.1.10/24',
    'invalid': 'Cannot parse CIDR',
    'tip': 'Click a mask bit below to change the prefix length',
    'networkBits': 'Network bits',
    'hostBits': 'Host bits',
    'ipBinary': 'IP binary',
    'networkBinary': 'Network binary',
    'maskBinary': 'Mask binary',
    'bitTip': 'Click bit {0} to set /{1}',
  },
};
