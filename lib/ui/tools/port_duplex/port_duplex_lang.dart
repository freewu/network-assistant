import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「端口速率双工看板」卡片的多语言文案。
const Map<AppLanguage, ToolText> kPortDuplexLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('端口速率双工看板', '标出半双工与速率不匹配端口'),
  AppLanguage.zhHant: ToolText('連接埠速率雙工看板', '標出半雙工與速率不匹配連接埠'),
  AppLanguage.en: ToolText(
    'Port Speed & Duplex Board',
    'Flag half-duplex and speed-mismatched ports',
  ),
  AppLanguage.ja: ToolText('ポート速度・デュプレックスボード', '半二重と速度不一致のポートを検出'),
  AppLanguage.es: ToolText(
    'Panel de velocidad y dúplex',
    'Marca puertos half-duplex y con velocidad incorrecta',
  ),
};
