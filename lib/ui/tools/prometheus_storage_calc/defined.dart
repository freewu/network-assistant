import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'prometheus_storage_calc_lang.dart';
import 'prometheus_storage_calc_page.dart';

Widget _builder(BuildContext context) => const PrometheusStorageCalcPage();

/// 「Prometheus 存储容量估算器」的工具卡片元数据。
ToolInfo get prometheusStorageCalcTool => ToolInfo(
  id: 'prometheus_storage_calc',
  lang: kPrometheusStorageCalcLang,
  icon: Icons.stacked_line_chart_rounded,
  color: AppColors.secondary,
  category: ToolCategory.ops,
  builder: _builder,
);
