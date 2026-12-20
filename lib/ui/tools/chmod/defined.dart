import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'chmod_lang.dart';
import 'chmod_page.dart';

Widget _builder(BuildContext context) => const ChmodPage();

/// 「Chmod 权限」的工具卡片元数据。
ToolInfo get chmodTool => ToolInfo(
  id: 'chmod',
  lang: kChmodLang,
  icon: Icons.lock_outline_rounded,
  color: AppColors.tertiary,
  category: ToolCategory.ops,
  builder: _builder,
);
