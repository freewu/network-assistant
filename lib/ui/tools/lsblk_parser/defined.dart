import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'lsblk_parser_lang.dart';
import 'lsblk_parser_page.dart';

Widget _builder(BuildContext context) => const LsblkParserPage();

/// 「lsblk 解析器」的工具卡片元数据。
ToolInfo get lsblkParserTool => ToolInfo(
  id: 'lsblk_parser',
  lang: kLsblkParserLang,
  icon: Icons.account_tree_outlined,
  color: AppColors.secondary,
  category: ToolCategory.ops,
  builder: _builder,
);
