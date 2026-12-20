import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「htpasswd 生成」卡片的多语言文案。
const Map<AppLanguage, ToolText>
kHtpasswdGeneratorLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'htpasswd 生成',
    '离线生成 bcrypt / apr1 / SHA1 基础认证密码行',
  ),
  AppLanguage.zhHant: ToolText(
    'htpasswd 產生',
    '離線產生 bcrypt / apr1 / SHA1 基礎認證密碼行',
  ),
  AppLanguage.en: ToolText(
    'htpasswd Generator',
    'Generate bcrypt / apr1 / SHA1 HTTP basic auth lines offline',
  ),
  AppLanguage.ja: ToolText(
    'htpasswd ジェネレーター',
    'bcrypt / apr1 / SHA1 のベーシック認証行をオフライン生成',
  ),
  AppLanguage.es: ToolText(
    'Generador htpasswd',
    'Genera líneas de autenticación básica bcrypt / apr1 / SHA1 sin conexión',
  ),
};
