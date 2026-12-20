import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'dmesg_filter_lang.dart';
import 'dmesg_filter_page.dart';

Widget _builder(BuildContext context) => const DmesgFilterPage();

/// 「dmesg 关键字过滤」的工具卡片元数据。
ToolInfo get dmesgFilterTool => ToolInfo(
  id: 'dmesg_filter',
  lang: kDmesgFilterLang,
  icon: Icons.filter_alt_outlined,
  color: AppColors.orange,
  category: ToolCategory.ops,
  builder: _builder,
);
