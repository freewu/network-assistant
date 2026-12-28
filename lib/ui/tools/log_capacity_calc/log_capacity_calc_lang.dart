import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「日志容量与保留估算器」卡片的多语言文案。
const Map<AppLanguage, ToolText> kLogCapacityCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    '日志容量与保留估算器',
    '按日志量、压缩比、副本与保留天数，估算存储需求、节点与 ES 分片，生成 ILM / logrotate / Loki 建议',
  ),
  AppLanguage.zhHant: ToolText(
    '日誌容量與保留估算器',
    '按日誌量、壓縮比、副本與保留天數，估算儲存需求、節點與 ES 分片，產生 ILM / logrotate / Loki 建議',
  ),
  AppLanguage.en: ToolText(
    'Log capacity & retention estimator',
    'Estimate storage, nodes and ES shards from log volume, compression, replicas and retention, and generate ILM / logrotate / Loki configs',
  ),
  AppLanguage.ja: ToolText(
    'ログ容量と保持期間の見積もりツール',
    'ログ量・圧縮率・レプリカ数・保持日数からストレージ要件・ノード数・ES シャード数を見積もり、ILM / logrotate / Loki 設定を生成',
  ),
  AppLanguage.es: ToolText(
    'Estimador de capacidad y retención de logs',
    'Estima almacenamiento, nodos y shards de ES según volumen de logs, compresión, réplicas y retención, y genera configuraciones ILM / logrotate / Loki',
  ),
};
