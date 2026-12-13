import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「DNS 查询」卡片的多语言文案。
const Map<AppLanguage, ToolText> kDnsLookupLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('DNS 查询', '走 DoH 查 A / AAAA / MX / TXT 记录'),
  AppLanguage.zhHant: ToolText('DNS 查詢', '走 DoH 查 A / AAAA / MX / TXT 記錄'),
  AppLanguage.en: ToolText(
    'DNS Lookup',
    'A / AAAA / MX / TXT records over DoH',
  ),
  AppLanguage.ja: ToolText('DNS 検索', 'DoH で A / AAAA / MX / TXT を引く'),
  AppLanguage.es: ToolText(
    'Consulta DNS',
    'Registros A / AAAA / MX / TXT por DoH',
  ),
};
