import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'mac_vendor_lang.dart';
import 'mac_vendor_page.dart';

Widget _builder(BuildContext context) => const MacVendorPage();

/// 「MAC 地址厂商」的工具卡片元数据（内置 IEEE OUI 数据，离线可用）。
ToolInfo get macVendorTool => ToolInfo(
  id: 'mac_vendor',
  lang: kMacVendorLang,
  icon: Icons.precision_manufacturing_outlined,
  color: AppColors.secondary,
  category: ToolCategory.addressing,
  builder: _builder,
);
