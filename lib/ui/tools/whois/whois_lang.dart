import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「WHOIS 查询」卡片的多语言文案。
const Map<AppLanguage, ToolText> kWhoisLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('WHOIS 查询', '域名注册商、状态与到期时间'),
  AppLanguage.zhHant: ToolText('WHOIS 查詢', '網域註冊商、狀態與到期時間'),
  AppLanguage.en: ToolText(
    'WHOIS Lookup',
    'Registrar, status and expiry dates',
  ),
  AppLanguage.ja: ToolText('WHOIS 検索', '登録業者・状態・有効期限'),
  AppLanguage.es: ToolText('Consulta WHOIS', 'Registrador, estado y caducidad'),
};
