import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「IPAM 地址规划器」卡片的多语言文案。
const Map<AppLanguage, ToolText> kIpamLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('IPAM 地址规划器', '管理基础网段内的子网分配，检测重叠并寻找下一个可用子网'),
  AppLanguage.zhHant: ToolText('IPAM 位址規劃器', '管理基礎網段內的子網路分配，偵測重疊並尋找下一個可用子網路'),
  AppLanguage.en: ToolText(
    'IPAM Address Planner',
    'Manage subnet allocations, detect overlaps and find next free subnet',
  ),
  AppLanguage.ja: ToolText('IPAM アドレスプランナー', 'サブネット割当を管理し重複検出と次の空きサブネットを算出'),
  AppLanguage.es: ToolText(
    'Planificador IPAM',
    'Gestiona asignaciones, detecta solapamientos y busca la siguiente subred',
  ),
};
