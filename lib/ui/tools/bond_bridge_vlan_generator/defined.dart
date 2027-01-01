import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../tool_category.dart';
import '../tool_info.dart';
import 'bond_bridge_vlan_generator_lang.dart';
import 'bond_bridge_vlan_generator_page.dart';

Widget _builder(BuildContext context) => const BondBridgeVlanGeneratorPage();

ToolInfo get bondBridgeVlanGeneratorTool => ToolInfo(
  id: 'bond_bridge_vlan_generator',
  lang: kNetBondBridgeVlanGeneratorLang,
  icon: Icons.hub_rounded,
  color: AppColors.primary,
  category: ToolCategory.ops,
  builder: _builder,
);
