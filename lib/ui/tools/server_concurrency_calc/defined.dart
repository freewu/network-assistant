import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'server_concurrency_calc_lang.dart';
import 'server_concurrency_calc_page.dart';

Widget _builder(BuildContext context) => const ServerConcurrencyCalcPage();

/// 「服务器并发与带宽估算器」的工具卡片元数据。
ToolInfo get serverConcurrencyCalcTool => ToolInfo(
  id: 'server_concurrency_calc',
  lang: kServerConcurrencyCalcLang,
  icon: Icons.speed_rounded,
  color: AppColors.primary,
  category: ToolCategory.ops,
  builder: _builder,
);
