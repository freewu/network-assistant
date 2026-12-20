import 'bandwidth/bandwidth.dart';
import 'bandwidth/bandwidth_strings.dart';
import 'dhcp_pool/dhcp_pool.dart';
import 'dhcp_pool/dhcp_pool_strings.dart';
import 'iptables_rules/iptables_rules.dart';
import 'iptables_rules/iptables_rules_strings.dart';
import 'mask_tool/mask_tool.dart';
import 'mask_tool/mask_tool_strings.dart';
import 'net_diag/net_diag.dart';
import 'net_diag/net_diag_strings.dart';
import 'widgets/tool_localization.dart';

/// 带 tab 的工具各自有几个 tab。
///
/// 设置页存「默认 tab」时用它兜住越界值（键 `<工具 id>.tab`），新增带 tab 的
/// 工具时在 [kToolTabs] 加一行即可（数量从页面里读，见各工具的 tab 常量）。
const Map<String, int> kToolTabCounts = <String, int>{
  'mask_tool': kMaskToolTabCount,
  'bandwidth': kBandwidthTabCount,
  'dhcp_pool': kDhcpTabCount,
  'net_diag': kNetDiagTabCount,
  'iptables_rules': kIptablesRulesTabCount,
};

/// 带 tab 的工具的默认标签页设置项。
class ToolTabDef {
  const ToolTabDef(this.toolId, this.labels);

  /// 工具 id（存储键 `<id>.tab`）。
  final String toolId;

  /// 当前语言下的 tab 名称，顺序与页面一致。
  final List<String> Function() labels;
}

/// 设置页「工具默认值」里逐条列出的带 tab 工具。
///
/// 文案是函数而不是常量：语言切换后重建时才能读到新的 tab 名称。
final List<ToolTabDef> kToolTabs = <ToolTabDef>[
  ToolTabDef(
    'mask_tool',
    () => [
      toolStr(kMaskToolStrings, 'tabSingle'),
      toolStr(kMaskToolStrings, 'tabBatch'),
    ],
  ),
  ToolTabDef(
    'bandwidth',
    () => [
      toolStr(kBandwidthStrings, 'tabConvert'),
      toolStr(kBandwidthStrings, 'tabTransfer'),
    ],
  ),
  ToolTabDef(
    'dhcp_pool',
    () => [
      toolStr(kDhcpPoolStrings, 'tabCalc'),
      toolStr(kDhcpPoolStrings, 'tabConfig'),
    ],
  ),
  ToolTabDef(
    'net_diag',
    () => [
      toolStr(kNetDiagStrings, 'tabPing'),
      toolStr(kNetDiagStrings, 'tabScan'),
      toolStr(kNetDiagStrings, 'tabSpeed'),
    ],
  ),
  ToolTabDef(
    'iptables_rules',
    () => [
      toolStr(kIptablesRulesStrings, 'tabSimple'),
      toolStr(kIptablesRulesStrings, 'tabParse'),
      toolStr(kIptablesRulesStrings, 'tabGenerate'),
    ],
  ),
];
