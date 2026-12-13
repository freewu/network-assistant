import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「IP 排序去重」卡片的多语言文案。
const Map<AppLanguage, ToolText> kIpSortLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('IP 排序去重', '粘贴一列地址，按数值排好'),
  AppLanguage.zhHant: ToolText('IP 排序去重', '貼上一列位址，按數值排好'),
  AppLanguage.en: ToolText('IP Sorter', 'Sort and de-duplicate address lists'),
  AppLanguage.ja: ToolText('IP 並べ替え', 'アドレス一覧を数値順に整列'),
  AppLanguage.es: ToolText('Ordenar IP', 'Ordena y elimina duplicados'),
};
