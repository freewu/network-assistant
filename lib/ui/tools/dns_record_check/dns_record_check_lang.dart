import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「DNS 记录校验器」卡片的多语言文案。
const Map<AppLanguage, ToolText> kDnsRecordCheckLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('DNS 记录校验器', '校验 zone 记录格式，发现 CNAME 冲突与重复'),
  AppLanguage.zhHant: ToolText('DNS 記錄校驗器', '校驗 zone 記錄格式，發現 CNAME 衝突與重複'),
  AppLanguage.en: ToolText(
    'DNS Record Checker',
    'Validate zone records, spot CNAME conflicts and duplicates',
  ),
  AppLanguage.ja: ToolText('DNS レコードチェッカー', 'ゾーン記録の形式・CNAME 競合・重複を検証'),
  AppLanguage.es: ToolText(
    'Verificador de registros DNS',
    'Valida registros de zona y detecta conflictos CNAME y duplicados',
  ),
};
