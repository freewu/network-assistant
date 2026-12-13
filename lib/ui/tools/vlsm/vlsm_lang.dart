import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「VLSM 规划」卡片的多语言文案。
const Map<AppLanguage, ToolText> kVlsmLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('VLSM 规划', '按需求大小从大到小分地址段'),
  AppLanguage.zhHant: ToolText('VLSM 規劃', '按需求大小從大到小分配位址段'),
  AppLanguage.en: ToolText('VLSM Planner', 'Allocate subnets largest-first'),
  AppLanguage.ja: ToolText('VLSM 設計', '大きい要件から順に割り当て'),
  AppLanguage.es: ToolText(
    'Planificador VLSM',
    'Asigna subredes de mayor a menor',
  ),
};
