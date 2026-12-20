import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'ip_check_lang.dart';
import 'ip_check_page.dart';

Widget _builder(BuildContext context) => const IpCheckPage();

/// 「IP 属性判断」的工具卡片元数据。
ToolInfo get ipCheckTool => ToolInfo(
  id: 'ip_check',
  lang: kIpCheckLang,
  icon: Icons.shield_outlined,
  color: AppColors.primary,
  category: ToolCategory.addressing,
  builder: _builder,
);
