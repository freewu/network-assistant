import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'whois_lang.dart';
import 'whois_page.dart';

Widget _builder(BuildContext context) => const WhoisPage();

/// 「WHOIS 查询」的工具卡片元数据（需要联网）。
ToolInfo get whoisTool => ToolInfo(
  id: 'whois',
  lang: kWhoisLang,
  icon: Icons.badge_outlined,
  color: AppColors.orange,
  category: ToolCategory.diagnostics,
  builder: _builder,
  needsNetwork: true,
);
