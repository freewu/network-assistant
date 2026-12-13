import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「带宽换算」卡片的多语言文案。
const Map<AppLanguage, ToolText> kBandwidthLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('带宽换算', 'bps 与 B/s 互换，算清传输耗时'),
  AppLanguage.zhHant: ToolText('頻寬換算', 'bps 與 B/s 互換，算清傳輸耗時'),
  AppLanguage.en: ToolText(
    'Bandwidth Converter',
    'bps and B/s, plus transfer time',
  ),
  AppLanguage.ja: ToolText('帯域換算', 'bps と B/s の変換と転送時間'),
  AppLanguage.es: ToolText(
    'Conversor de ancho de banda',
    'bps y B/s, y tiempo de transferencia',
  ),
};
