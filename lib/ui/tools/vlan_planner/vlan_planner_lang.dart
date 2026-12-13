import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「VLAN 地址规划」卡片的多语言文案。
const Map<AppLanguage, ToolText> kVlanPlannerLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('VLAN 地址规划', '按主机数切分子网，配好网关'),
  AppLanguage.zhHant: ToolText('VLAN 位址規劃', '按主機數切分子網，配好閘道'),
  AppLanguage.en: ToolText(
    'VLAN Address Planner',
    'Subnets and gateways per VLAN',
  ),
  AppLanguage.ja: ToolText('VLAN アドレス設計', 'ホスト数からサブネットとゲートウェイを算出'),
  AppLanguage.es: ToolText(
    'Planificador VLAN',
    'Subredes y puertas de enlace por VLAN',
  ),
};
