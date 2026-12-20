import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'iptables_rules_lang.dart';
import 'iptables_rules_page.dart';

Widget _builder(BuildContext context) => const IptablesRulesPage();

/// 「iptables 规则」的工具卡片元数据。
ToolInfo get iptablesRulesTool => ToolInfo(
  id: 'iptables_rules',
  lang: kIptablesRulesLang,
  icon: Icons.shield_outlined,
  color: AppColors.orange,
  category: ToolCategory.security,
  builder: _builder,
);
