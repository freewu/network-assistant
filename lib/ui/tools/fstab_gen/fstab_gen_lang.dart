import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「Fstab 生成与校验」卡片的多语言文案。
const Map<AppLanguage, ToolText> kFstabGenLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'Fstab 生成与校验',
    '编辑 /etc/fstab 条目并实时校验，生成可粘贴的配置与验证命令',
  ),
  AppLanguage.zhHant: ToolText(
    'Fstab 產生與校驗',
    '編輯 /etc/fstab 項目並即時校驗，產生可貼上的設定與驗證指令',
  ),
  AppLanguage.en: ToolText(
    'Fstab Generator & Validator',
    'Edit /etc/fstab entries with live validation and generated commands',
  ),
  AppLanguage.ja: ToolText('fstab 生成・検証', '/etc/fstab のエントリを編集して検証・コマンド生成'),
  AppLanguage.es: ToolText(
    'Generador fstab',
    'Edita y valida entradas de /etc/fstab con comandos listos',
  ),
};
