import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「文件系统配额估算」卡片的多语言文案。
const Map<AppLanguage, ToolText> kQuotaPlannerLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('文件系统配额估算', '按用户数与文件大小估算容量与 inode 缺口并生成配额命令'),
  AppLanguage.zhHant: ToolText('檔案系統配額估算', '依使用者數與檔案大小估算容量與 inode 缺口並產生配額指令'),
  AppLanguage.en: ToolText(
    'Filesystem Quota Planner',
    'Estimate capacity and inode gaps and generate quota commands',
  ),
  AppLanguage.ja: ToolText('ファイルシステム配額計算', 'ユーザー数とファイルサイズから容量と inode の不足を試算'),
  AppLanguage.es: ToolText(
    'Planificador de cuotas',
    'Estima capacidad e inodos y genera comandos de cuota',
  ),
};
