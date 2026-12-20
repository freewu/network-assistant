import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'sshd_gen_lang.dart';
import 'sshd_gen_page.dart';

Widget _builder(BuildContext context) => const SshdGenPage();

/// 「sshd_config 生成器」的工具卡片元数据。
ToolInfo get sshdGenTool => ToolInfo(
  id: 'sshd_gen',
  lang: kSshdGenLang,
  icon: Icons.security_outlined,
  color: AppColors.primary,
  category: ToolCategory.security,
  builder: _builder,
);
