import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「Prometheus 存储容量估算器」卡片的多语言文案。
const Map<AppLanguage, ToolText>
kPrometheusStorageCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'Prometheus 存储容量估算器',
    '按活跃序列数、采集间隔与保留天数估算 TSDB 磁盘需求、写入速率，生成启动参数、告警规则与分析命令',
  ),
  AppLanguage.zhHant: ToolText(
    'Prometheus 儲存容量估算器',
    '按活躍序列數、採集間隔與保留天數估算 TSDB 磁碟需求、寫入速率，產生啟動參數、告警規則與分析命令',
  ),
  AppLanguage.en: ToolText(
    'Prometheus storage capacity calculator',
    'Estimate TSDB disk needs and write rate from active series, scrape interval and retention days, and generate startup flags, alert rules and analysis commands',
  ),
  AppLanguage.ja: ToolText(
    'Prometheus ストレージ容量計算ツール',
    'アクティブシリーズ数・スクレイプ間隔・保持日数から TSDB のディスク要件と書き込み速度を見積もり、起動引数・アラートルール・解析コマンドを生成',
  ),
  AppLanguage.es: ToolText(
    'Calculadora de capacidad de almacenamiento de Prometheus',
    'Estima el disco TSDB y la tasa de escritura desde series activas, intervalo de scrape y días de retención; genera parámetros de arranque, reglas de alerta y comandos de análisis',
  ),
};
