/// auditd 审计规则生成：可视化生成 Linux audit.rules，
/// 覆盖全局控制、watch、系统调用与特权命令。
library;

enum AuditRiskLevel { high, medium, low }

enum AuditArch { x86_64, x86_64b64, aarch64 }

class AuditWatchPreset {
  const AuditWatchPreset(this.id, this.path, this.perm, this.key, this.group);
  final String id;
  final String path;
  final String perm;
  final String key;
  final String group;
}

class AuditSyscallGroup {
  const AuditSyscallGroup(this.id, this.label, this.key);
  final String id;
  final String label;
  final String key;
}

class CustomAuditWatch {
  const CustomAuditWatch(this.path, this.perm, this.key);
  final String path;
  final String perm;
  final String key;

  Map<String, Object?> toJson() => {'path': path, 'perm': perm, 'key': key};
  static CustomAuditWatch fromJson(Map<String, Object?> j) => CustomAuditWatch(
    '${j['path'] ?? ''}',
    '${j['perm'] ?? 'wa'}',
    '${j['key'] ?? ''}',
  );
}

class AuditInput {
  const AuditInput({
    this.arch = AuditArch.x86_64,
    this.backlog = 8192,
    this.failureMode = 1,
    this.rateLimit = 0,
    this.backlogWait = 60000,
    this.clearRules = true,
    this.loginuidImmutable = true,
    this.lockRules = false,
    this.watchIds = const <String>[
      'passwd',
      'shadow',
      'group',
      'gshadow',
      'sudoers',
      'sudoers-d',
      'pam',
      'security',
      'ssh',
      'crontab',
      'cron-d',
      'spool-cron',
      'systemd-custom',
      'systemd-lib',
      'boot',
      'auditd-conf',
      'auditd-rules',
    ],
    this.customWatches = const <CustomAuditWatch>[],
    this.syscallIds = const <String>[
      'time',
      'locale',
      'identity',
      'perm',
      'delete',
      'privileged',
      'modules',
      'mount',
    ],
    this.privilegedPaths = defaultPrivilegedPaths,
    this.customRules = '',
  });

  final AuditArch arch;
  final int backlog;
  final int failureMode;
  final int rateLimit;
  final int backlogWait;
  final bool clearRules;
  final bool loginuidImmutable;
  final bool lockRules;
  final List<String> watchIds;
  final List<CustomAuditWatch> customWatches;
  final List<String> syscallIds;
  final String privilegedPaths;
  final String customRules;

  AuditInput copyWith({
    AuditArch? arch,
    int? backlog,
    int? failureMode,
    int? rateLimit,
    int? backlogWait,
    bool? clearRules,
    bool? loginuidImmutable,
    bool? lockRules,
    List<String>? watchIds,
    List<CustomAuditWatch>? customWatches,
    List<String>? syscallIds,
    String? privilegedPaths,
    String? customRules,
  }) => AuditInput(
    arch: arch ?? this.arch,
    backlog: backlog ?? this.backlog,
    failureMode: failureMode ?? this.failureMode,
    rateLimit: rateLimit ?? this.rateLimit,
    backlogWait: backlogWait ?? this.backlogWait,
    clearRules: clearRules ?? this.clearRules,
    loginuidImmutable: loginuidImmutable ?? this.loginuidImmutable,
    lockRules: lockRules ?? this.lockRules,
    watchIds: watchIds ?? this.watchIds,
    customWatches: customWatches ?? this.customWatches,
    syscallIds: syscallIds ?? this.syscallIds,
    privilegedPaths: privilegedPaths ?? this.privilegedPaths,
    customRules: customRules ?? this.customRules,
  );
}

const String defaultPrivilegedPaths =
    '/usr/bin/sudo\n/usr/bin/su\n/usr/bin/passwd\n/usr/bin/chage\n'
    '/usr/bin/newgrp\n/usr/bin/gpasswd\n/usr/bin/chsh\n/usr/bin/chfn\n'
    '/usr/bin/sudoedit\n/usr/sbin/visudo\n/usr/sbin/useradd\n/usr/sbin/userdel\n'
    '/usr/sbin/usermod\n/usr/sbin/groupadd\n/usr/sbin/groupdel\n/usr/sbin/groupmod\n'
    '/usr/sbin/vipw\n/usr/sbin/vigr\n/usr/bin/crontab';

const List<AuditWatchPreset> kWatches = [
  AuditWatchPreset('passwd', '/etc/passwd', 'wa', 'identity', 'identity'),
  AuditWatchPreset('shadow', '/etc/shadow', 'wa', 'identity', 'identity'),
  AuditWatchPreset('group', '/etc/group', 'wa', 'identity', 'identity'),
  AuditWatchPreset('gshadow', '/etc/gshadow', 'wa', 'identity', 'identity'),
  AuditWatchPreset('sudoers', '/etc/sudoers', 'wa', 'privilege', 'identity'),
  AuditWatchPreset(
    'sudoers-d',
    '/etc/sudoers.d/',
    'wa',
    'privilege',
    'identity',
  ),
  AuditWatchPreset('pam', '/etc/pam.d/', 'wa', 'pam', 'identity'),
  AuditWatchPreset('security', '/etc/security/', 'wa', 'pam', 'identity'),
  AuditWatchPreset('ssh', '/etc/ssh/', 'wa', 'sshd', 'remote'),
  AuditWatchPreset('crontab', '/etc/crontab', 'wa', 'cron', 'scheduled'),
  AuditWatchPreset('cron-d', '/etc/cron.d/', 'wa', 'cron', 'scheduled'),
  AuditWatchPreset('spool-cron', '/var/spool/cron/', 'wa', 'cron', 'scheduled'),
  AuditWatchPreset(
    'systemd-custom',
    '/etc/systemd/system/',
    'wa',
    'systemd',
    'scheduled',
  ),
  AuditWatchPreset(
    'systemd-lib',
    '/usr/lib/systemd/system/',
    'wa',
    'systemd',
    'scheduled',
  ),
  AuditWatchPreset('boot', '/boot/', 'wa', 'boot', 'boot'),
  AuditWatchPreset(
    'auditd-conf',
    '/etc/audit/auditd.conf',
    'wa',
    'auditd',
    'audit',
  ),
  AuditWatchPreset(
    'auditd-rules',
    '/etc/audit/rules.d/',
    'wa',
    'auditd',
    'audit',
  ),
  AuditWatchPreset('lastlog', '/var/log/lastlog', 'wa', 'logins', 'logins'),
  AuditWatchPreset('wtmp', '/var/log/wtmp', 'wa', 'logins', 'logins'),
  AuditWatchPreset('btmp', '/var/log/btmp', 'wa', 'logins', 'logins'),
  AuditWatchPreset(
    'docker-conf',
    '/etc/docker/',
    'wa',
    'container',
    'container',
  ),
  AuditWatchPreset(
    'docker-sock',
    '/var/run/docker.sock',
    'wa',
    'container',
    'container',
  ),
  AuditWatchPreset(
    'containerd',
    '/etc/containerd/',
    'wa',
    'container',
    'container',
  ),
  AuditWatchPreset('k8s', '/etc/kubernetes/', 'wa', 'k8s', 'container'),
];

const List<AuditSyscallGroup> kSyscallGroups = [
  AuditSyscallGroup('time', 'time', 'time-change'),
  AuditSyscallGroup('locale', 'locale', 'system-locale'),
  AuditSyscallGroup('identity', 'identity', 'identity'),
  AuditSyscallGroup('perm', 'perm', 'perm_mod'),
  AuditSyscallGroup('delete', 'delete', 'delete'),
  AuditSyscallGroup('privileged', 'privileged', 'privileged'),
  AuditSyscallGroup('modules', 'modules', 'modules'),
  AuditSyscallGroup('mount', 'mount', 'mount'),
  AuditSyscallGroup('ptrace', 'ptrace', 'ptrace'),
];

const List<String> kWatchGroups = [
  'identity',
  'remote',
  'scheduled',
  'boot',
  'audit',
  'logins',
  'container',
];

List<String> get defaultWatchIds => kWatches
    .where((w) => w.key != 'logins' && w.group != 'container')
    .map((w) => w.id)
    .toList();

List<String> get defaultSyscallIds =>
    kSyscallGroups.where((g) => g.id != 'ptrace').map((g) => g.id).toList();

List<String> auditArchList(AuditArch arch) =>
    arch == AuditArch.x86_64 ? ['b64', 'b32'] : ['b64'];

String auditArchLabelKey(AuditArch arch) => switch (arch) {
  AuditArch.x86_64 => 'archX86Both',
  AuditArch.x86_64b64 => 'archX86B64',
  AuditArch.aarch64 => 'archArm64',
};

class ParsedPrivPaths {
  const ParsedPrivPaths(this.paths, this.invalid, this.dup);
  final List<String> paths;
  final List<String> invalid;
  final List<String> dup;
}

ParsedPrivPaths parsePrivilegedPaths(String input) {
  final paths = <String>[];
  final invalid = <String>[];
  final dup = <String>[];
  final seen = <String>{};
  for (final raw in input.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    if (!line.startsWith('/') || RegExp(r'\s').hasMatch(line)) {
      invalid.add(line);
      continue;
    }
    if (!seen.add(line)) {
      dup.add(line);
      continue;
    }
    paths.add(line);
  }
  return ParsedPrivPaths(paths, invalid, dup);
}

class AuditIssue {
  const AuditIssue(this.isError, this.key, [this.args = const <Object?>[]]);
  final bool isError;
  final String key;
  final List<Object?> args;
}

class AuditRisk {
  const AuditRisk(this.level, this.key);
  final AuditRiskLevel level;
  final String key;
}

class AuditPreset {
  const AuditPreset(this.key, this.labelKey, this.patch);
  final String key;
  final String labelKey;
  final AuditInput patch;
}

AuditInput _patch(
  AuditInput base, {
  List<String>? watches,
  List<String>? syscalls,
  int? backlog,
  bool? lock,
}) => base.copyWith(
  watchIds: watches ?? base.watchIds,
  syscallIds: syscalls ?? base.syscallIds,
  backlog: backlog ?? base.backlog,
  lockRules: lock ?? base.lockRules,
);

AuditInput get kDefaultAuditInput => const AuditInput();

List<AuditPreset> get kAuditPresets {
  final allWatches = kWatches.map((w) => w.id).toList();
  final allSyscalls = kSyscallGroups.map((g) => g.id).toList();
  final base = kDefaultAuditInput;
  return [
    AuditPreset('baseline', 'presetBaseline', base),
    AuditPreset(
      'minimal',
      'presetMinimal',
      _patch(
        base,
        watches: [
          'passwd',
          'shadow',
          'group',
          'gshadow',
          'sudoers',
          'sudoers-d',
        ],
        syscalls: ['identity'],
      ),
    ),
    AuditPreset(
      'compliance',
      'presetCompliance',
      _patch(
        base,
        watches: allWatches
            .where(
              (id) => ![
                'docker-conf',
                'docker-sock',
                'containerd',
                'k8s',
              ].contains(id),
            )
            .toList(),
        syscalls: allSyscalls,
        backlog: 32768,
        lock: true,
      ),
    ),
    AuditPreset(
      'container',
      'presetContainer',
      _patch(
        base,
        watches: [
          ...defaultWatchIds,
          'docker-conf',
          'docker-sock',
          'containerd',
          'k8s',
        ],
        syscalls: allSyscalls,
        backlog: 32768,
      ),
    ),
    AuditPreset(
      'incident',
      'presetIncident',
      _patch(
        base,
        watches: [...defaultWatchIds, 'lastlog', 'wtmp', 'btmp'],
        syscalls: allSyscalls,
        backlog: 65536,
        lock: true,
      ),
    ),
  ];
}

List<AuditIssue> validateAuditInput(AuditInput inp) {
  final issues = <AuditIssue>[];
  void err(String key, [List<Object?> args = const []]) =>
      issues.add(AuditIssue(true, key, args));
  void warn(String key, [List<Object?> args = const []]) =>
      issues.add(AuditIssue(false, key, args));
  if (inp.backlog < 64 || inp.backlog > 4194304) err('errBacklog');
  if (inp.failureMode < 0 || inp.failureMode > 2) err('errFailureMode');
  if (inp.rateLimit < 0 || inp.rateLimit > 10000) err('errRateLimit');
  if (inp.backlogWait < 0 || inp.backlogWait > 3600000) err('errBacklogWait');
  final watchPaths = <String>{
    for (final w in kWatches)
      if (inp.watchIds.contains(w.id)) w.path,
  };
  for (final w in inp.customWatches) {
    final path = w.path.trim();
    if (path.isEmpty) {
      err('errWatchPathEmpty');
    } else if (!path.startsWith('/') || RegExp(r'\s').hasMatch(path)) {
      err('errWatchPathInvalid', [path]);
    } else if (!watchPaths.add(path)) {
      err('errWatchPathDup', [path]);
    }
    final perm = w.perm.trim();
    if (!RegExp(r'^[rwxa]+$').hasMatch(perm) ||
        perm.split('').toSet().length != perm.length) {
      err('errWatchPerm', [perm.isEmpty ? '(empty)' : perm]);
    }
    final key = w.key.trim();
    if (!RegExp(r'^[A-Za-z0-9_.-]+$').hasMatch(key)) {
      err('errWatchKey', [key.isEmpty ? '(empty)' : key]);
    }
  }
  if (inp.syscallIds.contains('privileged')) {
    final parsed = parsePrivilegedPaths(inp.privilegedPaths);
    for (final bad in parsed.invalid) {
      err('errPrivPath', [bad]);
    }
    for (final d in parsed.dup) {
      err('errPrivDup', [d]);
    }
    if (parsed.paths.isEmpty && parsed.invalid.isEmpty) {
      warn('warnPrivEmpty');
    } else if (parsed.paths.isNotEmpty) {
      warn('warnPrivExist');
    }
  }
  for (final raw in inp.customRules.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    if (RegExp(r'^-D(\s|$)').hasMatch(line) ||
        RegExp(r'^-e\s+2(\s|$)').hasMatch(line)) {
      err('errCustomDup');
      continue;
    }
    if (!RegExp(r'^-(w|a|A|W)(\s|$)').hasMatch(line)) {
      err('errCustomSyntax', [line]);
    }
  }
  if (!inp.clearRules) warn('warnNoClear');
  if (!inp.loginuidImmutable) warn('warnNoLoginUid');
  if (inp.lockRules) warn('warnLock');
  if (inp.failureMode == 2) warn('warnPanic');
  if (inp.rateLimit > 0) warn('warnRateLimit', [inp.rateLimit]);
  if (inp.watchIds.isEmpty && inp.customWatches.isEmpty) warn('warnNoWatch');
  if (inp.syscallIds.isEmpty) warn('warnNoSyscall');
  return issues;
}

const String _auid = '-F auid>=1000 -F auid!=4294967295';

List<String> _syscallLines(
  String id,
  List<String> archs,
  List<String> privPaths,
) {
  final out = <String>[];
  switch (id) {
    case 'time':
      for (final a in archs) {
        out.add(
          '-a always,exit -F arch=$a -S adjtimex -S settimeofday -S clock_settime -k time-change',
        );
      }
    case 'locale':
      for (final a in archs) {
        out.add(
          '-a always,exit -F arch=$a -S sethostname -S setdomainname -k system-locale',
        );
      }
    case 'identity':
      for (final a in archs) {
        out.addAll([
          '-a always,exit -F arch=$a -S setuid -S setgid -S setreuid -S setregid -S setresuid -S setresgid $_auid -k identity',
          '-a always,exit -F arch=$a -S execve -C uid!=euid -F euid=0 -k setuid',
          '-a always,exit -F arch=$a -S execve -C gid!=egid -F egid=0 -k setgid',
        ]);
      }
    case 'perm':
      for (final a in archs) {
        out.addAll([
          '-a always,exit -F arch=$a -S chmod -S fchmod -S fchmodat -S chown -S fchown -S fchownat -S lchown $_auid -k perm_mod',
          '-a always,exit -F arch=$a -S setxattr -S lsetxattr -S fsetxattr -S removexattr -S lremovexattr -S fremovexattr $_auid -k xattr',
        ]);
      }
    case 'delete':
      for (final a in archs) {
        out.add(
          '-a always,exit -F arch=$a -S unlink -S unlinkat -S rename -S renameat $_auid -k delete',
        );
      }
    case 'privileged':
      for (final p in privPaths) {
        out.add('-a always,exit -F path=$p -F perm=x $_auid -k privileged');
      }
    case 'modules':
      for (final a in archs) {
        out.add(
          '-a always,exit -F arch=$a -S init_module -S finit_module -S delete_module -k modules',
        );
      }
    case 'mount':
      for (final a in archs) {
        out.add(
          '-a always,exit -F arch=$a -S mount -S umount2 $_auid -k mount',
        );
      }
    case 'ptrace':
      for (final a in archs) {
        out.add(
          '-a always,exit -F arch=$a -S ptrace -S unshare -S setns $_auid -k ptrace',
        );
      }
  }
  return out;
}

String buildAuditRules(AuditInput inp) {
  final lines = <String>[
    '# /etc/audit/rules.d/audit.rules',
    '# 由网工助手「auditd 审计规则生成器」生成',
    '# 架构：${auditArchLabelKey(inp.arch)}',
    '# 加载：sudo augenrules --load && sudo auditctl -l',
    '# 注意：watch 与 path 规则引用的路径必须真实存在，否则加载会失败',
    '# ===== 全局控制 =====',
  ];
  if (inp.clearRules) lines.add('-D');
  lines.addAll([
    '-b ${inp.backlog}',
    '-f ${inp.failureMode}',
    '-r ${inp.rateLimit}',
    '--backlog_wait_time ${inp.backlogWait}',
  ]);
  if (inp.loginuidImmutable) lines.add('--loginuid-immutable');
  lines.add('# ===== 文件与目录监控（watch） =====');
  for (final id in inp.watchIds) {
    final w = kWatches.where((x) => x.id == id).firstOrNull;
    if (w != null) lines.add('-w ${w.path} -p ${w.perm} -k ${w.key}');
  }
  for (final w in inp.customWatches) {
    final path = w.path.trim();
    if (path.isEmpty) continue;
    lines.add('-w $path -p ${w.perm.trim()} -k ${w.key.trim()}');
  }
  lines.add('# ===== 系统调用与特权命令监控 =====');
  final archs = auditArchList(inp.arch);
  final privPaths = inp.syscallIds.contains('privileged')
      ? parsePrivilegedPaths(inp.privilegedPaths).paths
      : const <String>[];
  for (final id in inp.syscallIds) {
    final g = kSyscallGroups.where((x) => x.id == id).firstOrNull;
    if (g == null) continue;
    lines.add('# ${g.label}');
    lines.addAll(_syscallLines(g.id, archs, privPaths));
  }
  final custom = inp.customRules
      .split(RegExp(r'\r?\n'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  if (custom.isNotEmpty) {
    lines.add('# ===== 自定义规则 =====');
    lines.addAll(custom);
  }
  if (inp.lockRules) lines.add('-e 2');
  return lines.join('\n');
}

List<String> collectAuditCheckPaths(AuditInput inp) {
  final out = <String>[];
  final seen = <String>{};
  void add(String p) {
    final path = p.trim();
    if (path.isNotEmpty && seen.add(path)) out.add(path);
  }

  for (final id in inp.watchIds) {
    final w = kWatches.where((x) => x.id == id).firstOrNull;
    if (w != null) add(w.path);
  }
  for (final w in inp.customWatches) {
    add(w.path);
  }
  if (inp.syscallIds.contains('privileged')) {
    for (final p in parsePrivilegedPaths(inp.privilegedPaths).paths) {
      add(p);
    }
  }
  return out;
}

String buildAuditDeployCommands(AuditInput inp) {
  final lines = <String>[];
  final paths = collectAuditCheckPaths(inp);
  if (paths.isNotEmpty) {
    lines.add('# 1. 检查 watch 与 path 规则引用的路径是否存在（输出 MISS 的路径需在规则中注释或删除）');
    lines.add(
      'for p in ${paths.join(' ')}; do if [ -e "\$p" ]; then echo "OK   \$p"; else echo "MISS \$p"; fi; done',
    );
  } else {
    lines.add('# 1. 当前规则未引用任何 watch / path 路径，跳过路径检查');
  }
  lines.addAll([
    '# 2. 备份现有规则文件',
    'sudo cp -a /etc/audit/rules.d/audit.rules /etc/audit/rules.d/audit.rules.bak.\$(date +%F) 2>/dev/null || true',
    '# 3. 保存生成的规则并加载',
    'sudo install -m 0640 -o root -g root audit.rules /etc/audit/rules.d/audit.rules',
    'sudo augenrules --check',
    'sudo augenrules --load',
    '# 4. 确认规则已加载（老系统未启用 augenrules 时可写入 /etc/audit/audit.rules 并重启 auditd）',
    'sudo auditctl -l',
    'sudo auditctl -s',
    '# 5. 验证审计日志是否产生',
    'sudo ausearch -k privileged -ts recent | tail -n 20',
  ]);
  if (inp.lockRules) {
    lines.add('# 注意：已启用 -e 2 锁定规则，修改规则后需重启系统才能重新加载');
  }
  return lines.join('\n');
}

String buildAuditQueryCommands(AuditInput inp) {
  final keys = <String>{
    for (final id in inp.watchIds)
      if (kWatches.where((x) => x.id == id).firstOrNull case final w?) w.key,
    for (final w in inp.customWatches)
      if (w.key.trim().isNotEmpty) w.key.trim(),
    for (final id in inp.syscallIds)
      if (kSyscallGroups.where((x) => x.id == id).firstOrNull case final g?)
        g.key,
  };
  final lines = <String>[];
  if (keys.contains('privileged')) {
    lines.addAll([
      '# 查看特权命令执行记录',
      'sudo ausearch -k privileged -ts today | aureport -f -i',
    ]);
  }
  if (keys.contains('identity')) {
    lines.addAll(['# 查看身份与提权相关事件', 'sudo ausearch -k identity -ts today -i']);
  }
  if (keys.contains('time-change')) {
    lines.addAll(['# 查看时间修改事件', 'sudo ausearch -k time-change -ts today -i']);
  }
  if (keys.contains('delete')) {
    lines.addAll(['# 查看文件删除与重命名事件', 'sudo ausearch -k delete -ts today -i']);
  }
  if (keys.contains('logins')) {
    lines.addAll(['# 查看登录记录相关事件', 'sudo ausearch -k logins -ts today -i']);
  }
  lines.addAll([
    '# 汇总全部规则命中',
    'sudo aureport -k --summary',
    'sudo aureport -x --summary',
    '# 实时跟踪审计日志',
    'sudo tail -f /var/log/audit/audit.log',
    '# 查询被拒绝的操作（EPERM）',
    'sudo ausearch -m EPERM -ts today',
    '# 统计登录失败',
    'sudo aureport -l --failed --summary',
  ]);
  return lines.join('\n');
}

List<AuditRisk> checkAuditRisks(AuditInput inp) {
  final risks = <AuditRisk>[];
  if (inp.failureMode == 2) {
    risks.add(const AuditRisk(AuditRiskLevel.high, 'riskPanic'));
  }
  if (inp.watchIds.isEmpty &&
      inp.customWatches.isEmpty &&
      inp.syscallIds.isEmpty) {
    risks.add(const AuditRisk(AuditRiskLevel.high, 'riskNoRules'));
  }
  if (!inp.clearRules) {
    risks.add(const AuditRisk(AuditRiskLevel.medium, 'riskNoClear'));
  }
  if (!inp.loginuidImmutable) {
    risks.add(const AuditRisk(AuditRiskLevel.medium, 'riskNoLoginUid'));
  }
  if (inp.rateLimit > 0) {
    risks.add(const AuditRisk(AuditRiskLevel.medium, 'riskRateLimit'));
  }
  if (inp.lockRules) {
    risks.add(const AuditRisk(AuditRiskLevel.low, 'riskLock'));
  }
  if (inp.syscallIds.contains('privileged')) {
    risks.add(const AuditRisk(AuditRiskLevel.low, 'riskPriv'));
  }
  if (inp.backlog < 8192) {
    risks.add(const AuditRisk(AuditRiskLevel.low, 'riskBacklog'));
  }
  return risks;
}

AuditRiskLevel overallAuditRisk(List<AuditRisk> risks) {
  if (risks.any((r) => r.level == AuditRiskLevel.high)) {
    return AuditRiskLevel.high;
  }
  if (risks.any((r) => r.level == AuditRiskLevel.medium)) {
    return AuditRiskLevel.medium;
  }
  return AuditRiskLevel.low;
}
