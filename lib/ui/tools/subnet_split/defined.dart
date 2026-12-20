import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'subnet_split_lang.dart';
import 'subnet_split_page.dart';

Widget _builder(BuildContext context) => const SubnetSplitPage();

/// 「子网划分」的工具卡片元数据。
ToolInfo get subnetSplitTool => ToolInfo(
  id: 'subnet_split',
  lang: kSubnetSplitLang,
  icon: Icons.call_split_rounded,
  color: AppColors.violet,
  category: ToolCategory.addressing,
  builder: _builder,
);
