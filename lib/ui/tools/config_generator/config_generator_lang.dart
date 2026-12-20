import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「路由配置生成」卡片的多语言文案。
const Map<AppLanguage, ToolText> kConfigGeneratorLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    '路由配置生成',
    '按厂商与类型生成 Cisco / 华为 / H3C 的路由器、交换机配置模板',
  ),
  AppLanguage.zhHant: ToolText(
    '路由設定產生',
    '依廠商與類型產生 Cisco / 華為 / H3C 的路由器、交換器設定範本',
  ),
  AppLanguage.en: ToolText(
    'Route Config Generator',
    'Generate Cisco / Huawei / H3C router and switch config templates',
  ),
  AppLanguage.ja: ToolText(
    'ルート設定生成',
    'Cisco / Huawei / H3C のルーター・スイッチ設定テンプレートを生成',
  ),
  AppLanguage.es: ToolText(
    'Generador de configuración de rutas',
    'Genera plantillas de configuración para Cisco, Huawei y H3C',
  ),
};
