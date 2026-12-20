import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「Sysctl 参数生成器」卡片的多语言文案。
const Map<AppLanguage, ToolText> kSysctlGenLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'Sysctl 参数生成器',
    '按场景挑选内核参数，生成 sysctl.d 配置与 sysctl -w 命令',
  ),
  AppLanguage.zhHant: ToolText(
    'Sysctl 參數產生器',
    '依情境挑選核心參數，產生 sysctl.d 設定與 sysctl -w 指令',
  ),
  AppLanguage.en: ToolText(
    'Sysctl Generator',
    'Pick kernel parameters by scenario and generate sysctl.d config and commands',
  ),
  AppLanguage.ja: ToolText('Sysctl パラメータ生成', 'シナリオ別にカーネルパラメータを選び設定とコマンドを生成'),
  AppLanguage.es: ToolText(
    'Generador Sysctl',
    'Elige parámetros del kernel y genera configuración y comandos',
  ),
};
