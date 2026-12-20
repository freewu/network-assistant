import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「lsblk 解析器」卡片的多语言文案。
const Map<AppLanguage, ToolText> kLsblkParserLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('lsblk 解析器', '还原磁盘分区结构，标出未挂载/未格式化设备并给出命令'),
  AppLanguage.zhHant: ToolText('lsblk 解析器', '還原磁碟分割結構，標出未掛載/未格式化裝置並給出指令'),
  AppLanguage.en: ToolText(
    'lsblk Parser',
    'Visualize disk layout, flag unmounted or unformatted devices, and suggest commands',
  ),
  AppLanguage.ja: ToolText(
    'lsblk パーサー',
    'ディスク構成を復元し、未マウント・未フォーマットを検出してコマンドを提示',
  ),
  AppLanguage.es: ToolText(
    'Analizador lsblk',
    'Reconstruye la estructura de discos y detecta dispositivos sin montar o formatear',
  ),
};
