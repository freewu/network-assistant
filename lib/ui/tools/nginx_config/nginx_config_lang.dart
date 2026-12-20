import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「nginx 配置生成器」卡片的多语言文案。
const Map<AppLanguage, ToolText> kNginxConfigLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('nginx 配置生成器', '按场景生成站点 vhost 配置与部署命令'),
  AppLanguage.zhHant: ToolText('nginx 設定產生器', '按場景產生站點 vhost 設定與部署指令'),
  AppLanguage.en: ToolText(
    'nginx Config Generator',
    'Generate vhost configs and deploy commands for common scenarios',
  ),
  AppLanguage.ja: ToolText('nginx 設定ジェネレーター', 'シナリオ別に vhost 設定とデプロイコマンドを生成'),
  AppLanguage.es: ToolText(
    'Generador de configuración nginx',
    'Genera configuraciones vhost y comandos de despliegue por escenario',
  ),
};
