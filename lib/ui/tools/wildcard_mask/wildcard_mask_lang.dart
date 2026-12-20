import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「通配符掩码计算器」卡片的多语言文案。
const Map<AppLanguage, ToolText> kWildcardMaskLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('通配符掩码计算器', '掩码、通配符、CIDR 互转与连续性校验'),
  AppLanguage.zhHant: ToolText('萬用字元遮罩計算器', '遮罩、萬用字元、CIDR 互轉與連續性校驗'),
  AppLanguage.en: ToolText(
    'Wildcard Mask Calculator',
    'Convert mask, wildcard and CIDR with contiguity checks',
  ),
  AppLanguage.ja: ToolText('ワイルドカードマスク計算', 'マスク・ワイルドカード・CIDR を相互変換'),
  AppLanguage.es: ToolText(
    'Calculadora de máscara comodín',
    'Convierte máscara, comodín y CIDR',
  ),
};
