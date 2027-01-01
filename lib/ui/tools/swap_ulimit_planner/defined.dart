import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'swap_ulimit_planner_lang.dart';
import 'swap_ulimit_planner_page.dart';

Widget _builder(BuildContext context) => const SwapUlimitPlannerPage();

/// 「Swap / ulimit 规划器」的工具卡片元数据。
ToolInfo get swapUlimitPlannerTool => ToolInfo(
  id: 'swap_ulimit_planner',
  lang: kSwapUlimitPlannerLang,
  icon: Icons.memory_rounded,
  color: AppColors.tertiary,
  category: ToolCategory.ops,
  builder: _builder,
);
