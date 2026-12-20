import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「子网比特可视化」卡片的多语言文案。
const Map<AppLanguage, ToolText> kSubnetBitsLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('子网比特可视化', '逐比特展示 IPv4/IPv6 地址，网络位分色'),
  AppLanguage.zhHant: ToolText('子網位元視覺化', '逐位元展示 IPv4/IPv6 位址，網路位分色'),
  AppLanguage.en: ToolText(
    'Subnet Bits Visualizer',
    'Every bit of an IPv4/IPv6 address, network bits highlighted',
  ),
  AppLanguage.ja: ToolText('サブネットビットビジュアライザー', 'IPv4/IPv6 アドレスを 1 ビットずつ表示'),
  AppLanguage.es: ToolText(
    'Bits de subred',
    'Visualiza cada bit de una dirección IPv4/IPv6',
  ),
};
