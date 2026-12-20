import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「Umask 与文件权限计算器」卡片的多语言文案。
const Map<AppLanguage, ToolText> kUmaskCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'Umask 与文件权限计算器',
    'umask 与默认权限换算、八进制与 rwx 符号互转并生成 chmod 命令',
  ),
  AppLanguage.zhHant: ToolText(
    'Umask 與檔案權限計算器',
    'umask 與預設權限換算、八進位與 rwx 符號互轉並產生 chmod 指令',
  ),
  AppLanguage.en: ToolText(
    'Umask & Permission Calculator',
    'Convert umask to default permissions, swap octal/rwx and build chmod commands',
  ),
  AppLanguage.ja: ToolText(
    'Umask・権限計算機',
    'umask と既定権限の換算、8進数と rwx の相互変換と chmod 生成',
  ),
  AppLanguage.es: ToolText(
    'Calculadora umask',
    'Convierte umask a permisos, octal ↔ rwx y comandos chmod',
  ),
};
