import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'port_planning_lang.dart';
import 'port_planning_page.dart';

Widget _builder(BuildContext context) => const PortPlanningPage();

/// 「端口规划表生成」的工具卡片元数据。
ToolInfo get portPlanningTool => ToolInfo(
  id: 'port_planning',
  lang: kPortPlanningLang,
  icon: Icons.grid_on_rounded,
  color: AppColors.primary,
  category: ToolCategory.ops,
  builder: _builder,
);
