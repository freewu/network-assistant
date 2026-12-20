import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「tc 流量控制规则」卡片的多语言文案。
const Map<AppLanguage, ToolText> kTcRulesLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('tc 流量控制规则', '生成 HTB / TBF / netem 限速与弱网模拟指令'),
  AppLanguage.zhHant: ToolText('tc 流量控制規則', '產生 HTB / TBF / netem 限速與弱網模擬指令'),
  AppLanguage.en: ToolText(
    'tc Traffic Control Rules',
    'Generate HTB / TBF / netem shaping and impairment commands',
  ),
  AppLanguage.ja: ToolText(
    'tc トラフィック制御ルール',
    'HTB / TBF / netem の帯域制限・擬似ネットワーク障害コマンドを生成',
  ),
  AppLanguage.es: ToolText(
    'Reglas de control de tráfico tc',
    'Genera comandos HTB / TBF / netem para limitar ancho de banda y simular redes',
  ),
};
