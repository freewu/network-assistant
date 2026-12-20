import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'bandwidth_lang.dart';
import 'bandwidth_page.dart';

Widget _builder(BuildContext context) => const BandwidthPage();

/// 「带宽换算」的工具卡片元数据。
ToolInfo get bandwidthTool => ToolInfo(
  id: 'bandwidth',
  lang: kBandwidthLang,
  icon: Icons.speed_rounded,
  color: AppColors.tertiary,
  category: ToolCategory.diagnostics,
  builder: _builder,
);
