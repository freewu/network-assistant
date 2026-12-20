import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「sshd_config 生成器」卡片的多语言文案。
const Map<AppLanguage, ToolText> kSshdGenLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('sshd_config 生成器', '按安全基线生成 sshd 配置片段与校验重载命令'),
  AppLanguage.zhHant: ToolText('sshd_config 產生器', '按安全基線產生 sshd 設定片段與校驗重載指令'),
  AppLanguage.en: ToolText(
    'sshd_config Generator',
    'Generate hardened sshd_config snippets with validation and reload commands',
  ),
  AppLanguage.ja: ToolText(
    'sshd_config ジェネレーター',
    'セキュリティ基準に沿った sshd 設定断片と検証・再読み込みコマンドを生成',
  ),
  AppLanguage.es: ToolText(
    'Generador de sshd_config',
    'Genera fragmentos sshd_config seguros con validación y comandos de recarga',
  ),
};
