import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'ipam_lang.dart';
import 'ipam_page.dart';

Widget _builder(BuildContext context) => const IpamPage();

/// 「IPAM 地址规划器」的工具卡片元数据。
ToolInfo get ipamTool => ToolInfo(
  id: 'ipam',
  lang: kIpamLang,
  icon: Icons.account_tree_outlined,
  color: AppColors.primary,
  category: ToolCategory.addressing,
  builder: _builder,
);
