import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「RAID 容量计算器」卡片的多语言文案。
const Map<AppLanguage, ToolText> kRaidCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('RAID 容量计算器', '计算各 RAID 级别可用容量、冗余开销与容错能力'),
  AppLanguage.zhHant: ToolText('RAID 容量計算器', '計算各 RAID 級別可用容量、冗餘開銷與容錯能力'),
  AppLanguage.en: ToolText(
    'RAID Capacity Calculator',
    'Calculate usable capacity, overhead and tolerance per RAID level',
  ),
  AppLanguage.ja: ToolText('RAID 容量計算', 'RAID レベル別の有効容量・冗長オーバーヘッド・耐障害性を計算'),
  AppLanguage.es: ToolText(
    'Calculadora de capacidad RAID',
    'Calcula capacidad útil, sobrecarga y tolerancia por nivel RAID',
  ),
};
