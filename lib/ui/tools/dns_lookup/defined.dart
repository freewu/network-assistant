import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'dns_lookup_lang.dart';
import 'dns_lookup_page.dart';

Widget _builder(BuildContext context) => const DnsLookupPage();

/// 「DNS 查询」的工具卡片元数据（需要联网）。
ToolInfo get dnsLookupTool => ToolInfo(
  id: 'dns_lookup',
  lang: kDnsLookupLang,
  icon: Icons.dns_rounded,
  color: AppColors.secondary,
  category: ToolCategory.diagnostics,
  builder: _builder,
  needsNetwork: true,
);
