import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「报文头部可视化」卡片的多语言文案。
const Map<AppLanguage, ToolText> kPacketHeaderLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('报文头部可视化', '逐字段拆解 IPv4/TCP/UDP 头部并实时计算校验和'),
  AppLanguage.zhHant: ToolText('封包標頭視覺化', '逐欄位拆解 IPv4/TCP/UDP 標頭並即時計算校驗和'),
  AppLanguage.en: ToolText(
    'Packet Header Visualizer',
    'Break down IPv4/TCP/UDP headers with live checksums',
  ),
  AppLanguage.ja: ToolText('パケットヘッダビジュアライザー', 'IPv4/TCP/UDP ヘッダを分解しチェックサムを計算'),
  AppLanguage.es: ToolText(
    'Cabeceras de paquete',
    'Desglosa cabeceras IPv4/TCP/UDP con checksum en vivo',
  ),
};
