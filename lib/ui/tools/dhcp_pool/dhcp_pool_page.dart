import 'package:flutter/material.dart';

import '../../../core/ipv4.dart';
import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../state/settings_controller.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'dhcp_config.dart';
import 'dhcp_pool.dart';
import 'dhcp_pool_lang.dart';
import 'dhcp_pool_strings.dart';

/// 「DHCP 地址池」：算出扣掉静态占用后的可分配区间，并生成华为 / 思科配置。
class DhcpPoolPage extends StatefulWidget {
  const DhcpPoolPage({super.key});

  @override
  State<DhcpPoolPage> createState() => _DhcpPoolPageState();
}

class _DhcpPoolPageState extends State<DhcpPoolPage>
    with SingleTickerProviderStateMixin, AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('dhcp_pool');
  late final TabController _tabs = TabController(
    length: kDhcpTabCount,
    initialIndex:
        (_draft.integer('tab') ?? currentSettings?.toolTabFor('dhcp_pool') ?? 0)
            .clamp(0, kDhcpTabCount - 1),
    vsync: this,
  )..addListener(_onTabChanged);

  late final TextEditingController _subnet = _draft.controller(
    'subnet',
    '192.168.10.0/24',
  );
  late final TextEditingController _gateway = _draft.controller('gateway', '');
  late final TextEditingController _reserved = _draft.controller(
    'reserved',
    '192.168.10.10\n192.168.10.20-192.168.10.30',
  );
  late final TextEditingController _poolName = _draft.controller(
    'poolName',
    'OFFICE',
  );
  late final TextEditingController _dns = _draft.controller(
    'dns',
    '223.5.5.5 114.114.114.114',
  );

  String _t(String key) => toolStr(kDhcpPoolStrings, key);

  @override
  void dispose() {
    _tabs
      ..removeListener(_onTabChanged)
      ..dispose();
    _subnet.dispose();
    _gateway.dispose();
    _reserved.dispose();
    _poolName.dispose();
    _dns.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (!mounted) return;
    if (!_tabs.indexIsChanging) _draft.set('tab', _tabs.index);
    setState(() {});
  }

  DhcpPlan? get _plan => planDhcp(
    subnetText: _subnet.text,
    gatewayText: _gateway.text,
    reservedText: _reserved.text,
  );

  List<String> get _dnsList => _dns.text
      .split(RegExp(r'[\s,]+'))
      .where((item) => item.isNotEmpty)
      .toList();

  @override
  Widget build(BuildContext context) {
    return ToolTabbedPage(
      title: toolText(kDhcpPoolLang).name,
      icon: Icons.router_outlined,
      controller: _tabs,
      tabs: [_t('tabCalc'), _t('tabConfig')],
      children: [_calcTab(), _configTab()],
    );
  }

  Widget _calcTab() {
    final plan = _plan;
    final subnetText = _subnet.text.trim();
    final gatewayText = _gateway.text.trim();
    final gatewayValue = gatewayText.isEmpty ? null : parseIpv4(gatewayText);
    final gatewayOutside =
        plan != null &&
        gatewayValue != null &&
        (gatewayValue & maskForPrefix(plan.subnet.prefix)) !=
            plan.subnet.network;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: Column(
            children: [
              ToolTextField(
                label: toolStr(kToolCommon, 'network'),
                controller: _subnet,
                hint: _t('subnetHint'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              ToolTextField(
                label: _t('gateway'),
                controller: _gateway,
                hint: _t('gatewayHint'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              ToolTextArea(
                label: _t('reserved'),
                controller: _reserved,
                hint: _t('reservedHint'),
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (subnetText.isEmpty)
          ToolHint(toolStr(kToolCommon, 'emptyHint'))
        else if (plan == null)
          ToolHint(_t('subnetError'), tone: ToolHintTone.error)
        else ...[
          if (gatewayValue == null && gatewayText.isNotEmpty)
            ToolHint(_t('gatewayError'), tone: ToolHintTone.error),
          if (gatewayOutside)
            ToolHint(_t('gatewayOutside'), tone: ToolHintTone.warning),
          const SizedBox(height: 12),
          ToolResultList(
            title: _t('result'),
            icon: Icons.router_outlined,
            values: [
              ToolValue(_t('pool'), plan.poolText),
              ToolValue(_t('assignable'), '${plan.assignableCount}'),
              ToolValue(
                _t('free'),
                plan.freeRanges.isEmpty
                    ? _t('noFree')
                    : plan.freeRanges.map((range) => range.text).join('\n'),
              ),
              ToolValue(
                _t('excluded'),
                plan.excludedForConfig.map((range) => range.text).join('\n'),
              ),
              ToolValue(
                toolStr(kToolCommon, 'mask'),
                formatIpv4(plan.subnet.mask),
              ),
            ],
            copyMessage: toolStr(kToolCommon, 'copied'),
          ),
        ],
      ],
    );
  }

  Widget _configTab() {
    final plan = _plan;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolSection(
          title: _t('configInput'),
          icon: Icons.tune_rounded,
          child: Column(
            children: [
              ToolTextField(
                label: _t('poolName'),
                controller: _poolName,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              ToolTextField(
                label: _t('dns'),
                controller: _dns,
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (plan == null)
          ToolHint(_t('subnetError'), tone: ToolHintTone.error)
        else ...[
          _ConfigCard(
            title: _t('huawei'),
            icon: Icons.memory_rounded,
            code: huaweiDhcpConfig(
              plan,
              poolName: _poolName.text.trim().isEmpty
                  ? 'POOL1'
                  : _poolName.text.trim(),
              dns: _dnsList,
            ),
          ),
          const SizedBox(height: 12),
          _ConfigCard(
            title: _t('cisco'),
            icon: Icons.router_rounded,
            code: ciscoDhcpConfig(
              plan,
              poolName: _poolName.text.trim().isEmpty
                  ? 'POOL1'
                  : _poolName.text.trim(),
              dns: _dnsList,
            ),
          ),
          const SizedBox(height: 10),
          ToolHint(_t('note')),
        ],
      ],
    );
  }
}

class _ConfigCard extends StatelessWidget {
  const _ConfigCard({
    required this.title,
    required this.icon,
    required this.code,
  });

  final String title;
  final IconData icon;
  final String code;

  @override
  Widget build(BuildContext context) {
    return ToolSection(
      title: title,
      icon: icon,
      trailing: TextButton.icon(
        onPressed: () =>
            copyToolText(context, code, toolStr(kToolCommon, 'copied')),
        icon: const Icon(Icons.copy_rounded, size: 14),
        label: Text(toolStr(kDhcpPoolStrings, 'copy')),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: const TextStyle(fontSize: 11.5),
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.outline),
        ),
        child: SelectableText(
          code,
          style: const TextStyle(
            fontSize: 12,
            height: 1.55,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
