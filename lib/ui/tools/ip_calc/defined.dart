import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'ip_calc_lang.dart';
import 'ip_calc_page.dart';

Widget _builder(BuildContext context) => const IpCalcPage();

/// 「IP 子网计算器」的工具卡片元数据。
ToolInfo get ipCalcTool => ToolInfo(
  id: 'ip_calc',
  lang: kIpCalcLang,
  icon: Icons.calculate_rounded,
  color: AppColors.primary,
  category: ToolCategory.addressing,
  builder: _builder,
);
