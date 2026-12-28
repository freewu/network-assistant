import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'fail2ban_generator_lang.dart';
import 'fail2ban_generator_page.dart';

Widget _builder(BuildContext context) => const Fail2banGeneratorPage();

/// 「fail2ban 配置生成器」的工具卡片元数据。
ToolInfo get fail2banGeneratorTool => ToolInfo(
  id: 'fail2ban_generator',
  lang: kFail2banGeneratorLang,
  icon: Icons.gpp_maybe_outlined,
  color: AppColors.warning,
  category: ToolCategory.security,
  builder: _builder,
);
