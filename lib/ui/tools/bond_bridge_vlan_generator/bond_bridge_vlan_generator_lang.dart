import '../../../l10n/app_language.dart';
import '../tool_info.dart';

const Map<AppLanguage, ToolText>
kNetBondBridgeVlanGeneratorLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    '网卡 Bond / Bridge / VLAN 配置生成',
    '组合生成 Bond、Bridge 与 VLAN 配置，支持 nmcli / netplan / ifcfg / systemd-networkd 四种后端与风险提示',
  ),
  AppLanguage.zhHant: ToolText(
    '網卡 Bond / Bridge / VLAN 設定產生器',
    '組合產生 Bond、Bridge 與 VLAN 設定，支援 nmcli / netplan / ifcfg / systemd-networkd 四種後端與風險提示',
  ),
  AppLanguage.en: ToolText(
    'Bond / Bridge / VLAN config generator',
    'Compose Bond, Bridge and VLAN configs with nmcli, netplan, ifcfg and systemd-networkd output plus risk hints',
  ),
  AppLanguage.ja: ToolText(
    'NIC Bond / Bridge / VLAN 設定ジェネレーター',
    'Bond・Bridge・VLAN を組み合わせた設定を nmcli / netplan / ifcfg / systemd-networkd 形式で生成',
  ),
  AppLanguage.es: ToolText(
    'Generador Bond / Bridge / VLAN',
    'Genera configuraciones de Bond, Bridge y VLAN en formatos nmcli, netplan, ifcfg y systemd-networkd',
  ),
};
