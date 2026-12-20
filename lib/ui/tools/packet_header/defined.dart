import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'packet_header_lang.dart';
import 'packet_header_page.dart';

Widget _builder(BuildContext context) => const PacketHeaderPage();

/// 「报文头部可视化」的工具卡片元数据。
ToolInfo get packetHeaderTool => ToolInfo(
  id: 'packet_header',
  lang: kPacketHeaderLang,
  icon: Icons.view_agenda_outlined,
  color: AppColors.secondary,
  category: ToolCategory.visualization,
  builder: _builder,
);
