import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「AS 号校验」卡片的多语言文案。
const Map<AppLanguage, ToolText> kAsCheckLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('AS 号校验', '校验 AS 号范围，区分公有/私有，附 BGP 配置'),
  AppLanguage.zhHant: ToolText('AS 號校驗', '校驗 AS 號範圍，區分公有/私有，附 BGP 設定'),
  AppLanguage.en: ToolText(
    'AS Number Check',
    'Validate AS ranges, public/private, with BGP config',
  ),
  AppLanguage.ja: ToolText('AS 番号チェック', 'AS 番号の範囲・種別を検証し BGP 設定例を生成'),
  AppLanguage.es: ToolText(
    'Verificador de AS',
    'Valida rangos AS, públicos/privados y genera config BGP',
  ),
};
