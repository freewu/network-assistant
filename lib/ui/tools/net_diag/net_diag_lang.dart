import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「网络诊断」卡片的多语言文案。
const Map<AppLanguage, ToolText> kNetDiagLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('网络诊断', 'TCP 探测、端口扫描与下载测速'),
  AppLanguage.zhHant: ToolText('網路診斷', 'TCP 探測、連接埠掃描與下載測速'),
  AppLanguage.en: ToolText(
    'Network Diagnostics',
    'TCP probe, port scan and speed test',
  ),
  AppLanguage.ja: ToolText('ネットワーク診断', 'TCP 疎通・ポートスキャン・速度測定'),
  AppLanguage.es: ToolText(
    'Diagnóstico de red',
    'Sonda TCP, escaneo de puertos y velocidad',
  ),
};
