import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'htpasswd_generator_lang.dart';
import 'htpasswd_generator_page.dart';

Widget _builder(BuildContext context) => const HtpasswdGeneratorPage();

/// 「htpasswd 生成」的工具卡片元数据。
ToolInfo get htpasswdGeneratorTool => ToolInfo(
  id: 'htpasswd_generator',
  lang: kHtpasswdGeneratorLang,
  icon: Icons.password_rounded,
  color: AppColors.violet,
  category: ToolCategory.security,
  builder: _builder,
);
