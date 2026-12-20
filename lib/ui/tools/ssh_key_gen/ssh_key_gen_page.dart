import 'dart:isolate';

import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_select.dart';
import 'ssh_key_gen.dart';
import 'ssh_key_gen_lang.dart';
import 'ssh_key_gen_strings.dart';

Map<String, String> _keyToMap(GeneratedSshKey k) => {
  'algo': k.algo,
  'bits': '${k.bits}',
  'keyType': k.keyType,
  'publicKey': k.publicKey,
  'privateKey': k.privateKey,
  'fingerprint': k.fingerprint,
  'comment': k.comment,
  'fileName': k.fileName,
};

Future<Map<String, String>> _generateKeyMap(String algo, String comment) {
  return Isolate.run(() => _keyToMap(generateSshKey(algo, comment: comment)));
}

GeneratedSshKey _keyFromMap(Map<String, String> m) => GeneratedSshKey(
  algo: m['algo']!,
  bits: int.parse(m['bits']!),
  keyType: m['keyType']!,
  publicKey: m['publicKey']!,
  privateKey: m['privateKey']!,
  fingerprint: m['fingerprint']!,
  comment: m['comment']!,
  fileName: m['fileName']!,
);

/// 「SSH 密钥生成器」页。
class SshKeyGenPage extends StatefulWidget {
  const SshKeyGenPage({super.key});

  @override
  State<SshKeyGenPage> createState() => _SshKeyGenPageState();
}

class _SshKeyGenPageState extends State<SshKeyGenPage> with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('ssh_key_gen');
  late final TextEditingController _comment = _draft.controller('comment', '');

  bool _generating = false;
  String? _error;
  GeneratedSshKey? _result;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  String _t(String key) => toolStr(kSshKeyGenStrings, key);

  String get _algo {
    final stored = _draft.text('algo');
    if (stored != null && kSshAlgorithms.contains(stored)) return stored;
    return kSshAlgorithms.first;
  }

  Future<void> _generate() async {
    if (_generating) return;
    final algo = _algo;
    final comment = _comment.text;
    setState(() {
      _generating = true;
      _error = null;
      _result = null;
    });
    try {
      final map = await _generateKeyMap(algo, comment);
      if (!mounted) return;
      setState(() {
        _result = _keyFromMap(map);
        _generating = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '${_t('generateFailed')}: $e';
        _generating = false;
      });
    }
  }

  Widget _codeBox(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigher,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline),
      ),
      child: SelectableText(
        text,
        style: TextStyle(
          fontSize: 11.5,
          height: 1.45,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _resultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _noteList(String titleKey, List<String> keys) {
    return ToolSection(
      title: _t(titleKey),
      icon: Icons.help_outline_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final key in keys)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Text(
                _t(key),
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return ToolPage(
      title: toolText(kSshKeyGenLang).name,
      icon: Icons.vpn_key_outlined,
      children: [
        ToolHint(_t('warning'), tone: ToolHintTone.warning),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('algorithm'),
          icon: Icons.tune_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolSelect<String>(
                value: _algo,
                items: kSshAlgorithms,
                labelOf: (v) => _t(kSshAlgoKeys[v]!),
                onChanged: (v) {
                  _draft.set('algo', v);
                  setState(() {});
                },
              ),
              const SizedBox(height: 6),
              Text(
                _t(kSshAlgoDescKeys[_algo]!),
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              ToolTextField(
                label: _t('commentLabel'),
                controller: _comment,
                hint: _t('commentHint'),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  onPressed: _generating ? null : _generate,
                  icon: _generating
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.vpn_key_rounded, size: 17),
                  label: Text(_t(_generating ? 'generating' : 'generate')),
                ),
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          ToolHint(_error!, tone: ToolHintTone.error),
        ],
        if (result != null) ...[
          const SizedBox(height: 10),
          ToolSection(
            title: _t('resultTitle'),
            icon: Icons.fact_check_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _resultRow(_t('keyType'), result.keyType),
                _resultRow(_t('bits'), '${result.bits}'),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _resultRow(_t('fingerprint'), result.fingerprint),
                    ),
                    TextButton.icon(
                      onPressed: () => copyToolText(
                        context,
                        result.fingerprint,
                        _t('copied'),
                      ),
                      icon: const Icon(Icons.copy_rounded, size: 14),
                      label: Text(_t('copyFingerprint')),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('publicKey'),
            icon: Icons.public_rounded,
            trailing: TextButton.icon(
              onPressed: () =>
                  copyToolText(context, result.publicKey, _t('copied')),
              icon: const Icon(Icons.copy_rounded, size: 15),
              label: Text(_t('copyPublic')),
            ),
            child: _codeBox(result.publicKey),
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('privateKey'),
            icon: Icons.lock_outline_rounded,
            trailing: TextButton.icon(
              onPressed: () =>
                  copyToolText(context, result.privateKey, _t('copied')),
              icon: const Icon(Icons.copy_rounded, size: 15),
              label: Text(_t('copyPrivate')),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _codeBox(result.privateKey),
                const SizedBox(height: 6),
                ToolHint(_t('privateWarning'), tone: ToolHintTone.error),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        _noteList('usageTitle', ['use1', 'use2', 'use3', 'use4', 'use5']),
        const SizedBox(height: 10),
        _noteList('notesTitle', ['note1', 'note2', 'note3', 'note4']),
      ],
    );
  }
}
