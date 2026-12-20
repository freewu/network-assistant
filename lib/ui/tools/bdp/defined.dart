import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'bdp_lang.dart';
import 'bdp_page.dart';

Widget _builder(BuildContext context) => const BdpPage();

/// 「带宽时延」的工具卡片元数据。
ToolInfo get bdpTool => ToolInfo(
  id: 'bdp',
  lang: kBdpLang,
  icon: Icons.linear_scale_rounded,
  color: AppColors.violet,
  category: ToolCategory.diagnostics,
  builder: _builder,
);
