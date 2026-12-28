import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「fail2ban 配置生成器」卡片的多语言文案。
const Map<AppLanguage, ToolText>
kFail2banGeneratorLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'fail2ban 配置生成器',
    '按 sshd / Nginx 等 Jail 与封禁策略生成 jail.local，附风险检查、验证与解封命令',
  ),
  AppLanguage.zhHant: ToolText(
    'fail2ban 設定產生器',
    '按 sshd / Nginx 等 Jail 與封禁策略產生 jail.local，附風險檢查、驗證與解封指令',
  ),
  AppLanguage.en: ToolText(
    'fail2ban Config Generator',
    'Generate jail.local from sshd / Nginx jails and ban policy, with risk checks, verification and unban commands',
  ),
  AppLanguage.ja: ToolText(
    'fail2ban 設定ジェネレーター',
    'sshd / Nginx などの Jail と遮断ポリシーから jail.local を生成し、リスク確認・検証・解除コマンドを添付',
  ),
  AppLanguage.es: ToolText(
    'Generador de configuración de fail2ban',
    'Genera jail.local a partir de jails sshd / Nginx y la política de bloqueo, con análisis de riesgos, verificación y comandos de desbloqueo',
  ),
};
