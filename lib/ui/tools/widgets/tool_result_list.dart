import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import 'tool_field.dart';
import 'tool_page.dart';

/// 结果列表里的一行：左边标签，右边等宽数值。
@immutable
class ToolValue {
  const ToolValue(this.label, this.value, {this.note});

  final String label;

  /// 已经格式化好的值（含单位 / 分隔符），为空串时显示「—」。
  final String value;

  /// 数值下方的一行小字说明（可选）。
  final String? note;
}

/// 多行结果卡：网络工具大多一次算出好几个值（网络地址、广播、可用范围…），
/// 每行右侧带一个复制按钮，方便直接贴进工单或配置里。
class ToolResultList extends StatelessWidget {
  const ToolResultList({
    super.key,
    required this.title,
    required this.values,
    this.icon = Icons.fact_check_outlined,
    this.copyMessage,
    this.trailing,
  });

  final String title;
  final List<ToolValue> values;
  final IconData icon;

  /// 点复制后的提示文案；为空时不显示复制按钮。
  final String? copyMessage;

  /// 标题行右侧的附加控件。
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ToolSection(
      title: title,
      icon: icon,
      trailing: trailing,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, value) in values.indexed) ...[
            if (index > 0)
              Divider(
                height: 13,
                color: AppColors.outline.withValues(alpha: 0.6),
              ),
            _ValueRow(value: value, copyMessage: copyMessage),
          ],
        ],
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({required this.value, this.copyMessage});

  final ToolValue value;
  final String? copyMessage;

  @override
  Widget build(BuildContext context) {
    final display = value.value.isEmpty ? '—' : value.value;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Text(
              value.label,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
                height: 1.5,
              ),
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(
                display,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                  color: value.value.isEmpty
                      ? AppColors.textSecondary
                      : AppColors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (value.note != null) ...[
                const SizedBox(height: 2),
                Text(
                  value.note!,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10.5,
                    height: 1.45,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (copyMessage != null && value.value.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: SizedBox(
              width: 26,
              height: 24,
              child: IconButton(
                padding: EdgeInsets.zero,
                iconSize: 14,
                tooltip: copyMessage,
                icon: Icon(Icons.copy_rounded, color: AppColors.textSecondary),
                onPressed: () =>
                    copyToolText(context, value.value, copyMessage!),
              ),
            ),
          ),
      ],
    );
  }
}
