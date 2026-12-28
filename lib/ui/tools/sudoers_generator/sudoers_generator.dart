/// sudoers 配置生成：按用户/组、主机与命令白名单生成 /etc/sudoers.d
/// 片段，附风险检查与校验部署步骤。
library;

enum SudoTargetType { user, group }

enum SudoCommandMode { whitelist, all }

enum SudoRiskLevel { high, medium, low }

class SudoersInput {
  const SudoersInput({
    this.targetType = SudoTargetType.user,
    this.target = 'deploy',
    this.runas = 'root',
    this.hosts = 'web01, web02',
    this.policyName = 'app-ops',
    this.comment = '应用日常运维操作',
    this.mode = SudoCommandMode.whitelist,
    this.commands =
        '/bin/systemctl status nginx\n'
        '/bin/systemctl restart nginx\n'
        '/bin/systemctl reload nginx\n'
        '/usr/bin/journalctl -u nginx -n 100 --no-pager',
    this.nopasswd = false,
    this.noexec = false,
    this.setenv = false,
    this.logIo = false,
  });

  final SudoTargetType targetType;
  final String target;
  final String runas;
  final String hosts;
  final String policyName;
  final String comment;
  final SudoCommandMode mode;
  final String commands;
  final bool nopasswd;
  final bool noexec;
  final bool setenv;
  final bool logIo;

  SudoersInput copyWith({
    SudoTargetType? targetType,
    String? target,
    String? runas,
    String? hosts,
    String? policyName,
    String? comment,
    SudoCommandMode? mode,
    String? commands,
    bool? nopasswd,
    bool? noexec,
    bool? setenv,
    bool? logIo,
  }) => SudoersInput(
    targetType: targetType ?? this.targetType,
    target: target ?? this.target,
    runas: runas ?? this.runas,
    hosts: hosts ?? this.hosts,
    policyName: policyName ?? this.policyName,
    comment: comment ?? this.comment,
    mode: mode ?? this.mode,
    commands: commands ?? this.commands,
    nopasswd: nopasswd ?? this.nopasswd,
    noexec: noexec ?? this.noexec,
    setenv: setenv ?? this.setenv,
    logIo: logIo ?? this.logIo,
  );
}

const SudoersInput kDefaultSudoersInput = SudoersInput();

class SudoRisk {
  const SudoRisk(this.level, this.key, {this.arg});

  final SudoRiskLevel level;
  final String key;
  final String? arg;
}

class SudoParsedCommands {
  const SudoParsedCommands({
    required this.commands,
    required this.invalidPaths,
    required this.invalidChars,
  });

  final List<String> commands;
  final List<String> invalidPaths;
  final List<String> invalidChars;
}

class SudoersPreset {
  const SudoersPreset({
    required this.key,
    required this.labelKey,
    required this.descKey,
    required this.input,
  });

  final String key;
  final String labelKey;
  final String descKey;
  final SudoersInput input;
}

final List<SudoersPreset> kSudoersPresets = [
  const SudoersPreset(
    key: 'nginx',
    labelKey: 'presetNginx',
    descKey: 'presetNginxDesc',
    input: SudoersInput(),
  ),
  const SudoersPreset(
    key: 'restart',
    labelKey: 'presetRestart',
    descKey: 'presetRestartDesc',
    input: SudoersInput(
      hosts: 'ALL',
      policyName: 'app-restart',
      comment: '发布脚本免密重启应用',
      commands: '/bin/systemctl restart app\n/bin/systemctl status app',
      nopasswd: true,
    ),
  ),
  const SudoersPreset(
    key: 'logreaders',
    labelKey: 'presetLog',
    descKey: 'presetLogDesc',
    input: SudoersInput(
      targetType: SudoTargetType.group,
      target: 'ops',
      hosts: 'ALL',
      policyName: 'log-readers',
      comment: '值班人员只读查看日志',
      commands:
          '/usr/bin/journalctl -u nginx -n 200 --no-pager --no-hostname\n'
          '/usr/bin/tail -n 200 /var/log/nginx/access.log\n'
          '/usr/bin/tail -n 200 /var/log/nginx/error.log',
    ),
  ),
  const SudoersPreset(
    key: 'check',
    labelKey: 'presetCheck',
    descKey: 'presetCheckDesc',
    input: SudoersInput(
      target: 'monitor',
      hosts: 'ALL',
      policyName: 'check-scripts',
      comment: '监控巡检脚本',
      commands: '/usr/local/bin/check_disk.sh\n/usr/local/bin/check_service.sh',
      nopasswd: true,
    ),
  ),
];

final RegExp _nameRe = RegExp(r'^[A-Za-z_][A-Za-z0-9_.-]*$');
final RegExp _policyRe = RegExp(r'^[A-Za-z0-9_-]+$');
final RegExp _hostRe = RegExp(r'^[A-Za-z0-9_.*-]+$');

class SudoHostsResult {
  const SudoHostsResult(this.lines, this.invalid, this.isAll);

  final List<String> lines;
  final List<String> invalid;
  final bool isAll;
}

SudoHostsResult parseSudoHosts(String hosts) {
  final raw = hosts.trim();
  if (raw.isEmpty) {
    return const SudoHostsResult(['ALL'], [], true);
  }
  final parts = raw
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  final invalid = <String>[];
  final lines = <String>[];
  for (final p in parts) {
    if (p.toUpperCase() == 'ALL') {
      lines.add('ALL');
    } else if (_hostRe.hasMatch(p)) {
      lines.add(p);
    } else {
      invalid.add(p);
    }
  }
  final isAll = lines.isEmpty || lines.contains('ALL');
  return SudoHostsResult(lines, invalid, isAll);
}

SudoParsedCommands parseSudoCommands(String commands) {
  final out = <String>[];
  final invalidPaths = <String>[];
  final invalidChars = <String>[];
  for (final raw in commands.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    if (!line.startsWith('/')) {
      invalidPaths.add(line);
      continue;
    }
    if (line.contains(',') || line.contains('\\') || line.contains('#')) {
      invalidChars.add(line);
      continue;
    }
    out.add(line.replaceAll(RegExp(r'\s+'), ' '));
  }
  return SudoParsedCommands(
    commands: out,
    invalidPaths: invalidPaths,
    invalidChars: invalidChars,
  );
}

/// 生成 Alias 前缀，例如 app-ops -> APP_OPS。
String sudoAliasPrefix(String policyName) {
  var p = policyName
      .toUpperCase()
      .replaceAll(RegExp(r'[^A-Z0-9_]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  if (p.isEmpty) p = 'POLICY';
  if (!RegExp(r'^[A-Z]').hasMatch(p)) p = 'P_$p';
  return p;
}

List<String> validateSudoers(SudoersInput inp) {
  final errors = <String>[];
  final target = inp.target.trim();
  if (target.isEmpty) {
    errors.add('errTargetEmpty');
  } else if (inp.targetType == SudoTargetType.group && target.startsWith('%')) {
    errors.add('errGroupPrefix');
  } else if (!_nameRe.hasMatch(target)) {
    errors.add('errTargetName');
  }
  final runas = inp.runas.trim();
  if (runas.isEmpty) {
    errors.add('errRunasEmpty');
  } else if (!runas.split(',').every((u) => _nameRe.hasMatch(u.trim()))) {
    errors.add('errRunasName');
  }
  final policy = inp.policyName.trim();
  if (policy.isEmpty) {
    errors.add('errPolicyEmpty');
  } else if (!_policyRe.hasMatch(policy)) {
    errors.add('errPolicyName');
  }
  final parsedHosts = parseSudoHosts(inp.hosts);
  if (parsedHosts.invalid.isNotEmpty) {
    errors.add('errHosts');
  }
  if (inp.mode == SudoCommandMode.whitelist) {
    final parsed = parseSudoCommands(inp.commands);
    if (parsed.commands.isEmpty &&
        parsed.invalidPaths.isEmpty &&
        parsed.invalidChars.isEmpty) {
      errors.add('errCommandsEmpty');
    }
    if (parsed.invalidPaths.isNotEmpty) {
      errors.add('errCommandsPath');
    }
    if (parsed.invalidChars.isNotEmpty) {
      errors.add('errCommandsChars');
    }
  }
  return errors;
}

String _commandListText(SudoersInput inp) {
  return parseSudoCommands(inp.commands).commands.join(', \\\n');
}

List<String> _commandList(SudoersInput inp) =>
    parseSudoCommands(inp.commands).commands;

String buildSudoers(SudoersInput inp) {
  final alias = sudoAliasPrefix(
    inp.policyName.trim().isEmpty ? 'policy' : inp.policyName.trim(),
  );
  final hostParsed = parseSudoHosts(inp.hosts);
  final cmds = _commandList(inp);
  final target = inp.targetType == SudoTargetType.group
      ? '%${inp.target.trim()}'
      : inp.target.trim();
  final runas = inp.runas.trim().isEmpty ? 'root' : inp.runas.trim();
  final policy = inp.policyName.trim().isEmpty
      ? 'policy'
      : inp.policyName.trim();
  final tags = <String>[];
  if (inp.nopasswd) tags.add('NOPASSWD:');
  if (inp.noexec) tags.add('NOEXEC:');
  if (inp.setenv) tags.add('SETENV:');
  if (inp.logIo) {
    tags.add('LOG_INPUT:');
    tags.add('LOG_OUTPUT:');
  }
  final tagStr = tags.isNotEmpty ? '${tags.join(' ')} ' : '';
  final scope = inp.mode == SudoCommandMode.all
      ? '全部命令（ALL）'
      : '${cmds.length} 条白名单命令';

  final lines = <String>[];
  lines.add('# 由 网工助手 生成 - sudoers 配置片段');
  lines.add(
    '# 目标: $target（${inp.targetType == SudoTargetType.group ? '用户组' : '用户'}）  Runas: $runas',
  );
  lines.add('# 生效主机: ${hostParsed.lines.join(', ')}');
  lines.add('# 授权范围: $scope');
  if (inp.comment.trim().isNotEmpty) {
    lines.add('# 用途: ${inp.comment.trim().replaceAll(RegExp(r'\r?\n'), ' ')}');
  }
  lines.add('# 建议保存为: /etc/sudoers.d/$policy（属主 root，权限 0440）');
  lines.add('# 校验命令: visudo -cf /etc/sudoers.d/$policy');
  lines.add('# 注意: 修改 sudoers 时请保持另一个 root 会话，避免配置错误导致无法提权');

  final hostRef = hostParsed.isAll ? 'ALL' : '${alias}_HOSTS';
  if (!hostParsed.isAll) {
    lines.add('Host_Alias ${alias}_HOSTS = ${hostParsed.lines.join(', ')}');
  }
  var cmndRef = 'ALL';
  if (inp.mode == SudoCommandMode.whitelist) {
    cmndRef = '${alias}_CMDS';
    if (cmds.length == 1) {
      lines.add('Cmnd_Alias $cmndRef = ${cmds[0]}');
    } else {
      lines.add('Cmnd_Alias $cmndRef = ${_commandListText(inp)}');
    }
  }
  lines.add('$target $hostRef=($runas) $tagStr$cmndRef');
  return lines.join('\n');
}

String buildSudoersCommands(SudoersInput inp) {
  final policy = inp.policyName.trim().isEmpty
      ? 'policy'
      : inp.policyName.trim();
  final testUser = inp.targetType == SudoTargetType.user
      ? inp.target.trim()
      : '<组内用户名>';
  return [
    '# 1. 将生成内容保存为临时文件后，先检查语法',
    'visudo -cf ./$policy.sudoers',
    '# 2. 安装到 sudoers.d（属主 root、权限 0440；文件名不能包含点号，也不能以 ~ 结尾）',
    'sudo install -o root -g root -m 0440 ./$policy.sudoers /etc/sudoers.d/$policy',
    '# 3. 再次校验文件，并确认主配置已引入 sudoers.d 目录',
    'sudo visudo -cf /etc/sudoers.d/$policy',
    'grep -E "^(@includedir|#includedir)[[:space:]]+/etc/sudoers.d" /etc/sudoers',
    '# 4. 验证目标用户被授权的命令（另开终端测试，避免锁死）',
    'sudo -l -U $testUser',
  ].join('\n');
}

const Set<String> _dangerousBins = <String>{
  'vi',
  'vim',
  'nvim',
  'nano',
  'emacs',
  'pico',
  'ed',
  'man',
  'bash',
  'sh',
  'zsh',
  'csh',
  'ksh',
  'dash',
  'fish',
  'python',
  'python2',
  'python3',
  'perl',
  'ruby',
  'node',
  'nodejs',
  'php',
  'lua',
  'find',
  'less',
  'more',
  'tar',
  'git',
  'docker',
  'podman',
  'kubectl',
  'busybox',
  'chroot',
  'su',
  'sudo',
  'passwd',
  'chmod',
  'chown',
  'chgrp',
  'mount',
  'umount',
  'awk',
  'gawk',
  'sed',
  'gdb',
  'screen',
  'tmux',
  'nc',
  'ncat',
  'socat',
  'ssh',
  'scp',
  'sftp',
  'rsync',
  'curl',
  'wget',
  'env',
  'xargs',
  'tee',
  'dd',
};

String _firstToken(String cmd) => cmd.split(RegExp(r'\s+'))[0];

String _baseName(String path) {
  final parts = path.split('/');
  return parts.isNotEmpty && parts.last.isNotEmpty ? parts.last : path;
}

List<SudoRisk> checkSudoRisks(SudoersInput inp) {
  final risks = <SudoRisk>[];
  final target = inp.target.trim();
  final cmds = inp.mode == SudoCommandMode.whitelist
      ? _commandList(inp)
      : <String>[];
  final hosts = parseSudoHosts(inp.hosts);

  if (inp.targetType == SudoTargetType.user && target == 'root') {
    risks.add(const SudoRisk(SudoRiskLevel.high, 'riskRoot'));
  }
  if (inp.mode == SudoCommandMode.all) {
    if (inp.nopasswd) {
      risks.add(const SudoRisk(SudoRiskLevel.high, 'riskAllNopass'));
    } else {
      risks.add(const SudoRisk(SudoRiskLevel.high, 'riskAll'));
    }
  }
  final flagged = <String>{};
  for (final cmd in cmds) {
    final exec = _firstToken(cmd);
    final bin = _baseName(exec);
    if (exec.endsWith('/')) {
      risks.add(SudoRisk(SudoRiskLevel.high, 'riskDir', arg: exec));
    }
    if (exec.startsWith('/home/') ||
        exec.startsWith('/tmp/') ||
        exec.startsWith('/var/tmp/')) {
      risks.add(SudoRisk(SudoRiskLevel.high, 'riskWritableDir', arg: exec));
    }
    if (_dangerousBins.contains(bin) && !flagged.contains(bin)) {
      flagged.add(bin);
      risks.add(SudoRisk(SudoRiskLevel.high, 'riskDangerBin', arg: bin));
    }
    if (bin == 'systemctl' && RegExp(r'\bedit\b').hasMatch(cmd)) {
      risks.add(const SudoRisk(SudoRiskLevel.high, 'riskSystemctlEdit'));
    }
    if (bin == 'journalctl' && !cmd.contains('--no-pager')) {
      risks.add(const SudoRisk(SudoRiskLevel.medium, 'riskJournalNoPager'));
    }
    if (cmd.contains('*')) {
      risks.add(SudoRisk(SudoRiskLevel.medium, 'riskWildcard', arg: cmd));
    }
  }
  if (inp.setenv) {
    risks.add(const SudoRisk(SudoRiskLevel.high, 'riskSetenv'));
  }
  if (inp.nopasswd && inp.mode != SudoCommandMode.all) {
    risks.add(const SudoRisk(SudoRiskLevel.low, 'riskNopass'));
  }
  if (inp.noexec) {
    risks.add(const SudoRisk(SudoRiskLevel.low, 'riskNoexec'));
  }
  if (inp.logIo) {
    risks.add(const SudoRisk(SudoRiskLevel.low, 'riskLogIo'));
  }
  if (inp.targetType == SudoTargetType.group) {
    risks.add(const SudoRisk(SudoRiskLevel.low, 'riskGroup'));
  }
  if (hosts.isAll) {
    risks.add(const SudoRisk(SudoRiskLevel.low, 'riskAllHosts'));
  }
  return risks;
}

SudoRiskLevel overallSudoRisk(List<SudoRisk> risks) {
  if (risks.any((r) => r.level == SudoRiskLevel.high)) {
    return SudoRiskLevel.high;
  }
  if (risks.any((r) => r.level == SudoRiskLevel.medium)) {
    return SudoRiskLevel.medium;
  }
  return SudoRiskLevel.low;
}
