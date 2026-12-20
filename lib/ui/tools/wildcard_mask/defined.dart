import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'wildcard_mask_lang.dart';
import 'wildcard_mask_page.dart';

Widget _builder(BuildContext context) => const WildcardMaskPage();

/// 「通配符掩码计算器」的工具卡片元数据。
ToolInfo get wildcardMaskTool => ToolInfo(
  id: 'wildcard_mask',
  lang: kWildcardMaskLang,
  icon: Icons.masks_outlined,
  color: AppColors.secondary,
  category: ToolCategory.addressing,
  builder: _builder,
);
