import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'port_duplex_lang.dart';
import 'port_duplex_page.dart';

Widget _builder(BuildContext context) => const PortDuplexPage();

/// 「端口速率双工看板」的工具卡片元数据。
ToolInfo get portDuplexTool => ToolInfo(
  id: 'port_duplex',
  lang: kPortDuplexLang,
  icon: Icons.speed_rounded,
  color: AppColors.orange,
  category: ToolCategory.routing,
  builder: _builder,
);
