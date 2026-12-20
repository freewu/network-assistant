import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'ssh_key_gen_lang.dart';
import 'ssh_key_gen_page.dart';

Widget _builder(BuildContext context) => const SshKeyGenPage();

/// 「SSH 密钥生成器」的工具卡片元数据。
ToolInfo get sshKeyGenTool => ToolInfo(
  id: 'ssh_key_gen',
  lang: kSshKeyGenLang,
  icon: Icons.vpn_key_outlined,
  color: AppColors.violet,
  category: ToolCategory.security,
  builder: _builder,
);
