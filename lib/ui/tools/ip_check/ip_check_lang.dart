import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「IP 地址属性」卡片的多语言文案。
const Map<AppLanguage, ToolText> kIpCheckLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('IP 属性判断', '私网、回环、组播一次看清'),
  AppLanguage.zhHant: ToolText('IP 屬性判斷', '私網、迴路、群播一次看清'),
  AppLanguage.en: ToolText(
    'IP Address Inspector',
    'Private, loopback, multicast at a glance',
  ),
  AppLanguage.ja: ToolText('IP アドレス判定', 'プライベート・ループバック・マルチキャスト'),
  AppLanguage.es: ToolText('Inspector de IP', 'Privada, loopback, multicast'),
};
