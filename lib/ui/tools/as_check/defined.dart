import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'as_check_lang.dart';
import 'as_check_page.dart';

Widget _builder(BuildContext context) => const AsCheckPage();

/// 「AS 号校验」的工具卡片元数据。
ToolInfo get asCheckTool => ToolInfo(
  id: 'as_check',
  lang: kAsCheckLang,
  icon: Icons.tag_rounded,
  color: AppColors.tertiary,
  category: ToolCategory.routing,
  builder: _builder,
);
