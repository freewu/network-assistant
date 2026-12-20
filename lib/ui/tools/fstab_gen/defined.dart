import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'fstab_gen_lang.dart';
import 'fstab_gen_page.dart';

Widget _builder(BuildContext context) => const FstabGenPage();

/// 「Fstab 生成与校验」的工具卡片元数据。
ToolInfo get fstabGenTool => ToolInfo(
  id: 'fstab_gen',
  lang: kFstabGenLang,
  icon: Icons.storage_rounded,
  color: AppColors.secondary,
  category: ToolCategory.ops,
  builder: _builder,
);
