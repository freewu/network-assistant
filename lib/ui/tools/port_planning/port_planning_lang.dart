import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「端口规划表生成」卡片的多语言文案。
const Map<AppLanguage, ToolText> kPortPlanningLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    '端口规划表生成',
    '按服务、协议、端口范围、节点与暴露范围整理端口规划，自动检测端口冲突与公网高危暴露，导出 Markdown / CSV',
  ),
  AppLanguage.zhHant: ToolText(
    '連接埠規劃表產生',
    '按服務、協定、連接埠範圍、節點與暴露範圍整理連接埠規劃，自動偵測連接埠衝突與公網高危暴露，匯出 Markdown / CSV',
  ),
  AppLanguage.en: ToolText(
    'Port planning table generator',
    'Organize port plans by service, protocol, port range, node and exposure scope; detect conflicts and public exposure risks; export Markdown / CSV',
  ),
  AppLanguage.ja: ToolText(
    'ポート計画表ジェネレーター',
    'サービス・プロトコル・ポート範囲・ノード・公開範囲でポート計画を整理し、競合と公開リスクを検出して Markdown / CSV を出力',
  ),
  AppLanguage.es: ToolText(
    'Generador de tabla de planificación de puertos',
    'Organiza el plan de puertos por servicio, protocolo, rango, nodo y exposición; detecta conflictos y riesgos públicos; exporta Markdown / CSV',
  ),
};
