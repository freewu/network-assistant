import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'vlan_planner_lang.dart';
import 'vlan_planner_page.dart';

Widget _builder(BuildContext context) => const VlanPlannerPage();

/// 「VLAN 地址规划」的工具卡片元数据。
ToolInfo get vlanPlannerTool => ToolInfo(
  id: 'vlan_planner',
  lang: kVlanPlannerLang,
  icon: Icons.view_week_rounded,
  color: AppColors.tertiary,
  category: ToolCategory.routing,
  builder: _builder,
);
