import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'config_generator_lang.dart';
import 'config_generator_page.dart';

Widget _builder(BuildContext context) => const ConfigGeneratorPage();

/// 「路由配置生成」的工具卡片元数据。
ToolInfo get configGeneratorTool => ToolInfo(
  id: 'config_generator',
  lang: kConfigGeneratorLang,
  icon: Icons.settings_applications_outlined,
  color: AppColors.primary,
  category: ToolCategory.routing,
  builder: _builder,
);
