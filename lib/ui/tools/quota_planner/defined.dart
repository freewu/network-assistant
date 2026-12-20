import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'quota_planner_lang.dart';
import 'quota_planner_page.dart';

Widget _builder(BuildContext context) => const QuotaPlannerPage();

/// 「文件系统配额估算」的工具卡片元数据。
ToolInfo get quotaPlannerTool => ToolInfo(
  id: 'quota_planner',
  lang: kQuotaPlannerLang,
  icon: Icons.data_usage_rounded,
  color: AppColors.secondary,
  category: ToolCategory.ops,
  builder: _builder,
);
