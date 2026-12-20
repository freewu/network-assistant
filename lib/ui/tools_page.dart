import 'package:flutter/material.dart';

import '../l10n/app_i18n.dart';
import '../state/app_appearance.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import 'tools/tool_catalog.dart';
import 'tools/tool_category.dart';
import 'tools/tool_info.dart';
import 'widgets/filter_bar.dart';

/// 「工具」页：以应用商店的风格列出内置小工具，点开即可使用。
///
/// 卡片右上角的图钉可以把工具置顶，置顶的工具排在页面上方；
/// 最多能置顶几个由设置页的「置顶数量」决定（2 ~ 5，默认 3）。
/// 工具按 [ToolCategory] 分区展示，搜索框按名称、卖点与分类名过滤
/// （大小写不敏感），分类下拉可以只看某一类工具。
class ToolsPage extends StatelessWidget {
  const ToolsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // 工具页在工具 tab 的内嵌 Navigator 里，外层 setState 不会重跑路由 builder，
    // 所以自己监听设置：置顶数量、置顶项变了要立刻刷新列表。
    return ListenableBuilder(
      listenable: currentSettings ?? appAppearanceRevision,
      // 不能返回 const：语言 / 配色切换后要真的重建，否则文案不会跟着变
      builder: (context, _) => _ToolsBody(),
    );
  }
}

class _ToolsBody extends StatefulWidget {
  const _ToolsBody();

  @override
  State<_ToolsBody> createState() => _ToolsBodyState();
}

class _ToolsBodyState extends State<_ToolsBody> {
  final TextEditingController _search = TextEditingController();

  /// 当前的搜索关键词（原样保存，比较时再转小写）。
  String _query = '';

  /// 当前选中的分类；null 表示「全部」。
  ToolCategory? _category;

  bool get _searching => _query.trim().isNotEmpty;

  bool get _filtering => _searching || _category != null;

  /// 按分类筛选，再按名称、卖点与分类名过滤。
  ///
  /// 搜索时与命令页一样做全局检索，不受分类下拉影响；关键词前后空格忽略、
  /// 大小写不敏感，输入分类名也能搜出该类下的工具。
  List<ToolInfo> get _matched {
    final query = _query.trim().toLowerCase();
    return <ToolInfo>[
      for (final tool in visibleTools)
        if ((_searching || _category == null || tool.category == _category) &&
            (query.isEmpty ||
                tool.name.toLowerCase().contains(query) ||
                tool.tagline.toLowerCase().contains(query) ||
                toolCategoryName(tool.category).toLowerCase().contains(query)))
          tool,
    ];
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _search.clear();
    setState(() => _query = '');
  }

  void _selectCategory(ToolCategory? category) {
    if (_category == category) return;
    setState(() => _category = category);
  }

  Future<void> _togglePin(BuildContext context, ToolInfo tool) async {
    final settings = currentSettings;
    if (settings == null) return;
    final ok = await settings.togglePinned(tool.id);
    if (ok || !context.mounted) return;
    // 顶满了：提示上限，顺便告诉用户去哪里改
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(t.toolPinLimit(settings.pinnedLimit)),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final settings = currentSettings;
    final pinnedIds = settings?.pinnedTools ?? const <String>[];
    final limit =
        settings?.pinnedLimit ?? SettingsController.defaultPinnedTools;

    // 置顶项与其余工具都保持工具表里的顺序，置顶不会打乱原有相对次序
    final pinned = <ToolInfo>[];
    final others = <ToolInfo>[];
    for (final tool in visibleTools) {
      (pinnedIds.contains(tool.id) ? pinned : others).add(tool);
    }

    final matched = _matched;
    // 未搜索 / 未筛选时按分类分区：置顶区单列，其余工具各归各类。
    final showPinned = !_filtering && pinned.isNotEmpty;
    final grouped = showPinned ? others : visibleTools;
    return Column(
      children: [
        _buildHeader(),
        _buildFilterRow(),
        Expanded(
          child: CustomScrollView(
            slivers: [
              if (_filtering) ...[
                if (matched.isEmpty)
                  _emptyResults()
                else ...[
                  _sectionHeader(
                    icon: _searching
                        ? Icons.search_rounded
                        : toolCategoryIcon(_category!),
                    title: _searching
                        ? t.toolsSearchResults
                        : toolCategoryName(_category!),
                    trailing: t.toolsCount(matched.length),
                  ),
                  _grid(matched, pinned: false, onTogglePin: _togglePin),
                ],
              ] else ...[
                if (showPinned) ...[
                  _sectionHeader(
                    icon: Icons.push_pin_rounded,
                    title: t.toolsPinned,
                    trailing: t.pinnedCount(pinned.length, limit),
                  ),
                  _grid(pinned, pinned: true, onTogglePin: _togglePin),
                ],
                for (final category in ToolCategory.values)
                  if (grouped.any((tool) => tool.category == category)) ...[
                    _sectionHeader(
                      icon: toolCategoryIcon(category),
                      title: toolCategoryName(category),
                      trailing: t.toolsCount(
                        grouped
                            .where((tool) => tool.category == category)
                            .length,
                      ),
                    ),
                    _grid(
                      <ToolInfo>[
                        for (final tool in grouped)
                          if (tool.category == category) tool,
                      ],
                      pinned: false,
                      onTogglePin: _togglePin,
                    ),
                  ],
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 20)),
            ],
          ),
        ),
      ],
    );
  }

  /// 搜索框 + 分类下拉同一行（搜索时下拉让位，搜索框铺满），与命令页一致。
  Widget _buildFilterRow() {
    return Padding(
      padding: kFilterBarPadding,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final field = _searchField();
          if (_searching) return field;
          final selectWidth = categorySelectWidth(constraints.maxWidth);
          return SizedBox(
            height: kFilterBarHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: field),
                const SizedBox(width: 8),
                SizedBox(
                  width: selectWidth,
                  child: _CategorySelect(
                    value: _category,
                    onChanged: _selectCategory,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _searchField() {
    return FilterSearchField(
      fieldKey: const Key('tools-search'),
      controller: _search,
      hintText: t.toolsSearchHint,
      clearTooltip: t.toolsSearchClear,
      clearKey: const Key('tools-search-clear'),
      searching: _searching,
      onChanged: (value) => setState(() => _query = value),
      onClear: _clearSearch,
    );
  }

  /// 搜不到时的空态：说明 + 清空按钮。
  Widget _emptyResults() {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 34,
              color: AppColors.textSecondary.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 12),
            Text(
              t.toolsSearchEmpty,
              key: const Key('tools-search-empty'),
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              t.toolsSearchEmptyHint,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            TextButton.icon(
              onPressed: _clearSearch,
              icon: const Icon(Icons.close_rounded, size: 15),
              label: Text(t.toolsSearchClear),
            ),
          ],
        ),
      ),
    );
  }

  Widget _grid(
    List<ToolInfo> tools, {
    required bool pinned,
    required Future<void> Function(BuildContext, ToolInfo) onTogglePin,
  }) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid.builder(
        // 卡片是「上图标、下名称」的方形格子，宽度取 132：1440 宽时排 10 列，
        // 手机（390）排三列
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 132,
          mainAxisExtent: 104,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: tools.length,
        itemBuilder: (context, index) {
          final tool = tools[index];
          return _ToolCard(
            tool: tool,
            pinned: pinned,
            onTogglePin: () => onTogglePin(context, tool),
          );
        },
      ),
    );
  }

  Widget _sectionHeader({
    required IconData icon,
    required String title,
    required String trailing,
  }) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
      sliver: SliverToBoxAdapter(
        child: Row(
          children: [
            Icon(icon, size: 15, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              trailing,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
      child: Row(
        children: [
          Icon(Icons.apps_rounded, size: 19, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            t.toolsTitle,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              t.toolsCount(visibleTools.length),
              style: TextStyle(
                color: AppColors.secondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                t.toolsOffline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 工具分类下拉：选项为「全部」+ 各分类，菜单项里戴上该分类的工具数。
///
/// 外观与命令页的分类下拉保持一致（圆角填充框 + 右侧展开图标）。
class _CategorySelect extends StatelessWidget {
  const _CategorySelect({required this.value, required this.onChanged});

  /// 当前选中的分类，null 表示全部。
  final ToolCategory? value;

  final ValueChanged<ToolCategory?> onChanged;

  int _countOf(ToolCategory category) =>
      visibleTools.where((tool) => tool.category == category).length;

  @override
  Widget build(BuildContext context) {
    return FilterSelectBox(
      boxKey: const Key('tools-category-box'),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<ToolCategory?>(
          key: const Key('tools-category'),
          value: value,
          isDense: true,
          isExpanded: true,
          menuMaxHeight: 380,
          borderRadius: BorderRadius.circular(12),
          dropdownColor: AppColors.surface,
          icon: Icon(
            Icons.expand_more_rounded,
            size: 17,
            color: AppColors.textSecondary,
          ),
          style: TextStyle(
            fontSize: 12.5,
            color: AppColors.textPrimary,
            fontFamily: appTextFontFamily(context),
          ),
          selectedItemBuilder: (context) => [
            _categoryLabel(
              null,
              t.toolsCategoryAll,
              Icons.apps_rounded,
              AppColors.textSecondary,
            ),
            for (final category in ToolCategory.values)
              _categoryLabel(
                category,
                toolCategoryName(category),
                toolCategoryIcon(category),
                toolCategoryColor(category),
              ),
          ],
          items: <DropdownMenuItem<ToolCategory?>>[
            DropdownMenuItem<ToolCategory?>(
              value: null,
              child: Row(
                children: [
                  Icon(
                    Icons.apps_rounded,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      t.toolsCategoryAll,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    '${visibleTools.length}',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            for (final category in ToolCategory.values)
              DropdownMenuItem<ToolCategory?>(
                value: category,
                child: Row(
                  children: [
                    Icon(
                      toolCategoryIcon(category),
                      size: 14,
                      color: toolCategoryColor(category),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        toolCategoryName(category),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      '${_countOf(category)}',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }

  /// 收起状态下的文案：图标 + 分类名（数量只在菜单里展示）。
  Widget _categoryLabel(
    ToolCategory? category,
    String label,
    IconData icon,
    Color color,
  ) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 7),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

/// 商店风格的应用卡片：上面是图标，下面是工具名称（居中，最多两行）。
class _ToolCard extends StatelessWidget {
  const _ToolCard({
    required this.tool,
    required this.pinned,
    required this.onTogglePin,
  });

  final ToolInfo tool;

  /// 是否已置顶，决定图钉的样式与提示文案。
  final bool pinned;

  final VoidCallback onTogglePin;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tool.color.withValues(alpha: 0.14),
            AppColors.surface,
            AppColors.surface,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: tool.color.withValues(alpha: pinned ? 0.55 : 0.28),
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute<void>(builder: tool.pageBuilder)),
                child: Padding(
                  // 右上角留给图钉，图标与名称整体居中
                  padding: const EdgeInsets.fromLTRB(10, 13, 10, 10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  tool.color.withValues(alpha: 0.9),
                                  tool.color.withValues(alpha: 0.55),
                                ],
                              ),
                            ),
                            child: Icon(
                              tool.icon,
                              size: 21,
                              color: AppColors.onPrimary,
                            ),
                          ),
                          // 需要联网的工具在图标右下角标一朵云
                          if (tool.needsNetwork)
                            Positioned(
                              right: -3,
                              bottom: -3,
                              child: Container(
                                padding: const EdgeInsets.all(1.5),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.cloud_queue_rounded,
                                  size: 11,
                                  color: AppColors.secondary,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tool.name,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 2,
            right: 2,
            child: _PinButton(
              key: Key('tool-pin-${tool.id}'),
              pinned: pinned,
              tooltip: pinned ? t.toolUnpin : t.toolPin,
              onPressed: onTogglePin,
            ),
          ),
        ],
      ),
    );
  }
}

/// 卡片右上角的图钉：点一下置顶，再点一下取消。
class _PinButton extends StatelessWidget {
  const _PinButton({
    super.key,
    required this.pinned,
    required this.tooltip,
    required this.onPressed,
  });

  final bool pinned;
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
            child: Icon(
              pinned ? Icons.push_pin : Icons.push_pin_outlined,
              size: 14,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}
