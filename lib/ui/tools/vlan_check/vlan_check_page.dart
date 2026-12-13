import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'vlan_check.dart';
import 'vlan_check_lang.dart';
import 'vlan_check_strings.dart';

/// 「VLAN ID 校验」：判断一个 VLAN ID 属于哪个范围、能否承载业务。
class VlanCheckPage extends StatefulWidget {
  const VlanCheckPage({super.key});

  @override
  State<VlanCheckPage> createState() => _VlanCheckPageState();
}

class _VlanCheckPageState extends State<VlanCheckPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('vlan_check');
  late final TextEditingController _id = _draft.controller('id', '100');

  String _t(String key) => toolStr(kVlanCheckStrings, key);

  @override
  void dispose() {
    _id.dispose();
    super.dispose();
  }

  String _kindLabel(String kind) => switch (kind) {
    'default' => _t('kindDefault'),
    'normal' => _t('kindNormal'),
    'legacy' => _t('kindLegacy'),
    'extended' => _t('kindExtended'),
    'zero' => _t('kindZero'),
    _ => _t('kindReserved'),
  };

  @override
  Widget build(BuildContext context) {
    final text = _id.text.trim();
    final result = checkVlan(text);
    final parsed = int.tryParse(text);
    return ToolPage(
      title: toolText(kVlanCheckLang).name,
      icon: Icons.check_circle_outline_rounded,
      children: [
        ToolSection(
          title: _t('input'),
          icon: Icons.edit_outlined,
          child: ToolNumberField(
            controller: _id,
            hint: _t('hint'),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 10),
        if (text.isEmpty)
          ToolHint(toolStr(kToolCommon, 'emptyHint'))
        else if (parsed == null)
          ToolHint(_t('invalid'), tone: ToolHintTone.error),
        if (result != null) ...[
          const SizedBox(height: 12),
          ToolResultList(
            title: _t('result'),
            values: [
              ToolValue(
                _t('valid'),
                result.assignable || result.kind == 'legacy'
                    ? _t('yes')
                    : _t('no'),
              ),
              ToolValue(_t('kind'), _kindLabel(result.kind)),
              ToolValue(
                _t('assignable'),
                result.assignable ? _t('assignableYes') : _t('assignableNo'),
              ),
            ],
            copyMessage: toolStr(kToolCommon, 'copied'),
          ),
        ],
        const SizedBox(height: 12),
        ToolSection(
          title: _t('reference'),
          icon: Icons.menu_book_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final key in const ['ref1', 'ref2', 'ref3', 'ref4', 'ref5'])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 5, right: 6),
                        child: Icon(
                          Icons.circle,
                          size: 5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          _t(key),
                          style: const TextStyle(fontSize: 11.5, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
