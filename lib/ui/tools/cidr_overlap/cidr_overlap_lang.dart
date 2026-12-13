import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「网段重叠检测」卡片的多语言文案。
const Map<AppLanguage, ToolText> kCidrOverlapLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('网段重叠检测', '批量检查地址规划有没有撞车'),
  AppLanguage.zhHant: ToolText('網段重疊偵測', '批次檢查位址規劃有沒有撞車'),
  AppLanguage.en: ToolText(
    'CIDR Overlap Checker',
    'Batch-detect colliding subnets',
  ),
  AppLanguage.ja: ToolText('CIDR 重複チェック', 'サブネットの衝突を一括検出'),
  AppLanguage.es: ToolText(
    'Detector de solapamiento',
    'Detecta subredes que se solapan',
  ),
};
