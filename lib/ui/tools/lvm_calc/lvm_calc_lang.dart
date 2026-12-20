import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「LVM 规划计算器」卡片的多语言文案。
const Map<AppLanguage, ToolText> kLvmCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('LVM 规划计算器', '按磁盘与 PE 规划 VG 容量、拆分 LV 并生成创建命令'),
  AppLanguage.zhHant: ToolText('LVM 規劃計算器', '依磁碟與 PE 規劃 VG 容量、拆分 LV 並產生建立指令'),
  AppLanguage.en: ToolText(
    'LVM Planner',
    'Plan VG capacity by disks and PE, split LVs and generate commands',
  ),
  AppLanguage.ja: ToolText('LVM プランナー', 'ディスクと PE から VG 容量を計算し LV を分割、コマンドを生成'),
  AppLanguage.es: ToolText(
    'Planificador LVM',
    'Calcula capacidad del VG por discos y PE, divide LVs y genera comandos',
  ),
};
