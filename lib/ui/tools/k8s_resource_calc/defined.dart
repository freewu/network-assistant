import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'k8s_resource_calc_lang.dart';
import 'k8s_resource_calc_page.dart';

Widget _builder(BuildContext context) => const K8sResourceCalcPage();

/// 「K8s 节点与 Pod 资源规划计算器」的工具卡片元数据。
ToolInfo get k8sResourceCalcTool => ToolInfo(
  id: 'k8s_resource_calc',
  lang: kK8sResourceCalcLang,
  icon: Icons.memory_rounded,
  color: AppColors.secondary,
  category: ToolCategory.ops,
  builder: _builder,
);
