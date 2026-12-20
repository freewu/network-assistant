import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'subnet_sheet_lang.dart';
import 'subnet_sheet_page.dart';

Widget _builder(BuildContext context) => const SubnetSheetPage();

/// 「子网速查表」的工具卡片元数据。
ToolInfo get subnetSheetTool => ToolInfo(
  id: 'subnet_sheet',
  lang: kSubnetSheetLang,
  icon: Icons.table_chart_rounded,
  color: AppColors.orange,
  category: ToolCategory.addressing,
  builder: _builder,
);
