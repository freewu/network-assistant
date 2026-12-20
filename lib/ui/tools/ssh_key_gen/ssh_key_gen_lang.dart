import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「SSH 密钥生成器」卡片的多语言文案。
const Map<AppLanguage, ToolText> kSshKeyGenLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'SSH 密钥生成器',
    '本地生成 Ed25519 / RSA / ECDSA 密钥对与 SHA256 指纹',
  ),
  AppLanguage.zhHant: ToolText(
    'SSH 金鑰產生器',
    '本機產生 Ed25519 / RSA / ECDSA 金鑰對與 SHA256 指紋',
  ),
  AppLanguage.en: ToolText(
    'SSH Key Generator',
    'Generate Ed25519 / RSA / ECDSA key pairs and SHA256 fingerprints locally',
  ),
  AppLanguage.ja: ToolText(
    'SSH キー生成ツール',
    'Ed25519 / RSA / ECDSA のキーペアと SHA256 フィンガープリントをローカル生成',
  ),
  AppLanguage.es: ToolText(
    'Generador de claves SSH',
    'Genera pares Ed25519 / RSA / ECDSA y huellas SHA256 localmente',
  ),
};
