import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「MAC 地址厂商」卡片的多语言文案。
const Map<AppLanguage, ToolText> kMacVendorLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('MAC 地址厂商', '输入 MAC 查 IEEE 注册厂商与地址'),
  AppLanguage.zhHant: ToolText('MAC 位址廠商', '輸入 MAC 查 IEEE 註冊廠商與位址'),
  AppLanguage.en: ToolText(
    'MAC Vendor Lookup',
    'Identify IEEE vendor and address',
  ),
  AppLanguage.ja: ToolText('MAC ベンダー検索', 'IEEE 登録のベンダーと住所を検索'),
  AppLanguage.es: ToolText(
    'Fabricante por MAC',
    'Consulta el fabricante IEEE y su dirección',
  ),
};
