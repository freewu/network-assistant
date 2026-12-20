import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_info.dart';
import 'mtu_fragment_lang.dart';
import 'mtu_fragment_page.dart';

Widget _builder(BuildContext context) => const MtuFragmentPage();

/// 「MTU 分片可视化」的工具卡片元数据。
ToolInfo get mtuFragmentTool => ToolInfo(
  id: 'mtu_fragment',
  lang: kMtuFragmentLang,
  icon: Icons.call_split_rounded,
  color: AppColors.orange,
  builder: _builder,
);
