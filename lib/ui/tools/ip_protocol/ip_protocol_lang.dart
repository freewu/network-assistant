import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「IP 协议号」卡片的多语言文案。
const Map<AppLanguage, ToolText> kIpProtocolLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('IP 协议号', 'TCP 6、UDP 17、ICMP 1…'),
  AppLanguage.zhHant: ToolText('IP 協定號', 'TCP 6、UDP 17、ICMP 1…'),
  AppLanguage.en: ToolText('IP Protocol Numbers', 'TCP 6, UDP 17, ICMP 1…'),
  AppLanguage.ja: ToolText('IP プロトコル番号', 'TCP 6、UDP 17、ICMP 1…'),
  AppLanguage.es: ToolText('Protocolos IP', 'TCP 6, UDP 17, ICMP 1…'),
};
