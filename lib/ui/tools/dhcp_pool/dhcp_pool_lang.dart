import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「DHCP 地址池」卡片的多语言文案。
const Map<AppLanguage, ToolText> kDhcpPoolLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('DHCP 地址池', '扣掉静态地址，顺手生成配置'),
  AppLanguage.zhHant: ToolText('DHCP 位址池', '扣掉靜態位址，順手產生設定'),
  AppLanguage.en: ToolText(
    'DHCP Pool Planner',
    'Excludes static hosts, emits config',
  ),
  AppLanguage.ja: ToolText('DHCP プール設計', '固定 IP を除いて設定を生成'),
  AppLanguage.es: ToolText(
    'Planificador DHCP',
    'Excluye IP fijas y genera configuración',
  ),
};
