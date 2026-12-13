import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「带宽时延」卡片的多语言文案。
const Map<AppLanguage, ToolText> kBdpLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('带宽时延', 'BDP = 带宽 × RTT，窗口该开多大'),
  AppLanguage.zhHant: ToolText('頻寬時延', 'BDP = 頻寬 × RTT，視窗該開多大'),
  AppLanguage.en: ToolText(
    'Bandwidth-Delay',
    'BDP = bandwidth × RTT, window sizing',
  ),
  AppLanguage.ja: ToolText('帯域遅延積', 'BDP = 帯域 × RTT、ウィンドウ設計'),
  AppLanguage.es: ToolText(
    'Ancho de banda-retardo',
    'BDP = ancho de banda × RTT',
  ),
};
