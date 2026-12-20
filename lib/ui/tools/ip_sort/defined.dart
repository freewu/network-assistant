import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'ip_sort_lang.dart';
import 'ip_sort_page.dart';

Widget _builder(BuildContext context) => const IpSortPage();

/// 「IP 排序去重」的工具卡片元数据。
ToolInfo get ipSortTool => ToolInfo(
  id: 'ip_sort',
  lang: kIpSortLang,
  icon: Icons.sort_by_alpha_rounded,
  color: AppColors.violet,
  category: ToolCategory.addressing,
  builder: _builder,
);
