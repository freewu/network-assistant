import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'umask_calc_lang.dart';
import 'umask_calc_page.dart';

Widget _builder(BuildContext context) => const UmaskCalcPage();

/// 「Umask 与文件权限计算器」的工具卡片元数据。
ToolInfo get umaskCalcTool => ToolInfo(
  id: 'umask_calc',
  lang: kUmaskCalcLang,
  icon: Icons.calculate_outlined,
  color: AppColors.primary,
  category: ToolCategory.ops,
  builder: _builder,
);
