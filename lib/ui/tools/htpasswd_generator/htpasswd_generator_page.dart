import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import 'htpasswd_generator.dart';
import 'htpasswd_generator_lang.dart';
import 'htpasswd_generator_strings.dart';

/// 「htpasswd 生成」页：生成基础认证的用户名:哈希行。
class HtpasswdGeneratorPage extends StatefulWidget {
  const HtpasswdGeneratorPage({super.key});

  @override
  State<HtpasswdGeneratorPage> createState() => _HtpasswdGeneratorPageState();
}

class _HtpasswdGeneratorPageState extends State<HtpasswdGeneratorPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('htpasswd_generator');
  late final TextEditingController _user = _draft.controller(
    'username',
    'admin',
  );
  late final TextEditingController _pass = _draft.controller('password', '');
  late final TextEditingController _rounds = _draft.controller('rounds', '10');

  String _method = 'bcrypt';
  String _line = '';
  String? _error;

  String _t(String key) => toolStr(kHtpasswdGeneratorStrings, key);

  @override
  void initState() {
    super.initState();
    final saved = _draft.text('method');
    if (saved != null && kHtpasswdMethods.contains(saved)) {
      _method = saved;
    }
  }

  void _generate() {
    var rounds = int.tryParse(_rounds.text.trim());
    var error = '';
    if (_method == 'bcrypt') {
      if (rounds == null ||
          rounds < kBcryptRoundsMin ||
          rounds > kBcryptRoundsMax) {
        error = _t('errRounds');
      }
    }
    if (error.isNotEmpty) {
      setState(() {
        _line = '';
        _error = error;
      });
      return;
    }
    try {
      final line = buildHtpasswdLine(
        _user.text,
        _pass.text,
        HtpasswdOptions(method: _method, rounds: rounds),
      );
      setState(() {
        _line = line;
        _error = null;
      });
    } on FormatException catch (e) {
      final key = e.message;
      final text = _t(key);
      setState(() {
        _line = '';
        _error = text == key ? _t('errMethod') : text;
      });
    } on ArgumentError catch (e) {
      final msg = '${e.message ?? ''}';
      String key = 'errSalt';
      if (msg.contains('盐必须是 22')) key = 'errSalt';
      if (msg.contains('盐包含非法字符')) key = 'errSalt';
      setState(() {
        _line = '';
        _error = _t(key);
      });
    }
  }

  void _clear() {
    _user.clear();
    _pass.clear();
    _line = '';
    _error = null;
  }

  Widget _methodSelect() {
    final idx = kHtpasswdMethods.indexOf(_method);
    return SizedBox(
      width: 220,
      child: DropdownButtonFormField<String>(
        key: ValueKey('method_${_method}_$idx'),
        isExpanded: true,
        initialValue: idx < 0 ? kHtpasswdMethods[0] : _method,
        decoration: InputDecoration(
          labelText: _t('method'),
          isDense: true,
          border: const OutlineInputBorder(),
        ),
        items: [
          for (var i = 0; i < kHtpasswdMethods.length; i++)
            DropdownMenuItem(
              value: kHtpasswdMethods[i],
              child: Text(
                _t(kHtpasswdMethodLabels[i]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12.5),
              ),
            ),
        ],
        onChanged: (v) {
          if (v == null) return;
          _draft.set('method', v);
          setState(() {
            _method = v;
            _line = '';
            _error = null;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final idx = kHtpasswdMethods.indexOf(_method);
    final methodKey = idx < 0 ? 0 : idx;
    final tip = _t(kHtpasswdMethodTips[methodKey]);
    final cmd = kHtpasswdMethodCmds[methodKey].replaceFirst(
      '{r}',
      _rounds.text.trim(),
    );
    return ToolPage(
      title: toolText(kHtpasswdGeneratorLang).name,
      icon: Icons.password_rounded,
      children: [
        ToolSection(
          title: _t('inputTitle'),
          icon: Icons.key_rounded,
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.start,
            children: [
              SizedBox(
                width: 220,
                child: ToolTextField(
                  label: _t('username'),
                  controller: _user,
                  hint: _t('usernameHint'),
                ),
              ),
              SizedBox(
                width: 220,
                child: ToolTextField(
                  label: _t('password'),
                  controller: _pass,
                  hint: _t('passwordHint'),
                ),
              ),
              _methodSelect(),
              if (_method == 'bcrypt')
                SizedBox(
                  width: 150,
                  child: ToolTextField(
                    label: _t('rounds'),
                    controller: _rounds,
                    hint: '10',
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 18),
                child: FilledButton.icon(
                  onPressed: _generate,
                  icon: const Icon(Icons.bolt_rounded, size: 16),
                  label: Text(_t('generate')),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '$cmd — $tip',
          style: TextStyle(
            fontSize: 11.5,
            height: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          ToolHint(_error!, tone: ToolHintTone.error),
        ],
        const SizedBox(height: 12),
        ToolSection(
          title: _t('resultTitle'),
          icon: Icons.output_rounded,
          trailing: Wrap(
            alignment: WrapAlignment.end,
            spacing: 4,
            children: [
              TextButton.icon(
                onPressed: _line.isEmpty
                    ? null
                    : () => copyToolText(context, _line, _t('copied')),
                icon: const Icon(Icons.copy_rounded, size: 15),
                label: Text(_t('copy')),
              ),
              TextButton(onPressed: _clear, child: Text(_t('clear'))),
            ],
          ),
          child: _line.isEmpty
              ? Text(
                  _t('resultPlaceholder'),
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                )
              : SelectableText(
                  _line,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.5,
                    color: AppColors.textPrimary,
                  ),
                ),
        ),
        const SizedBox(height: 12),
        ToolSection(
          title: _t('notes'),
          icon: Icons.info_outline_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 1; i <= 5; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '· ${_t('note$i')}',
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
