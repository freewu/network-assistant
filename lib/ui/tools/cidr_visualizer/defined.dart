import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'cidr_visualizer_lang.dart';
import 'cidr_visualizer_page.dart';

Widget _builder(BuildContext context) => const CidrVisualizerPage();

/// 「CIDR 地址空间可视化」的工具卡片元数据。
ToolInfo get cidrVisualizerTool => ToolInfo(
  id: 'cidr_visualizer',
  lang: kCidrVisualizerLang,
  icon: Icons.view_week_rounded,
  color: AppColors.secondary,
  category: ToolCategory.visualization,
  builder: _builder,
);
