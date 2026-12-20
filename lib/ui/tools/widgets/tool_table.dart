import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import 'tool_field.dart';

/// 表格里的一格：文本 + 可选语义颜色（用于「告警 / 错误 / 正常」这类标签）。
@immutable
class ToolCell {
  const ToolCell(this.text, {this.color, this.mono = false});

  final String text;
  final Color? color;
  final bool mono;
}

/// 工具页通用的轻量表格：等宽列 + 横向自适应，行多时直接向下展开。
class ToolTable extends StatelessWidget {
  const ToolTable({
    super.key,
    required this.title,
    required this.headers,
    required this.rows,
    this.icon = Icons.table_rows_outlined,
    this.flex = const <int>[],
    this.emptyText,
  });

  final String title;
  final IconData icon;
  final List<String> headers;
  final List<List<ToolCell>> rows;

  /// 每列宽度比例；不传时等宽分配。
  final List<int> flex;
  final String? emptyText;

  int _flexOf(int index) {
    if (index < flex.length && flex[index] > 0) return flex[index];
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final columnCount = headers.length;
    return ToolSection(
      title: title,
      icon: icon,
      child: rows.isEmpty
          ? Text(
              emptyText ?? '—',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    for (var i = 0; i < columnCount; i++)
                      Expanded(
                        flex: _flexOf(i),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Text(
                            headers[i],
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Divider(
                  height: 1,
                  color: AppColors.outline.withValues(alpha: 0.7),
                ),
                for (final (index, row) in rows.indexed) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < columnCount; i++)
                          Expanded(
                            flex: _flexOf(i),
                            child: Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Text(
                                i < row.length ? row[i].text : '—',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  height: 1.4,
                                  fontWeight:
                                      (i < row.length ? row[i].mono : false)
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color:
                                      (i < row.length ? row[i].color : null) ??
                                      AppColors.textPrimary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (index < rows.length - 1)
                    Divider(
                      height: 1,
                      color: AppColors.outline.withValues(alpha: 0.35),
                    ),
                ],
              ],
            ),
    );
  }
}
