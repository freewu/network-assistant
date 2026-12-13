import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「IPv6 工具」卡片的多语言文案。
const Map<AppLanguage, ToolText> kIpv6ToolLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('IPv6 子网工具', '压缩、展开、网段与接口标识'),
  AppLanguage.zhHant: ToolText('IPv6 子網工具', '壓縮、展開、網段與介面識別碼'),
  AppLanguage.en: ToolText(
    'IPv6 Tool',
    'Compress, expand, subnet and interface ID',
  ),
  AppLanguage.ja: ToolText('IPv6 ツール', '圧縮・展開・サブネット・インターフェース ID'),
  AppLanguage.es: ToolText(
    'Herramienta IPv6',
    'Comprimir, expandir y subredes',
  ),
};
