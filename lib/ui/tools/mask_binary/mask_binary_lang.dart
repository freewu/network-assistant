import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「掩码二进制可视化」卡片的多语言文案。
const Map<AppLanguage, ToolText> kMaskBinaryLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('掩码二进制可视化', '把 CIDR 展开成 32 位色块，点任意位改前缀'),
  AppLanguage.zhHant: ToolText('遮罩二進位視覺化', '把 CIDR 展開成 32 位色塊，點任意位改前綴'),
  AppLanguage.en: ToolText(
    'Mask Binary Visualizer',
    'Expand a CIDR into 32 bits; tap to change the prefix',
  ),
  AppLanguage.ja: ToolText('マスク2進数ビジュアライザー', 'CIDR を 32 ビットに展開してプレフィックスを変更'),
  AppLanguage.es: ToolText(
    'Máscara en binario',
    'Expande un CIDR en 32 bits y cambia el prefijo',
  ),
};
