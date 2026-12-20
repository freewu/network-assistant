import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'route_draw_lang.dart';
import 'route_draw_page.dart';

Widget _builder(BuildContext context) => const RouteDrawPage();

/// 「路由路径绘图器」的工具卡片元数据。
ToolInfo get routeDrawTool => ToolInfo(
  id: 'route_draw',
  lang: kRouteDrawLang,
  icon: Icons.alt_route_rounded,
  color: AppColors.primary,
  category: ToolCategory.visualization,
  builder: _builder,
);
