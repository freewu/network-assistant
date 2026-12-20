import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'vlan_check_lang.dart';
import 'vlan_check_page.dart';

Widget _builder(BuildContext context) => const VlanCheckPage();

/// 「VLAN ID 校验」的工具卡片元数据。
ToolInfo get vlanCheckTool => ToolInfo(
  id: 'vlan_check',
  lang: kVlanCheckLang,
  icon: Icons.check_circle_outline_rounded,
  color: AppColors.warning,
  category: ToolCategory.routing,
  builder: _builder,
);
