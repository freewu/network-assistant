import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'route_priority_lang.dart';
import 'route_priority_page.dart';

Widget _builder(BuildContext context) => const RoutePriorityPage();

/// 「路由优先级」的工具卡片元数据。
ToolInfo get routePriorityTool => ToolInfo(
  id: 'route_priority',
  lang: kRoutePriorityLang,
  icon: Icons.sort_rounded,
  color: AppColors.orange,
  category: ToolCategory.routing,
  builder: _builder,
);
