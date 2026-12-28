import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'log_capacity_calc_lang.dart';
import 'log_capacity_calc_page.dart';

Widget _builder(BuildContext context) => const LogCapacityCalcPage();

/// 「日志容量与保留估算器」的工具卡片元数据。
ToolInfo get logCapacityCalcTool => ToolInfo(
  id: 'log_capacity_calc',
  lang: kLogCapacityCalcLang,
  icon: Icons.inventory_2_outlined,
  color: AppColors.primary,
  category: ToolCategory.ops,
  builder: _builder,
);
