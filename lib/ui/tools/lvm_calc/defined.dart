import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'lvm_calc_lang.dart';
import 'lvm_calc_page.dart';

Widget _builder(BuildContext context) => const LvmCalcPage();

/// 「LVM 规划计算器」的工具卡片元数据。
ToolInfo get lvmCalcTool => ToolInfo(
  id: 'lvm_calc',
  lang: kLvmCalcLang,
  icon: Icons.sd_storage_outlined,
  color: AppColors.primary,
  category: ToolCategory.ops,
  builder: _builder,
);
