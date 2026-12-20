import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'mac_vendor.dart';
import 'mac_vendor_lang.dart';
import 'mac_vendor_strings.dart';
import 'oui_store.dart';

/// 「MAC 地址厂商」：输入 MAC 地址，从内置 IEEE OUI 数据里查厂商信息。
class MacVendorPage extends StatefulWidget {
  const MacVendorPage({super.key});

  @override
  State<MacVendorPage> createState() => _MacVendorPageState();
}

class _MacVendorPageState extends State<MacVendorPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('mac_vendor');
  late final TextEditingController _input = _draft.controller('input', '');

  MacVendorDatabase? _database;
  bool _loadFailed = false;

  String _t(String key) => toolStr(kMacVendorStrings, key);

  @override
  void initState() {
    super.initState();
    _loadDatabase();
  }

  Future<void> _loadDatabase() async {
    try {
      final database = await OuiStore.instance();
      if (mounted) setState(() => _database = database);
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _setInput(String value) {
    _input.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    setState(() {});
  }

  String _registryLabel(String registry) => switch (registry) {
    'MA-L' => _t('registryMA-L'),
    'MA-M' => _t('registryMA-M'),
    'MA-S' => _t('registryMA-S'),
    'IAB' => _t('registryIAB'),
    _ => registry,
  };

  Widget _buildLookup(MacVendorInput input) {
    if (_loadFailed) {
      return ToolHint(_t('loadFailed'), tone: ToolHintTone.error);
    }
    final database = _database;
    if (database == null) return ToolHint(_t('loading'));

    final matches = database.lookup(input.hex!);
    final copied = toolStr(kToolCommon, 'copied');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (matches.isEmpty) ...[
          ToolResultList(
            title: _t('notFoundTitle'),
            icon: Icons.search_off_rounded,
            values: [
              ToolValue(_t('mac'), input.normalized!),
              ToolValue(_t('prefix'), input.ouiDisplay),
            ],
            copyMessage: copied,
          ),
          const SizedBox(height: 8),
          ToolHint(
            toolStrF(kMacVendorStrings, 'notFound', [input.ouiDisplay]),
            tone: ToolHintTone.warning,
          ),
        ] else
          for (final (index, entry) in matches.indexed) ...[
            if (index > 0) const SizedBox(height: 10),
            ToolResultList(
              title: index == 0 ? _t('result') : _t('moreResult'),
              icon: Icons.factory_outlined,
              values: [
                ToolValue(_t('mac'), input.normalized!),
                ToolValue(_t('registry'), _registryLabel(entry.registry)),
                ToolValue(_t('assignment'), entry.assignment),
                ToolValue(_t('organization'), entry.organization),
                ToolValue(_t('address'), entry.address),
              ],
              copyMessage: copied,
            ),
          ],
        if (input.isLocallyAdministered) ...[
          const SizedBox(height: 8),
          ToolHint(_t('localNote'), tone: ToolHintTone.warning),
        ],
        if (input.isMulticast) ...[
          const SizedBox(height: 8),
          ToolHint(_t('multicastNote'), tone: ToolHintTone.warning),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final input = parseMacVendorInput(_input.text);
    return ToolPage(
      title: toolText(kMacVendorLang).name,
      icon: Icons.precision_manufacturing_outlined,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolTextField(
                controller: _input,
                hint: _t('hint'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    _t('samples'),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  for (final sample in kMacVendorSamples)
                    Tooltip(
                      message: sample.mac,
                      child: ActionChip(
                        key: Key('mac-vendor-sample-${sample.labelKey}'),
                        label: Text(
                          _t(sample.labelKey),
                          style: const TextStyle(fontSize: 11),
                        ),
                        onPressed: () => _setInput(sample.mac),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (input.status == MacVendorInputStatus.empty)
          ToolHint(toolStr(kToolCommon, 'emptyHint'))
        else if (input.status == MacVendorInputStatus.incomplete)
          ToolHint(_t('incomplete'))
        else if (input.status == MacVendorInputStatus.invalid)
          ToolHint(_t('invalid'), tone: ToolHintTone.error)
        else
          _buildLookup(input),
        const SizedBox(height: 10),
        ToolHint(_t('source')),
      ],
    );
  }
}
