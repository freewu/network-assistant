import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'docker_daemon_json_generator_lang.dart';
import 'docker_daemon_json_generator_page.dart';

Widget _builder(BuildContext context) => const DockerDaemonJsonGeneratorPage();

/// 「Docker daemon.json 生成器」的工具卡片元数据。
ToolInfo get dockerDaemonJsonGeneratorTool => ToolInfo(
  id: 'docker_daemon_json_generator',
  lang: kDockerDaemonJsonGeneratorLang,
  icon: Icons.settings_applications_rounded,
  color: AppColors.secondary,
  category: ToolCategory.ops,
  builder: _builder,
);
