import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'disk_watermark_lang.dart';
import 'disk_watermark_page.dart';

Widget _builder(BuildContext context) => const DiskWatermarkPage();

/// 「磁盘水位预估」的工具卡片元数据。
ToolInfo get diskWatermarkTool => ToolInfo(
  id: 'disk_watermark',
  lang: kDiskWatermarkLang,
  icon: Icons.storage_outlined,
  color: AppColors.orange,
  category: ToolCategory.ops,
  builder: _builder,
);
