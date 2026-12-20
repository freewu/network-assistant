import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'nvr_calc_lang.dart';
import 'nvr_calc_page.dart';

Widget _builder(BuildContext context) => const NvrCalcPage();

/// 「NVR 存储计算器」的工具卡片元数据。
ToolInfo get nvrCalcTool => ToolInfo(
  id: 'nvr_calc',
  lang: kNvrCalcLang,
  icon: Icons.videocam_outlined,
  color: AppColors.violet,
  category: ToolCategory.ops,
  builder: _builder,
);
