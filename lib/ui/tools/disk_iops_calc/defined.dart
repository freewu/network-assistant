import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'disk_iops_calc_lang.dart';
import 'disk_iops_calc_page.dart';

Widget _builder(BuildContext context) => const DiskIopsCalcPage();

/// 「磁盘 IOPS / RAID 性能估算器」的工具卡片元数据。
ToolInfo get diskIopsCalcTool => ToolInfo(
  id: 'disk_iops_calc',
  lang: kDiskIopsCalcLang,
  icon: Icons.sd_storage_outlined,
  color: AppColors.tertiary,
  category: ToolCategory.ops,
  builder: _builder,
);
