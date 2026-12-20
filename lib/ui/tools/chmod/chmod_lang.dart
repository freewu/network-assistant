import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「Chmod 权限」卡片的多语言文案。
const Map<AppLanguage, ToolText> kChmodLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('Chmod 权限', '勾选权限位实时生成 chmod 命令，支持数字与符号写法互转'),
  AppLanguage.zhHant: ToolText('Chmod 權限', '勾選權限位即時產生 chmod 命令，支援數字與符號寫法互轉'),
  AppLanguage.en: ToolText(
    'chmod Permissions',
    'Toggle permission bits to build chmod commands and convert modes',
  ),
  AppLanguage.ja: ToolText('chmod パーミッション', 'ビットを切り替えて chmod コマンドを生成・変換'),
  AppLanguage.es: ToolText(
    'Permisos chmod',
    'Genera comandos chmod y convierte modos numéricos y simbólicos',
  ),
};
