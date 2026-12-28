import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「K8s 节点与 Pod 资源规划计算器」卡片的多语言文案。
const Map<AppLanguage, ToolText> kK8sResourceCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'K8s 节点与 Pod 资源规划计算器',
    '按节点规格、预留与 Pod Requests/Limits，估算单节点可调度 Pod、所需节点数与资源利用率',
  ),
  AppLanguage.zhHant: ToolText(
    'K8s 節點與 Pod 資源規劃計算器',
    '按節點規格、預留與 Pod Requests/Limits，估算單節點可調度 Pod、所需節點數與資源使用率',
  ),
  AppLanguage.en: ToolText(
    'K8s node & Pod resource planner',
    'Estimate schedulable Pods per node, required nodes and utilization from node specs, reservations and Pod Requests/Limits',
  ),
  AppLanguage.ja: ToolText(
    'K8s ノードと Pod リソース計画計算ツール',
    'ノード仕様・予約・Pod の Requests/Limits から、ノードあたりのスケジュール可能 Pod 数・必要ノード数・リソース使用率を算出',
  ),
  AppLanguage.es: ToolText(
    'Planificador de recursos de nodos y Pods de K8s',
    'Estima Pods programables por nodo, nodos necesarios y utilización según especificaciones del nodo, reservas y Requests/Limits de Pod',
  ),
};
