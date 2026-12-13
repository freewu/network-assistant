import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/app_theme.dart';

/// 工具页统一外壳：AppBar + 居中的窄列表（宽屏时不至于拉满整屏）。
///
/// 工具页的 State 一律 `with AppAppearanceAware`，切语言 / 主题时才能真的
/// 重建，所以这里不用 const 子树。
class ToolPage extends StatelessWidget {
  const ToolPage({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
    this.actions,
    this.maxWidth = 720,
  });

  final String title;
  final IconData icon;

  /// 页面内容，按顺序竖排，组与组之间自己留空。
  final List<Widget> children;

  final List<Widget>? actions;

  /// 内容最大宽度，宽屏下居中显示。
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        iconTheme: IconThemeData(color: AppColors.textSecondary),
        actions: actions,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
            children: children,
          ),
        ),
      ),
    );
  }
}

/// 一行小提示：信息 / 警告 / 错误三种语气。
enum ToolHintTone { info, warning, error }

/// 工具页里的一句说明或校验结果，比正文小一号。
class ToolHint extends StatelessWidget {
  const ToolHint(
    this.text, {
    super.key,
    this.tone = ToolHintTone.info,
    this.icon,
  });

  final String text;
  final ToolHintTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (color, defaultIcon) = switch (tone) {
      ToolHintTone.info => (
        AppColors.textSecondary,
        Icons.info_outline_rounded,
      ),
      ToolHintTone.warning => (AppColors.warning, Icons.warning_amber_rounded),
      ToolHintTone.error => (AppColors.error, Icons.error_outline_rounded),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon ?? defaultIcon, size: 14, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: color, fontSize: 11.5, height: 1.55),
          ),
        ),
      ],
    );
  }
}

/// 复制一段文本并提示；工具页各处的「复制」按钮共用。
Future<void> copyToolText(
  BuildContext context,
  String text,
  String message,
) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
}

/// 带 tab 的工具页外壳：AppBar + TabBar + 每个 tab 一个居中的列表。
///
/// 各 tab 的内容直接给一列组件（不必自己套 ListView / 居中）。
class ToolTabbedPage extends StatelessWidget {
  const ToolTabbedPage({
    super.key,
    required this.title,
    required this.icon,
    required this.controller,
    required this.tabs,
    required this.children,
    this.actions,
    this.maxWidth = 720,
  });

  final String title;
  final IconData icon;
  final TabController controller;

  /// tab 名称，顺序与 [children] 一致。
  final List<String> tabs;

  /// 各 tab 的内容（一列组件）。
  final List<Widget> children;

  final List<Widget>? actions;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        iconTheme: IconThemeData(color: AppColors.textSecondary),
        actions: actions,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: TabBar(
              controller: controller,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorWeight: 2,
              dividerColor: Colors.transparent,
              labelStyle: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w400,
              ),
              labelPadding: EdgeInsets.zero,
              tabs: [
                for (final label in tabs) Tab(height: 38, child: Text(label)),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: controller,
              children: [
                for (final child in children)
                  Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxWidth),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                        children: [child],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
