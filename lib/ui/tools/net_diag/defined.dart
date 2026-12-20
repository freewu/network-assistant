import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'net_diag_lang.dart';
import 'net_diag_page.dart';

Widget _builder(BuildContext context) => const NetDiagPage();

/// 「网络诊断」的工具卡片元数据（需要联网，仅桌面与移动端）。
ToolInfo get netDiagTool => ToolInfo(
  id: 'net_diag',
  lang: kNetDiagLang,
  icon: Icons.monitor_heart_outlined,
  color: AppColors.error,
  category: ToolCategory.diagnostics,
  builder: _builder,
  needsNetwork: true,
);
