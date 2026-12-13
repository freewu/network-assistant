import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「IP 子网计算器」卡片的多语言文案。
const Map<AppLanguage, ToolText> kIpCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('子网计算器', '网络地址、广播与可用主机一次算清'),
  AppLanguage.zhHant: ToolText('子網路計算器', '網路位址、廣播與可用主機一次算清'),
  AppLanguage.en: ToolText(
    'IP Subnet Calculator',
    'Network, broadcast and usable hosts',
  ),
  AppLanguage.ja: ToolText('サブネット計算', 'ネットワーク・ブロードキャスト・利用可能ホスト'),
  AppLanguage.es: ToolText(
    'Calculadora de subredes',
    'Red, broadcast y hosts utilizables',
  ),
};
