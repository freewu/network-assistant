import 'package:flutter/material.dart';

import '../../l10n/app_i18n.dart';
import '../../l10n/app_language.dart';
import '../../theme/app_theme.dart';

/// 工具页的分类。
///
/// 枚举顺序即工具页分类分区与分类下拉的展示顺序。
enum ToolCategory {
  addressing,
  routing,
  diagnostics,
  visualization,
  ops,
  security,
}

/// 各分类在五种语言下的名称。
const Map<AppLanguage, Map<ToolCategory, String>> kToolCategoryNames =
    <AppLanguage, Map<ToolCategory, String>>{
      AppLanguage.zhHans: <ToolCategory, String>{
        ToolCategory.addressing: '地址与子网',
        ToolCategory.routing: '路由与交换',
        ToolCategory.diagnostics: '诊断与查询',
        ToolCategory.visualization: '协议与可视化',
        ToolCategory.ops: '系统运维',
        ToolCategory.security: '安全与配置',
      },
      AppLanguage.zhHant: <ToolCategory, String>{
        ToolCategory.addressing: '位址與子網路',
        ToolCategory.routing: '路由與交換',
        ToolCategory.diagnostics: '診斷與查詢',
        ToolCategory.visualization: '協定與視覺化',
        ToolCategory.ops: '系統維運',
        ToolCategory.security: '安全與設定',
      },
      AppLanguage.en: <ToolCategory, String>{
        ToolCategory.addressing: 'Addressing & Subnets',
        ToolCategory.routing: 'Routing & Switching',
        ToolCategory.diagnostics: 'Diagnostics & Lookup',
        ToolCategory.visualization: 'Protocols & Visuals',
        ToolCategory.ops: 'System Ops',
        ToolCategory.security: 'Security & Config',
      },
      AppLanguage.ja: <ToolCategory, String>{
        ToolCategory.addressing: 'アドレスとサブネット',
        ToolCategory.routing: 'ルーティングとスイッチング',
        ToolCategory.diagnostics: '診断と検索',
        ToolCategory.visualization: 'プロトコルと可視化',
        ToolCategory.ops: 'システム運用',
        ToolCategory.security: 'セキュリティと設定',
      },
      AppLanguage.es: <ToolCategory, String>{
        ToolCategory.addressing: 'Direcciones y subredes',
        ToolCategory.routing: 'Enrutamiento y conmutación',
        ToolCategory.diagnostics: 'Diagnóstico y consultas',
        ToolCategory.visualization: 'Protocolos y visualización',
        ToolCategory.ops: 'Operación de sistemas',
        ToolCategory.security: 'Seguridad y configuración',
      },
    };

/// 当前语言下的分类名称；缺失时回落简体中文，再缺就显示枚举名。
String toolCategoryName(ToolCategory category) =>
    kToolCategoryNames[appLanguage]?[category] ??
    kToolCategoryNames[AppLanguage.zhHans]?[category] ??
    category.name;

/// 分类对应的图标（筛选条与分区标题共用）。
IconData toolCategoryIcon(ToolCategory category) => switch (category) {
  ToolCategory.addressing => Icons.lan_outlined,
  ToolCategory.routing => Icons.alt_route_rounded,
  ToolCategory.diagnostics => Icons.troubleshoot_rounded,
  ToolCategory.visualization => Icons.insights_rounded,
  ToolCategory.ops => Icons.dns_outlined,
  ToolCategory.security => Icons.shield_outlined,
};

/// 分类配色：按分类顺序循环取用当前主题的强调色，与命令页一致。
Color toolCategoryColor(ToolCategory category) {
  final accents = AppColors.accents;
  return accents[category.index % accents.length];
}
