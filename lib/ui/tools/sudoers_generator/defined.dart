import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'sudoers_generator_lang.dart';
import 'sudoers_generator_page.dart';

Widget _builder(BuildContext context) => const SudoersGeneratorPage();

/// 「sudoers 配置生成器」的工具卡片元数据。
ToolInfo get sudoersGeneratorTool => ToolInfo(
  id: 'sudoers_generator',
  lang: kSudoersGeneratorLang,
  icon: Icons.admin_panel_settings_outlined,
  color: AppColors.warning,
  category: ToolCategory.security,
  builder: _builder,
);
