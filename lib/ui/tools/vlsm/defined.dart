import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'vlsm_lang.dart';
import 'vlsm_page.dart';

Widget _builder(BuildContext context) => const VlsmPage();

/// 「VLSM 规划」的工具卡片元数据。
ToolInfo get vlsmTool => ToolInfo(
  id: 'vlsm',
  lang: kVlsmLang,
  icon: Icons.splitscreen_rounded,
  color: AppColors.orange,
  category: ToolCategory.addressing,
  builder: _builder,
);
