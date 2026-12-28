import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'backup_window_calc_lang.dart';
import 'backup_window_calc_page.dart';

Widget _builder(BuildContext context) => const BackupWindowCalcPage();

/// 「备份窗口与 RPO/RTO 计算器」的工具卡片元数据。
ToolInfo get backupWindowCalcTool => ToolInfo(
  id: 'backup_window_calc',
  lang: kBackupWindowCalcLang,
  icon: Icons.backup_outlined,
  color: AppColors.primary,
  category: ToolCategory.ops,
  builder: _builder,
);
