import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「子网划分」卡片的多语言文案。
const Map<AppLanguage, ToolText> kSubnetSplitLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('子网划分', '一个大网段拆成等长子网'),
  AppLanguage.zhHant: ToolText('子網劃分', '一個大網段拆成等長子網'),
  AppLanguage.en: ToolText(
    'Subnet Splitter',
    'Split a network into equal subnets',
  ),
  AppLanguage.ja: ToolText('サブネット分割', '大きなネットワークを等分'),
  AppLanguage.es: ToolText(
    'División de subredes',
    'Divide una red en subredes iguales',
  ),
};
