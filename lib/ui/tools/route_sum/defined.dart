import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'route_sum_lang.dart';
import 'route_sum_page.dart';

Widget _builder(BuildContext context) => const RouteSumPage();

/// 「路由汇总」的工具卡片元数据。
ToolInfo get routeSumTool => ToolInfo(
  id: 'route_sum',
  lang: kRouteSumLang,
  icon: Icons.merge_rounded,
  color: AppColors.violet,
  category: ToolCategory.routing,
  builder: _builder,
);
