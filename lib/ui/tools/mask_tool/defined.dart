import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'mask_tool_lang.dart';
import 'mask_tool_page.dart';

Widget _builder(BuildContext context) => const MaskToolPage();

/// 「掩码互转」的工具卡片元数据。
ToolInfo get maskTool => ToolInfo(
  id: 'mask_tool',
  lang: kMaskToolLang,
  icon: Icons.swap_horiz_rounded,
  color: AppColors.secondary,
  category: ToolCategory.addressing,
  builder: _builder,
);
