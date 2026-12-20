import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'systemd_gen_lang.dart';
import 'systemd_gen_page.dart';

Widget _builder(BuildContext context) => const SystemdGenPage();

/// 「Systemd Unit 生成器」的工具卡片元数据。
ToolInfo get systemdGenTool => ToolInfo(
  id: 'systemd_gen',
  lang: kSystemdGenLang,
  icon: Icons.settings_suggest_outlined,
  color: AppColors.primary,
  category: ToolCategory.ops,
  builder: _builder,
);
