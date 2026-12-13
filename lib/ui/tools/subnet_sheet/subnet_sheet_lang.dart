import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「子网速查表」卡片的多语言文案。
const Map<AppLanguage, ToolText> kSubnetSheetLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('子网速查表', '一个地址，看清所有前缀的网段'),
  AppLanguage.zhHant: ToolText('子網速查表', '一個位址，看清所有前綴的網段'),
  AppLanguage.en: ToolText(
    'Subnet Cheat Sheet',
    'Every prefix for one address',
  ),
  AppLanguage.ja: ToolText('サブネット早見表', '1 つのアドレスで全プレフィックスを確認'),
  AppLanguage.es: ToolText(
    'Tabla de subredes',
    'Todos los prefijos para una IP',
  ),
};
