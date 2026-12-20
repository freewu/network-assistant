import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「Systemd Unit 生成器」卡片的多语言文案。
const Map<AppLanguage, ToolText> kSystemdGenLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'Systemd Unit 生成器',
    '按表单生成 .service 文件与安装命令，含依赖、重启策略与资源限制',
  ),
  AppLanguage.zhHant: ToolText(
    'Systemd Unit 產生器',
    '依表單產生 .service 檔案與安裝指令，含相依性、重啟策略與資源限制',
  ),
  AppLanguage.en: ToolText(
    'Systemd Unit Generator',
    'Generate a .service unit file and install commands with dependencies and limits',
  ),
  AppLanguage.ja: ToolText(
    'Systemd Unit 生成',
    'フォームから .service ファイルとインストールコマンドを生成',
  ),
  AppLanguage.es: ToolText(
    'Generador de unidades Systemd',
    'Genera archivos .service y comandos de instalación',
  ),
};
