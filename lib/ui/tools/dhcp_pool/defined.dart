import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'dhcp_pool_lang.dart';
import 'dhcp_pool_page.dart';

Widget _builder(BuildContext context) => const DhcpPoolPage();

/// 「DHCP 地址池」的工具卡片元数据。
ToolInfo get dhcpPoolTool => ToolInfo(
  id: 'dhcp_pool',
  lang: kDhcpPoolLang,
  icon: Icons.router_outlined,
  color: AppColors.tertiary,
  category: ToolCategory.addressing,
  builder: _builder,
);
