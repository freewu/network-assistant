import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「路由优先级」卡片的多语言文案。
const Map<AppLanguage, ToolText> kRoutePriorityLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('路由优先级', '华为优先级 / 思科 AD 对照表'),
  AppLanguage.zhHant: ToolText('路由優先級', '華為優先級 / 思科 AD 對照表'),
  AppLanguage.en: ToolText(
    'Administrative Distance',
    'Huawei preference vs Cisco AD',
  ),
  AppLanguage.ja: ToolText('ルート優先度', 'Huawei と Cisco の距離比較'),
  AppLanguage.es: ToolText(
    'Distancia administrativa',
    'Preferencia Huawei y AD Cisco',
  ),
};
