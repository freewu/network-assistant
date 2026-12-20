import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「ACL 规则助手」卡片的多语言文案。
const Map<AppLanguage, ToolText> kAclToolLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('ACL 规则助手', '转换 ACL 规则、检查冲突，生成设备配置参考'),
  AppLanguage.zhHant: ToolText('ACL 規則助手', '轉換 ACL 規則、檢查衝突，產生裝置設定參考'),
  AppLanguage.en: ToolText(
    'ACL Rule Assistant',
    'Convert ACL rules, detect conflicts, generate config',
  ),
  AppLanguage.ja: ToolText('ACL ルールアシスタント', 'ACL ルールを変換し競合を検出して設定を生成'),
  AppLanguage.es: ToolText(
    'Asistente de ACL',
    'Convierte reglas ACL, detecta conflictos y genera configuración',
  ),
};
