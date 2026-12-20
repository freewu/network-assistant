import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「路由路径绘图器」卡片的多语言文案。
const Map<AppLanguage, ToolText> kRouteDrawLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('路由路径绘图器', '按路由表画出转发路径，演示最长前缀匹配'),
  AppLanguage.zhHant: ToolText('路由路徑繪圖器', '按路由表畫出轉發路徑，展示最長前綴匹配'),
  AppLanguage.en: ToolText(
    'Route Path Drawer',
    'Draw forwarding paths and longest-prefix match',
  ),
  AppLanguage.ja: ToolText('ルートパス描画', 'ルーティングテーブルから転送経路を描画'),
  AppLanguage.es: ToolText(
    'Trazador de rutas',
    'Dibuja la ruta de reenvío con coincidencia de prefijo más largo',
  ),
};
