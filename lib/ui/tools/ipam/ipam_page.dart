import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_table.dart';
import 'ipam.dart';
import 'ipam_lang.dart';
import 'ipam_strings.dart';

/// 「IPAM 地址规划器」：管理基础网段内的子网分配，检测重叠并寻找下一个可用子网。
class IpamPage extends StatefulWidget {
  const IpamPage({super.key});

  @override
  State<IpamPage> createState() => _IpamPageState();
}

class _IpamPageState extends State<IpamPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('ipam');
  late final TextEditingController _base = _draft.controller(
    'base',
    kIpamSampleBase,
  );
  late final TextEditingController _alloc = _draft.controller(
    'alloc',
    kIpamSampleAllocations,
  );
  late final TextEditingController _nextPrefix = _draft.controller(
    'nextPrefix',
    '$kIpamSampleNextPrefix',
  );

  String _t(String key) => toolStr(kIpamStrings, key);

  @override
  void dispose() {
    _base.dispose();
    _alloc.dispose();
    _nextPrefix.dispose();
    super.dispose();
  }

  void _setPrefix(int value) {
    _nextPrefix.text = '$value';
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final nextPrefix = int.tryParse(_nextPrefix.text.trim()) ?? 24;
    final result = planIpam(_base.text, _alloc.text, nextPrefix);
    final base = result.base;
    return ToolPage(
      title: toolText(kIpamLang).name,
      icon: Icons.account_tree_outlined,
      children: [
        ToolSection(
          icon: Icons.tune_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolTextField(
                label: _t('base'),
                controller: _base,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              ToolNumberField(
                label: _t('nextPrefix'),
                controller: _nextPrefix,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final prefix in kIpamPrefixes)
                    ActionChip(
                      label: Text(
                        '/$prefix',
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      onPressed: () => _setPrefix(prefix),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              ToolTextArea(
                label: _t('allocations'),
                controller: _alloc,
                minLines: 6,
                maxLines: 12,
                onChanged: (_) => setState(() {}),
              ),
              if (result.error != null) ...[
                const SizedBox(height: 8),
                ToolHint(_t('errInvalidBase'), tone: ToolHintTone.error),
              ],
              if (result.invalidLines.isNotEmpty) ...[
                const SizedBox(height: 8),
                ToolHint(
                  toolStrF(kIpamStrings, 'invalidLines', [
                    result.invalidLines.join(', '),
                  ]),
                  tone: ToolHintTone.warning,
                ),
              ],
              if (result.overlaps.isNotEmpty) ...[
                const SizedBox(height: 8),
                ToolHint(
                  toolStrF(kIpamStrings, 'overlaps', [
                    result.overlaps
                        .map((item) => '${item.a} ↔ ${item.b}')
                        .join('; '),
                  ]),
                  tone: ToolHintTone.warning,
                ),
              ],
            ],
          ),
        ),
        if (base != null) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _Chip(label: base.cidr, color: AppColors.primary),
              _Chip(
                label: toolStrF(kIpamStrings, 'totalAddresses', [
                  _fmt(base.size),
                ]),
              ),
              _Chip(
                label: toolStrF(kIpamStrings, 'allocated', [
                  _fmt(result.allocatedSize),
                ]),
                color: AppColors.orange,
              ),
              _Chip(
                label: toolStrF(kIpamStrings, 'free', [_fmt(result.freeSize)]),
                color: AppColors.tertiary,
              ),
              _Chip(
                label: toolStrF(kIpamStrings, 'utilization', [
                  result.utilizationPercent.toStringAsFixed(2),
                ]),
                color: AppColors.secondary,
              ),
            ],
          ),
          const SizedBox(height: 10),
          ToolSection(
            icon: Icons.check_circle_outline_rounded,
            title: _t('nextFree'),
            child: result.nextFree != null
                ? SelectableText(
                    result.nextFree!,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.tertiary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  )
                : Text(
                    _t('noFree'),
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
          const SizedBox(height: 10),
          ToolTable(
            title: _t('allocationList'),
            icon: Icons.list_alt_rounded,
            headers: [_t('name'), _t('cidr'), _t('count'), _t('status')],
            flex: const [3, 4, 2, 3],
            rows: [
              for (final row in result.allocations)
                [
                  ToolCell(row.name),
                  ToolCell(row.valid ? row.cidr : row.input, mono: true),
                  ToolCell(row.valid ? _fmt(row.size) : '—', mono: true),
                  _statusCell(row),
                ],
            ],
          ),
          const SizedBox(height: 10),
          ToolTable(
            title: _t('freeRanges'),
            icon: Icons.space_bar_rounded,
            headers: [_t('range'), _t('size')],
            flex: const [4, 2],
            rows: [
              for (final range in result.freeRanges)
                [
                  ToolCell('${range.start} ~ ${range.end}', mono: true),
                  ToolCell(_fmt(range.size), mono: true),
                ],
            ],
          ),
        ],
      ],
    );
  }

  ToolCell _statusCell(IpamAllocationRow row) {
    if (!row.valid) {
      return ToolCell(_t('invalidLine'), color: AppColors.error);
    }
    if (!row.insideBase) {
      return ToolCell(_t('outside'), color: AppColors.orange);
    }
    if (row.overlap) {
      return ToolCell(_t('overlap'), color: AppColors.error);
    }
    return ToolCell(_t('ok'), color: AppColors.tertiary);
  }

  String _fmt(int value) {
    final text = '$value';
    if (text.length <= 3) return text;
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      if (i > 0 && (text.length - i) % 3 == 0) buffer.write(',');
      buffer.write(text[i]);
    }
    return buffer.toString();
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effective = color ?? AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: effective.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: effective,
        ),
      ),
    );
  }
}
