import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「磁盘水位预估」卡片的多语言文案。
const Map<AppLanguage, ToolText> kDiskWatermarkLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('磁盘水位预估', '按当前使用量与日均增长推算达到水位线和写满的时间，反推扩容容量'),
  AppLanguage.zhHant: ToolText('磁碟水位預估', '依目前使用量與日均成長推算達到水位線和寫滿的時間，反推擴充容量'),
  AppLanguage.en: ToolText(
    'Disk Watermark Forecast',
    'Forecast when a volume reaches its watermark or fills up and size expansion',
  ),
  AppLanguage.ja: ToolText('ディスク水位予測', '使用量と増加率から水位到達・満杯時期と拡張容量を試算'),
  AppLanguage.es: ToolText(
    'Pronóstico de disco',
    'Estima cuándo alcanza el umbral o se llena y la ampliación necesaria',
  ),
};
