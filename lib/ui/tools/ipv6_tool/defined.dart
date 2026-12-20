import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'ipv6_tool_lang.dart';
import 'ipv6_tool_page.dart';

Widget _builder(BuildContext context) => const Ipv6ToolPage();

/// 「IPv6 工具」的工具卡片元数据。
ToolInfo get ipv6Tool => ToolInfo(
  id: 'ipv6_tool',
  lang: kIpv6ToolLang,
  icon: Icons.public_rounded,
  color: AppColors.primary,
  category: ToolCategory.addressing,
  builder: _builder,
);
