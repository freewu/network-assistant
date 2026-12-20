import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'dns_servers_lang.dart';
import 'dns_servers_page.dart';

Widget _builder(BuildContext context) => const DnsServersPage();

/// 「DNS 服务器」的工具卡片元数据（静态表，离线可用）。
ToolInfo get dnsServersTool => ToolInfo(
  id: 'dns_servers',
  lang: kDnsServersLang,
  icon: Icons.dns_outlined,
  color: AppColors.tertiary,
  category: ToolCategory.diagnostics,
  builder: _builder,
);
