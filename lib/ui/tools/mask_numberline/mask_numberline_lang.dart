import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「掩码数轴可视化」卡片的多语言文案。
const Map<AppLanguage, ToolText> kMaskNumberlineLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('掩码数轴可视化', '数轴上演示掩码连续 1 位如何切分子网'),
  AppLanguage.zhHant: ToolText('遮罩數軸視覺化', '數軸上展示遮罩連續 1 位如何切分子網'),
  AppLanguage.en: ToolText(
    'Mask Number Line',
    'See how consecutive mask bits split a network',
  ),
  AppLanguage.ja: ToolText('マスク数直線ビジュアライザー', 'マスクビットでネットワークがどう分割されるか表示'),
  AppLanguage.es: ToolText(
    'Máscara en recta numérica',
    'Mira cómo los bits de máscara dividen la red',
  ),
};
