import '../../../l10n/app_language.dart';
import '../tool_info.dart';

const Map<AppLanguage, ToolText>
kAuditdRulesGeneratorLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'auditd 审计规则生成器',
    '可视化生成 /etc/audit/rules.d/audit.rules，覆盖全局控制、watch、系统调用与特权命令',
  ),
  AppLanguage.zhHant: ToolText(
    'auditd 審計規則產生器',
    '視覺化產生 /etc/audit/rules.d/audit.rules，涵蓋全域控制、watch、系統呼叫與特權命令',
  ),
  AppLanguage.en: ToolText(
    'auditd rules generator',
    'Build /etc/audit/rules.d/audit.rules covering global controls, watches, syscalls and privileged commands',
  ),
  AppLanguage.ja: ToolText(
    'auditd ルールジェネレーター',
    'グローバル制御・watch・システムコール・特権コマンドを備えた /etc/audit/rules.d/audit.rules を生成',
  ),
  AppLanguage.es: ToolText(
    'Generador de reglas auditd',
    'Genera /etc/audit/rules.d/audit.rules con controles globales, watches, llamadas al sistema y comandos privilegiados',
  ),
};
