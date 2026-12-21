import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// 卡片右上角的置顶图钉：点一下置顶，再点一下取消。
///
/// 工具页与命令页共用，置顶时用实心图钉与主题色，未置顶时用空心图钉。
/// 图钉统一向右倾斜 30 度展示。
class PinButton extends StatelessWidget {
  const PinButton({
    super.key,
    required this.pinned,
    required this.tooltip,
    required this.onPressed,
  });

  /// 是否已置顶，决定图钉样式。
  final bool pinned;

  /// 图钉的提示文案（置顶 / 取消置顶）。
  final String tooltip;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = pinned ? AppColors.primary : AppColors.textSecondary;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: pinned
            ? AppColors.primary.withValues(alpha: 0.14)
            : Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: Transform.rotate(
              angle: 30 * math.pi / 180,
              child: Icon(
                pinned ? Icons.push_pin : Icons.push_pin_outlined,
                size: 14,
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
