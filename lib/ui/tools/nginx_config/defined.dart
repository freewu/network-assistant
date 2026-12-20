import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'nginx_config_lang.dart';
import 'nginx_config_page.dart';

Widget _builder(BuildContext context) => const NginxConfigPage();

/// 「nginx 配置生成器」的工具卡片元数据。
ToolInfo get nginxConfigTool => ToolInfo(
  id: 'nginx_config',
  lang: kNginxConfigLang,
  icon: Icons.http_rounded,
  color: AppColors.tertiary,
  category: ToolCategory.security,
  builder: _builder,
);
