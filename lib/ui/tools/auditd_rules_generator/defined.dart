import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'auditd_rules_generator_lang.dart';
import 'auditd_rules_generator_page.dart';

Widget _builder(BuildContext context) => const AuditdRulesGeneratorPage();

ToolInfo get auditdRulesGeneratorTool => ToolInfo(
  id: 'auditd_rules_generator',
  lang: kAuditdRulesGeneratorLang,
  icon: Icons.policy_rounded,
  color: AppColors.tertiary,
  category: ToolCategory.ops,
  builder: _builder,
);
