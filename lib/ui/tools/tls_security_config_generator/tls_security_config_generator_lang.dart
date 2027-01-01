import '../../../l10n/app_language.dart';
import '../tool_info.dart';

const Map<AppLanguage, ToolText>
kTlsSecurityConfigGeneratorLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'TLS 安全配置生成器',
    '为 Nginx / Apache 生成现代 TLS 配置，覆盖协议、套件、HSTS、OCSP、HTTP/2、mTLS 与验证命令',
  ),
  AppLanguage.zhHant: ToolText(
    'TLS 安全設定產生器',
    '為 Nginx / Apache 產生現代 TLS 設定，涵蓋協定、套件、HSTS、OCSP、HTTP/2、mTLS 與驗證命令',
  ),
  AppLanguage.en: ToolText(
    'TLS security config generator',
    'Generate modern Nginx / Apache TLS configs covering protocols, ciphers, HSTS, OCSP, HTTP/2, mTLS and verification commands',
  ),
  AppLanguage.ja: ToolText(
    'TLS セキュリティ設定ジェネレーター',
    'Nginx / Apache 向けの TLS 設定（プロトコル・暗号スイート・HSTS・OCSP・HTTP/2・mTLS）と検証コマンドを生成',
  ),
  AppLanguage.es: ToolText(
    'Generador de configuración TLS',
    'Genera configuración TLS moderna para Nginx / Apache con protocolos, cifrados, HSTS, OCSP, HTTP/2, mTLS y comandos de verificación',
  ),
};
