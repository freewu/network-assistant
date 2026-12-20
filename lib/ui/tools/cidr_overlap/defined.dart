import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'cidr_overlap_lang.dart';
import 'cidr_overlap_page.dart';

Widget _builder(BuildContext context) => const CidrOverlapPage();

/// 「网段重叠检测」的工具卡片元数据。
ToolInfo get cidrOverlapTool => ToolInfo(
  id: 'cidr_overlap',
  lang: kCidrOverlapLang,
  icon: Icons.compare_arrows_rounded,
  color: AppColors.error,
  category: ToolCategory.addressing,
  builder: _builder,
);
