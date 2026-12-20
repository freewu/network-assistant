import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'ip_geo_lang.dart';
import 'ip_geo_page.dart';

Widget _builder(BuildContext context) => const IpGeoPage();

/// 「IP 归属地」的工具卡片元数据（需要联网）。
ToolInfo get ipGeoTool => ToolInfo(
  id: 'ip_geo',
  lang: kIpGeoLang,
  icon: Icons.public_rounded,
  color: AppColors.primary,
  category: ToolCategory.diagnostics,
  builder: _builder,
  needsNetwork: true,
);
