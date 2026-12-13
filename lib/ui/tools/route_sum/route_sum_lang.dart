import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「路由汇总」卡片的多语言文案。
const Map<AppLanguage, ToolText> kRouteSumLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('路由汇总', '多条明细合成一条汇总路由'),
  AppLanguage.zhHant: ToolText('路由彙總', '多條明細合成一條彙總路由'),
  AppLanguage.en: ToolText(
    'Route Summarization',
    'Combine routes into one summary',
  ),
  AppLanguage.ja: ToolText('ルート集約', '複数の経路を 1 つに集約'),
  AppLanguage.es: ToolText(
    'Sumarización de rutas',
    'Combina rutas en un resumen',
  ),
};
