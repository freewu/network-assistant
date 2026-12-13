import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「MAC 地址处理」卡片的多语言文案。
const Map<AppLanguage, ToolText> kMacToolLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('MAC 地址转换', '多种写法互换，顺带算 EUI-64'),
  AppLanguage.zhHant: ToolText('MAC 位址轉換', '多種寫法互換，順便算 EUI-64'),
  AppLanguage.en: ToolText('MAC Address Tool', 'Format conversion and EUI-64'),
  AppLanguage.ja: ToolText('MAC アドレス変換', '書式変換と EUI-64 生成'),
  AppLanguage.es: ToolText('Conversor de MAC', 'Formatos y EUI-64'),
};
