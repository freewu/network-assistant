import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「掩码互转」卡片的多语言文案。
const Map<AppLanguage, ToolText> kMaskToolLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('掩码互转', '掩码、反掩码、CIDR 三向转换'),
  AppLanguage.zhHant: ToolText('遮罩互轉', '遮罩、反遮罩、CIDR 三向轉換'),
  AppLanguage.en: ToolText(
    'Mask Converter',
    'Mask, wildcard and CIDR in one place',
  ),
  AppLanguage.ja: ToolText('マスク変換', 'マスク・ワイルドカード・CIDR を相互変換'),
  AppLanguage.es: ToolText('Conversor de máscaras', 'Máscara, comodín y CIDR'),
};
