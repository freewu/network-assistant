import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'mask_binary_lang.dart';
import 'mask_binary_page.dart';

Widget _builder(BuildContext context) => const MaskBinaryPage();

/// 「掩码二进制可视化」的工具卡片元数据。
ToolInfo get maskBinaryTool => ToolInfo(
  id: 'mask_binary',
  lang: kMaskBinaryLang,
  icon: Icons.grid_on_rounded,
  color: AppColors.primary,
  category: ToolCategory.visualization,
  builder: _builder,
);
