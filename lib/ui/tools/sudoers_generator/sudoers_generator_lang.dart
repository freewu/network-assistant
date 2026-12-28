import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「sudoers 配置生成器」卡片的多语言文案。
const Map<AppLanguage, ToolText>
kSudoersGeneratorLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'sudoers 配置生成器',
    '按用户/组、主机与命令白名单生成 /etc/sudoers.d 配置片段，自动做风险检查并给出校验部署步骤',
  ),
  AppLanguage.zhHant: ToolText(
    'sudoers 設定產生器',
    '按使用者/群組、主機與命令白名單產生 /etc/sudoers.d 設定片段，自動做風險檢查並給出校驗部署步驟',
  ),
  AppLanguage.en: ToolText(
    'sudoers config generator',
    'Generate /etc/sudoers.d snippets from user/group, hosts and command allowlists, with risk checks and validation/deploy steps',
  ),
  AppLanguage.ja: ToolText(
    'sudoers 設定ジェネレーター',
    'ユーザー/グループ・ホスト・許可コマンドから /etc/sudoers.d 設定断片を生成し、リスク検査と検証・配備手順を提示',
  ),
  AppLanguage.es: ToolText(
    'Generador de configuración sudoers',
    'Genera fragmentos de /etc/sudoers.d a partir de usuario/grupo, hosts y lista blanca de comandos, con análisis de riesgos y pasos de validación y despliegue',
  ),
};
