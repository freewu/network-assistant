import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'dns_record_check_lang.dart';
import 'dns_record_check_page.dart';

Widget _builder(BuildContext context) => const DnsRecordCheckPage();

/// 「DNS 记录校验器」的工具卡片元数据。
ToolInfo get dnsRecordCheckTool => ToolInfo(
  id: 'dns_record_check',
  lang: kDnsRecordCheckLang,
  icon: Icons.dns_outlined,
  color: AppColors.secondary,
  category: ToolCategory.diagnostics,
  builder: _builder,
);
