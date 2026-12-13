import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「IP 归属地」卡片的多语言文案。
const Map<AppLanguage, ToolText> kIpGeoLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('IP 归属地', '国家、省市、运营商与 ASN 一查就知道'),
  AppLanguage.zhHant: ToolText('IP 歸屬地', '國家、省市、電信商與 ASN 一查就知道'),
  AppLanguage.en: ToolText(
    'IP Geolocation',
    'Country, city, ISP and ASN lookup',
  ),
  AppLanguage.ja: ToolText('IP 地理位置', '国・都市・ISP・ASN を検索'),
  AppLanguage.es: ToolText('Geolocalización IP', 'País, ciudad, ISP y ASN'),
};
