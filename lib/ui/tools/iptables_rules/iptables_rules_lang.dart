import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「iptables 规则」卡片的多语言文案。
const Map<AppLanguage, ToolText> kIptablesRulesLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('iptables 规则', '解析防火墙规则并生成命令、脚本与常用场景配置'),
  AppLanguage.zhHant: ToolText('iptables 規則', '解析防火牆規則並產生指令、腳本與常用場景設定'),
  AppLanguage.en: ToolText(
    'iptables Rules',
    'Parse firewall rules and generate commands, scripts and common scenarios',
  ),
  AppLanguage.ja: ToolText(
    'iptables ルール',
    'ファイアウォールルールを解析し、コマンド・スクリプト・定番設定を生成',
  ),
  AppLanguage.es: ToolText(
    'Reglas de iptables',
    'Analiza reglas de firewall y genera comandos, scripts y escenarios comunes',
  ),
};
