import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'ip_protocol_lang.dart';
import 'ip_protocol_page.dart';

Widget _builder(BuildContext context) => const IpProtocolPage();

/// 「IP 协议号」的工具卡片元数据。
ToolInfo get ipProtocolTool => ToolInfo(
  id: 'ip_protocol',
  lang: kIpProtocolLang,
  icon: Icons.tag_rounded,
  color: AppColors.secondary,
  category: ToolCategory.addressing,
  builder: _builder,
);
