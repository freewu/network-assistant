import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'sysctl_gen_lang.dart';
import 'sysctl_gen_page.dart';

Widget _builder(BuildContext context) => const SysctlGenPage();

/// 「Sysctl 参数生成器」的工具卡片元数据。
ToolInfo get sysctlGenTool => ToolInfo(
  id: 'sysctl_gen',
  lang: kSysctlGenLang,
  icon: Icons.tune_rounded,
  color: AppColors.secondary,
  category: ToolCategory.ops,
  builder: _builder,
);
