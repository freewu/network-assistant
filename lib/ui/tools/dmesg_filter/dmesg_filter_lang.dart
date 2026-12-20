import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「dmesg 关键字过滤」卡片的多语言文案。
const Map<AppLanguage, ToolText> kDmesgFilterLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'dmesg 关键字过滤',
    '粘贴内核日志按 OOM、IO 错误、链路抖动筛选并生成过滤命令',
  ),
  AppLanguage.zhHant: ToolText(
    'dmesg 關鍵字過濾',
    '貼上核心日誌依 OOM、IO 錯誤、鏈路抖動篩選並產生過濾指令',
  ),
  AppLanguage.en: ToolText(
    'dmesg Keyword Filter',
    'Filter and highlight kernel logs by OOM, IO errors and link flaps',
  ),
  AppLanguage.ja: ToolText(
    'dmesg キーワードフィルタ',
    'カーネルログを OOM や IO エラーなどで絞り込み、コマンドを生成',
  ),
  AppLanguage.es: ToolText(
    'Filtro de palabras dmesg',
    'Filtra y resalta registros del kernel y genera comandos',
  ),
};
