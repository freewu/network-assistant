import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「MTU 分片可视化」卡片的多语言文案。
const Map<AppLanguage, ToolText> kMtuFragmentLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('MTU 分片可视化', '设定 MTU 与报文大小，演示 IPv4 分片与 DF 置位'),
  AppLanguage.zhHant: ToolText('MTU 分片視覺化', '設定 MTU 與封包大小，展示 IPv4 分片與 DF 設定'),
  AppLanguage.en: ToolText(
    'MTU Fragmentation Visualizer',
    'Simulate IPv4 fragmentation and the DF flag',
  ),
  AppLanguage.ja: ToolText('MTU フラグメンテーション可視化', 'MTU とパケット長から IPv4 分片をシミュレート'),
  AppLanguage.es: ToolText(
    'Fragmentación MTU',
    'Simula la fragmentación IPv4 y el bit DF',
  ),
};
