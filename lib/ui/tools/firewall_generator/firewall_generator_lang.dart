import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「防火墙规则生成器」卡片的多语言文案。
const Map<AppLanguage, ToolText>
kFirewallGeneratorLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    '防火墙规则生成器（iptables / nftables）',
    '按默认策略、SSH 限速与放行规则生成可直接执行的防火墙脚本，附风险检查与持久化命令',
  ),
  AppLanguage.zhHant: ToolText(
    '防火牆規則產生器（iptables / nftables）',
    '按預設策略、SSH 限速與放行規則產生可直接執行的防火牆腳本，附風險檢查與持久化指令',
  ),
  AppLanguage.en: ToolText(
    'Firewall Rule Generator (iptables / nftables)',
    'Generate ready-to-run firewall scripts from default policy, SSH rate limiting and allow rules, with risk checks and persistence commands',
  ),
  AppLanguage.ja: ToolText(
    'ファイアウォールルール生成ツール（iptables / nftables）',
    '既定ポリシー・SSH レート制限・許可ルールから実行可能なファイアウォールスクリプトを生成し、リスク確認と永続化コマンドを添付',
  ),
  AppLanguage.es: ToolText(
    'Generador de reglas de firewall (iptables / nftables)',
    'Genera scripts de firewall listos para ejecutar según la política por defecto, límite de SSH y reglas de permiso, con análisis de riesgos y comandos de persistencia',
  ),
};
