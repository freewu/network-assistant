import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'vlan_visualizer_lang.dart';
import 'vlan_visualizer_page.dart';

Widget _builder(BuildContext context) => const VlanVisualizerPage();

/// 「VLAN 隔离可视化」的工具卡片元数据。
ToolInfo get vlanVisualizerTool => ToolInfo(
  id: 'vlan_visualizer',
  lang: kVlanVisualizerLang,
  icon: Icons.hub_outlined,
  color: AppColors.violet,
  category: ToolCategory.visualization,
  builder: _builder,
);
