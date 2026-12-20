import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「VLAN 隔离可视化」卡片的多语言文案。
const Map<AppLanguage, ToolText> kVlanVisualizerLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('VLAN 隔离可视化', '编排端口与 Trunk，划分广播域'),
  AppLanguage.zhHant: ToolText('VLAN 隔離視覺化', '編排連接埠與 Trunk，劃分廣播域'),
  AppLanguage.en: ToolText(
    'VLAN Isolation Visualizer',
    'Map ports and trunks into broadcast domains',
  ),
  AppLanguage.ja: ToolText('VLAN 分離ビジュアライザー', 'ポートとトランクを整理しブロードキャストドメインを可視化'),
  AppLanguage.es: ToolText(
    'Aislamiento VLAN',
    'Organiza puertos y troncales en dominios de difusión',
  ),
};
