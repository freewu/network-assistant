import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'firewall_generator_lang.dart';
import 'firewall_generator_page.dart';

Widget _builder(BuildContext context) => const FirewallGeneratorPage();

/// 「防火墙规则生成器」的工具卡片元数据。
ToolInfo get firewallGeneratorTool => ToolInfo(
  id: 'firewall_generator',
  lang: kFirewallGeneratorLang,
  icon: Icons.local_fire_department_outlined,
  color: AppColors.error,
  category: ToolCategory.security,
  builder: _builder,
);
