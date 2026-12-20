import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「CIDR 地址空间可视化」卡片的多语言文案。
const Map<AppLanguage, ToolText> kCidrVisualizerLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('CIDR 地址空间可视化', '把网段画成色块，一眼看出重叠与浪费'),
  AppLanguage.zhHant: ToolText('CIDR 位址空間視覺化', '把網段畫成色塊，一眼看出重疊與浪費'),
  AppLanguage.en: ToolText(
    'CIDR Address Space Visualizer',
    'Draw subnets as blocks and spot overlaps',
  ),
  AppLanguage.ja: ToolText('CIDR アドレス空間ビジュアライザー', 'サブネットを色ブロックで可視化し重複を発見'),
  AppLanguage.es: ToolText(
    'Espacio de direcciones CIDR',
    'Dibuja subredes como bloques y detecta solapamientos',
  ),
};
