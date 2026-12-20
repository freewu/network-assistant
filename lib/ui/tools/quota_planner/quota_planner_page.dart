import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import '../widgets/tool_select.dart';
import 'quota_planner.dart';
import 'quota_planner_lang.dart';
import 'quota_planner_strings.dart';

/// 「文件系统配额估算」：规划容量/inode 配额并生成设置命令。
class QuotaPlannerPage extends StatefulWidget {
  const QuotaPlannerPage({super.key});

  @override
  State<QuotaPlannerPage> createState() => _QuotaPlannerPageState();
}

class _QuotaPlannerPageState extends State<QuotaPlannerPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('quota_planner');
  late final TextEditingController _users = _draft.controller('users', '50');
  late final TextEditingController _quota = _draft.controller('quota', '20');
  late final TextEditingController _reserve = _draft.controller(
    'reserve',
    '10',
  );
  late final TextEditingController _files = _draft.controller('files', '20000');
  late final TextEditingController _avgSize = _draft.controller(
    'avgSize',
    '512',
  );
  late final TextEditingController _inodeLimit = _draft.controller(
    'inodeLimit',
    '1000000',
  );
  late final TextEditingController _mountPoint = _draft.controller(
    'mountPoint',
    '/data',
  );
  late final TextEditingController _device = _draft.controller(
    'device',
    '/dev/sdb1',
  );
  late QuotaFs _fs = _draft.text('fs') == 'xfs' ? QuotaFs.xfs : QuotaFs.ext4;
  late InodeMode _inodeMode = _draft.text('inodeMode') == 'manual'
      ? InodeMode.manual
      : InodeMode.auto;

  String _t(String key) => toolStr(kQuotaPlannerStrings, key);

  @override
  void dispose() {
    _users.dispose();
    _quota.dispose();
    _reserve.dispose();
    _files.dispose();
    _avgSize.dispose();
    _inodeLimit.dispose();
    _mountPoint.dispose();
    _device.dispose();
    super.dispose();
  }

  QuotaInput get _input => QuotaInput(
    fs: _fs,
    users: int.tryParse(_users.text.trim()) ?? 0,
    quotaPerUserGb: double.tryParse(_quota.text.trim()) ?? 0,
    reservePct: double.tryParse(_reserve.text.trim()) ?? 0,
    filesPerUser: int.tryParse(_files.text.trim()) ?? 0,
    avgFileSizeKb: double.tryParse(_avgSize.text.trim()) ?? 0,
    inodeMode: _inodeMode,
    inodeLimit: int.tryParse(_inodeLimit.text.trim()) ?? 0,
    mountPoint: _mountPoint.text.trim(),
    device: _device.text.trim(),
  );

  @override
  Widget build(BuildContext context) {
    final input = _input;
    final errors = validateQuotaInput(input);
    final plan = computeQuotaPlan(input);
    final commands = buildQuotaCommands(input, plan);
    final avgTrim = trimQuotaNum(input.avgFileSizeKb);
    final verdictKey = switch (plan.verdict) {
      QuotaVerdict.ok => 'verdictOk',
      QuotaVerdict.capacity => 'verdictCapacity',
      QuotaVerdict.inode => 'verdictInode',
      QuotaVerdict.both => 'verdictBoth',
    };
    final detail = switch (plan.verdict) {
      QuotaVerdict.ok => _t('detailOk'),
      QuotaVerdict.capacity =>
        toolStrF(kQuotaPlannerStrings, 'detailCapacity', [
          avgTrim,
          formatQuotaGb(plan.avgUsageGb),
          formatQuotaGb(plan.quotaTotalGb),
        ]),
      QuotaVerdict.inode => toolStrF(kQuotaPlannerStrings, 'detailInode', [
        formatQuotaFileCount(plan.inodeMargin),
      ]),
      QuotaVerdict.both => toolStrF(kQuotaPlannerStrings, 'detailBoth', [
        formatQuotaGb(plan.avgUsageGb),
        formatQuotaFileCount(plan.requiredFiles),
        formatQuotaFileCount(plan.inodeAvailable),
      ]),
    };
    return ToolPage(
      title: toolText(kQuotaPlannerLang).name,
      icon: Icons.data_usage_rounded,
      children: [
        ToolSection(
          title: _t('plan'),
          icon: Icons.tune_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: ToolSelect<QuotaFs>(
                      label: _t('fs'),
                      value: _fs,
                      items: QuotaFs.values,
                      labelOf: (v) => v.name,
                      onChanged: (value) {
                        _draft.set('fs', value.name);
                        setState(() => _fs = value);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ToolNumberField(
                      label: _t('users'),
                      controller: _users,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ToolNumberField(
                      label: _t('quotaPerUser'),
                      controller: _quota,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ToolNumberField(
                      label: _t('reserve'),
                      controller: _reserve,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ToolNumberField(
                      label: _t('filesPerUser'),
                      controller: _files,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ToolNumberField(
                      label: _t('avgSize'),
                      controller: _avgSize,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    _t('inodeLimit'),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  ChoiceChip(
                    label: Text(
                      _t('auto'),
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    selected: _inodeMode == InodeMode.auto,
                    onSelected: (_) {
                      _draft.set('inodeMode', 'auto');
                      setState(() => _inodeMode = InodeMode.auto);
                    },
                  ),
                  ChoiceChip(
                    label: Text(
                      _t('manual'),
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    selected: _inodeMode == InodeMode.manual,
                    onSelected: (_) {
                      _draft.set('inodeMode', 'manual');
                      setState(() => _inodeMode = InodeMode.manual);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ToolNumberField(
                label: _t('inodeLimit'),
                controller: _inodeLimit,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              ToolTextField(
                label: _t('mountPoint'),
                controller: _mountPoint,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              ToolTextField(
                label: _t('device'),
                controller: _device,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Text(
                _t('autoHint'),
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (errors.isNotEmpty) ...[
          const SizedBox(height: 10),
          ToolSection(
            title: _t('errors'),
            icon: Icons.error_outline_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final err in errors)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: ToolHint('· ${_t(err)}', tone: ToolHintTone.error),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        ToolResultList(
          title:
              '${_t('resultTitle')} · '
              '${_t(_inodeMode == InodeMode.auto ? 'auto' : 'manual')}',
          values: [
            ToolValue(_t('verdict'), _t(verdictKey), note: detail),
            ToolValue(
              toolStrF(kQuotaPlannerStrings, 'needed', [
                trimQuotaNum(input.reservePct),
              ]),
              formatQuotaGb(plan.neededPhysicalGb),
            ),
            ToolValue(
              _t('quotaTotal'),
              formatQuotaGb(plan.quotaTotalGb),
              note: toolStrF(kQuotaPlannerStrings, 'quotaDetail', [
                trimQuotaNum(input.users),
                trimQuotaNum(input.quotaPerUserGb),
              ]),
            ),
            ToolValue(
              _t('requiredFiles'),
              formatQuotaFileCount(plan.requiredFiles),
            ),
            ToolValue(_t('avgUsage'), formatQuotaGb(plan.avgUsageGb)),
            ToolValue(
              _t('inodeAvailable'),
              formatQuotaFileCount(plan.inodeAvailable),
            ),
            ToolValue(
              _t('inodeMargin'),
              formatQuotaFileCount(plan.inodeMargin),
            ),
            ToolValue(
              _t('whoFirst'),
              toolStrF(kQuotaPlannerStrings, 'capacityDetail', [
                avgTrim,
                formatQuotaFileCount(plan.capacityFiles),
                formatQuotaFileCount(plan.inodeAvailable),
              ]),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: '${_t('commands')}（${_fs.name}）',
          icon: Icons.terminal_rounded,
          trailing: TextButton.icon(
            onPressed: () => copyToolText(context, commands, _t('copied')),
            icon: const Icon(Icons.copy_rounded, size: 15),
            label: Text(_t('copyCommands')),
          ),
          child: SelectableText(
            commands,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.5,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('notes'),
          icon: Icons.info_outline_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 1; i <= 6; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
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
