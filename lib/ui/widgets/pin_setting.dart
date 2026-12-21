import 'package:flutter/material.dart';

import '../../l10n/app_i18n.dart';
import '../../state/settings_controller.dart';
import '../../theme/app_theme.dart';
import '../tools/widgets/tool_select.dart';
import 'settings_card.dart';

/// 置顶设置：工具与命令手册各自最多能置顶几个（2 ~ 5，默认 3）。
///
/// 置顶动作本身在工具页与命令页卡片右上角的图钉，这里只调上限，
/// 顺带显示工具与命令手册当前各置顶了几个，方便对照。
class PinSetting extends StatelessWidget {
  const PinSetting({super.key, required this.controller});

  final SettingsController controller;

  @override
  Widget build(BuildContext context) {
    return SettingsCard(
      icon: Icons.push_pin_outlined,
      title: t.settingsPinned,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ToolSelect<int>(
            key: const Key('settings-pinned-limit'),
            label: t.settingsPinnedLimit,
            value: controller.pinnedLimit,
            items: SettingsController.pinnedLimitOptions,
            labelOf: (limit) => '$limit',
            onChanged: controller.setPinnedLimit,
          ),
          const SizedBox(height: 8),
          _PinCountRow(
            key: const Key('settings-pinned-tools-count'),
            icon: Icons.apps_rounded,
            label: t.toolsTitle,
            count: t.pinnedCount(
              controller.pinnedTools.length,
              controller.pinnedLimit,
            ),
          ),
          const SizedBox(height: 4),
          _PinCountRow(
            key: const Key('settings-pinned-commands-count'),
            icon: Icons.terminal_rounded,
            label: ct.title,
            count: ct.pinnedCount(
              controller.pinnedCommands.length,
              controller.pinnedLimit,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            t.settingsPinnedHint,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10.5,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// 设置页里的一行置顶计数：图标 + 类型名，右侧是「已置顶 x / y」。
class _PinCountRow extends StatelessWidget {
  const _PinCountRow({
    super.key,
    required this.icon,
    required this.label,
    required this.count,
  });

  final IconData icon;
  final String label;
  final String count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 13, color: AppColors.textSecondary),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
        ),
        const Spacer(),
        Text(
          count,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
        ),
      ],
    );
  }
}
