import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_info.dart';
import 'tc_rules_lang.dart';
import 'tc_rules_page.dart';

Widget _builder(BuildContext context) => const TcRulesPage();

/// 「tc 流量控制规则」的工具卡片元数据。
ToolInfo get tcRulesTool => ToolInfo(
  id: 'tc_rules',
  lang: kTcRulesLang,
  icon: Icons.tune_rounded,
  color: AppColors.orange,
  builder: _builder,
);
