import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'mac_tool_lang.dart';
import 'mac_tool_page.dart';

Widget _builder(BuildContext context) => const MacToolPage();

/// 「MAC 地址转换」的工具卡片元数据。
ToolInfo get macTool => ToolInfo(
  id: 'mac_tool',
  lang: kMacToolLang,
  icon: Icons.tag_rounded,
  color: AppColors.secondary,
  category: ToolCategory.addressing,
  builder: _builder,
);
