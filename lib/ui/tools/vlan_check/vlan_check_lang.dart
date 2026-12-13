import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「VLAN ID 校验」卡片的多语言文案。
const Map<AppLanguage, ToolText> kVlanCheckLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('VLAN ID 校验', '1 ~ 4094 哪些能用一查就懂'),
  AppLanguage.zhHant: ToolText('VLAN ID 檢核', '1 ~ 4094 哪些能用一查就懂'),
  AppLanguage.en: ToolText('VLAN ID Checker', 'What 1 - 4094 really means'),
  AppLanguage.ja: ToolText('VLAN ID チェック', '1 ~ 4094 の扱いを確認'),
  AppLanguage.es: ToolText('Comprobador de VLAN', 'Qué significa 1 - 4094'),
};
