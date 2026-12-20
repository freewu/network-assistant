import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'subnet_bits_lang.dart';
import 'subnet_bits_page.dart';

Widget _builder(BuildContext context) => const SubnetBitsPage();

/// 「子网比特可视化」的工具卡片元数据。
ToolInfo get subnetBitsTool => ToolInfo(
  id: 'subnet_bits',
  lang: kSubnetBitsLang,
  icon: Icons.grid_view_rounded,
  color: AppColors.primary,
  category: ToolCategory.visualization,
  builder: _builder,
);
