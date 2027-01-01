import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'ss_netstat_parser_lang.dart';
import 'ss_netstat_parser_page.dart';

Widget _builder(BuildContext context) => const SsNetstatParserPage();

/// 「ss / netstat 输出解析」的工具卡片元数据。
ToolInfo get ssNetstatParserTool => ToolInfo(
  id: 'ss_netstat_parser',
  lang: kSsNetstatParserLang,
  icon: Icons.terminal_rounded,
  color: AppColors.secondary,
  category: ToolCategory.ops,
  builder: _builder,
);
