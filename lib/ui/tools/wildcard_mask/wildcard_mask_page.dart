import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'wildcard_mask.dart';
import 'wildcard_mask_lang.dart';
import 'wildcard_mask_strings.dart';

/// 「通配符掩码计算器」：掩码 / 通配符 / CIDR 三种写法互转。
class WildcardMaskPage extends StatefulWidget {
  const WildcardMaskPage({super.key});

  @override
  State<WildcardMaskPage> createState() => _WildcardMaskPageState();
}

class _WildcardMaskPageState extends State<WildcardMaskPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('wildcard_mask');
  late final TextEditingController _value = _draft.controller('value', '/24');

  String _t(String key) => toolStr(kWildcardMaskStrings, key);

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  String _kindLabel(MaskInputKind kind) => switch (kind) {
    MaskInputKind.prefix => _t('kindPrefix'),
    MaskInputKind.mask => _t('kindMask'),
    MaskInputKind.wildcard => _t('kindWildcard'),
  };

  void _setValue(String text) {
    _value.text = text;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final result = convertMaskInput(_value.text);
    final invalid = _value.text.trim().isNotEmpty && result == null;
    return ToolPage(
      title: toolText(kWildcardMaskLang).name,
      icon: Icons.masks_outlined,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolTextField(
                controller: _value,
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
                    _t('presets'),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  for (final preset in kMaskPresets)
                    ActionChip(
                      label: Text(
                        preset,
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      onPressed: () => _setValue(preset),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (invalid) ...[
          const SizedBox(height: 10),
          ToolHint(_t('invalid'), tone: ToolHintTone.error),
        ],
        if (result != null) ...[
          const SizedBox(height: 10),
          ToolResultList(
            title: '/${result.prefix}',
            icon: Icons.masks_outlined,
            copyMessage: toolStr(kToolCommon, 'copied'),
            values: [
              ToolValue(_t('kind'), _kindLabel(result.kind)),
              ToolValue(toolStr(kToolCommon, 'prefix'), '/${result.prefix}'),
              ToolValue(toolStr(kToolCommon, 'mask'), result.subnetMask),
              ToolValue(toolStr(kToolCommon, 'wildcard'), result.wildcard),
              ToolValue(_t('maskBinary'), result.binary),
              ToolValue(_t('wildcardBinary'), result.wildcardBinary),
            ],
          ),
        ],
      ],
    );
  }
}
