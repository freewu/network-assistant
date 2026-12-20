import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'acl_tool_lang.dart';
import 'acl_tool_page.dart';

Widget _builder(BuildContext context) => const AclToolPage();

/// 「ACL 规则助手」的工具卡片元数据。
ToolInfo get aclToolInfo => ToolInfo(
  id: 'acl_tool',
  lang: kAclToolLang,
  icon: Icons.shield_outlined,
  color: AppColors.orange,
  category: ToolCategory.routing,
  builder: _builder,
);
