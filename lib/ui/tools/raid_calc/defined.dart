import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'raid_calc_lang.dart';
import 'raid_calc_page.dart';

Widget _builder(BuildContext context) => const RaidCalcPage();

/// 「RAID 容量计算器」的工具卡片元数据。
ToolInfo get raidCalcTool => ToolInfo(
  id: 'raid_calc',
  lang: kRaidCalcLang,
  icon: Icons.dns_outlined,
  color: AppColors.orange,
  category: ToolCategory.ops,
  builder: _builder,
);
