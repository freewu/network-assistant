import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'mask_numberline_lang.dart';
import 'mask_numberline_page.dart';

Widget _builder(BuildContext context) => const MaskNumberlinePage();

/// 「掩码数轴可视化」的工具卡片元数据。
ToolInfo get maskNumberlineTool => ToolInfo(
  id: 'mask_numberline',
  lang: kMaskNumberlineLang,
  icon: Icons.timeline_rounded,
  color: AppColors.violet,
  category: ToolCategory.visualization,
  builder: _builder,
);
