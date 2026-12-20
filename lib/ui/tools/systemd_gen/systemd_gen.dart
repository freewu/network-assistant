/// Systemd Unit 生成器的计算部分（纯 Dart）。
library;

/// 服务类型选项。
const List<String> kSystemdTypes = <String>[
  'simple',
  'forking',
  'oneshot',
  'notify',
  'idle',
];

/// 重启策略选项。
const List<String> kSystemdRestarts = <String>[
  'no',
  'on-failure',
  'always',
  'on-abnormal',
];

/// WantedBy 选项。
const List<String> kSystemdWantedBy = <String>[
  'multi-user.target',
  'graphical.target',
  'basic.target',
];

/// Systemd 配置。
class SystemdConfig {
  const SystemdConfig({
    required this.name,
    required this.description,
    required this.type,
    required this.user,
    required this.group,
    required this.workdir,
    required this.execStart,
    required this.execStop,
    required this.execReload,
    required this.envFile,
    required this.after,
    required this.env,
    required this.restart,
    required this.restartSec,
    required this.timeoutStopSec,
    required this.limitNofile,
    required this.wantedBy,
  });

  final String name;
  final String description;
  final String type;
  final String user;
  final String group;
  final String workdir;
  final String execStart;
  final String execStop;
  final String execReload;
  final String envFile;
  final String after;
  final String env;
  final String restart;
  final String restartSec;
  final String timeoutStopSec;
  final String limitNofile;
  final String wantedBy;
}

/// 模板。
class SystemdTemplate {
  const SystemdTemplate({
    required this.key,
    required this.labelKey,
    required this.descKey,
    required this.patch,
  });

  final String key;
  final String labelKey;
  final String descKey;
  final SystemdConfig patch;
}

/// 内置模板。
const List<SystemdTemplate> kSystemdTemplates = <SystemdTemplate>[
  SystemdTemplate(
    key: 'node',
    labelKey: 'tplNode',
    descKey: 'tplNodeDesc',
    patch: SystemdConfig(
      name: 'myapp',
      description: 'My Application',
      type: 'simple',
      user: 'www',
      group: 'www',
      workdir: '/opt/myapp',
      execStart: '/usr/local/bin/myapp --config /etc/myapp/config.yml',
      execStop: '',
      execReload: '',
      envFile: '/etc/myapp/env',
      after: 'network.target network-online.target',
      env: '',
      restart: 'on-failure',
      restartSec: '5',
      timeoutStopSec: '30',
      limitNofile: '65536',
      wantedBy: 'multi-user.target',
    ),
  ),
  SystemdTemplate(
    key: 'python',
    labelKey: 'tplPython',
    descKey: 'tplPythonDesc',
    patch: SystemdConfig(
      name: 'myscript',
      description: 'My Python Service',
      type: 'simple',
      user: 'app',
      group: 'app',
      workdir: '/opt/myscript',
      execStart: '/opt/myscript/.venv/bin/python -u /opt/myscript/main.py',
      execStop: '',
      execReload: '',
      envFile: '-/etc/myscript/env',
      after: 'network.target',
      env: 'PYTHONUNBUFFERED=1\nTZ=Asia/Shanghai',
      restart: 'on-failure',
      restartSec: '10',
      timeoutStopSec: '30',
      limitNofile: '32768',
      wantedBy: 'multi-user.target',
    ),
  ),
  SystemdTemplate(
    key: 'oneshot',
    labelKey: 'tplOneshot',
    descKey: 'tplOneshotDesc',
    patch: SystemdConfig(
      name: 'init-data',
      description: 'Initialize data volume',
      type: 'oneshot',
      user: 'root',
      group: 'root',
      workdir: '/usr/local/bin',
      execStart: '/usr/local/bin/init-data.sh',
      execStop: '',
      execReload: '',
      envFile: '',
      after: 'local-fs.target network.target',
      env: '',
      restart: 'no',
      restartSec: '',
      timeoutStopSec: '120',
      limitNofile: '',
      wantedBy: 'multi-user.target',
    ),
  ),
];

/// 默认配置。
SystemdConfig get kDefaultSystemdConfig => kSystemdTemplates.first.patch;

/// 规范化服务名（补 .service 后缀，非法字符替换为 -）。
String systemdUnitName(String name) {
  final raw = (name.trim().isEmpty ? 'myapp' : name.trim()).replaceAll(
    RegExp(r'[^A-Za-z0-9@._-]'),
    '-',
  );
  return raw.endsWith('.service') ? raw : '$raw.service';
}

/// 去掉 `.service` 后缀的短名，用于 systemctl 参数。
String systemdServiceShortName(String name) =>
    systemdUnitName(name).replaceAll(RegExp(r'\.service$'), '');

/// 校验表单，返回错误码列表。
List<String> validateSystemd(SystemdConfig cfg) {
  final errors = <String>[];
  if (cfg.name.trim().isEmpty) errors.add('errName');
  if (cfg.description.trim().isEmpty) errors.add('errDescription');
  if (cfg.execStart.trim().isEmpty) {
    errors.add('errExecStart');
  } else if (!cfg.execStart.trim().startsWith('/')) {
    errors.add('errExecStartAbsolute');
  }
  if (cfg.type == 'oneshot' && cfg.restart != 'no') {
    errors.add('errOneshotRestart');
  }
  if (cfg.type == 'forking' && !cfg.execStart.contains('daemon')) {
    errors.add('errForkingDaemon');
  }
  if (cfg.limitNofile.isNotEmpty &&
      !RegExp(r'^\d+(:\d+)?$').hasMatch(cfg.limitNofile.trim())) {
    errors.add('errLimitNofile');
  }
  if (cfg.restartSec.isNotEmpty &&
      !RegExp(r'^\d+(s|min)?$').hasMatch(cfg.restartSec.trim())) {
    errors.add('errRestartSec');
  }
  return errors;
}

/// 生成 .service unit 文件内容。
String buildSystemdUnitFile(SystemdConfig cfg) {
  final lines = <String>[
    '[Unit]',
    'Description=${cfg.description.trim().isEmpty ? systemdServiceShortName(cfg.name) : cfg.description.trim()}',
  ];
  if (cfg.after.trim().isNotEmpty) lines.add('After=${cfg.after.trim()}');
  lines.add('Wants=network-online.target');
  lines.add('');
  lines.add('[Service]');
  lines.add('Type=${cfg.type}');
  if (cfg.user.trim().isNotEmpty) lines.add('User=${cfg.user.trim()}');
  if (cfg.group.trim().isNotEmpty) lines.add('Group=${cfg.group.trim()}');
  if (cfg.workdir.trim().isNotEmpty) {
    lines.add('WorkingDirectory=${cfg.workdir.trim()}');
  }
  if (cfg.envFile.trim().isNotEmpty) {
    lines.add('EnvironmentFile=${cfg.envFile.trim()}');
  }
  for (final line
      in cfg.env.split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty)) {
    lines.add('Environment="${line.replaceAll('"', r'\"')}"');
  }
  lines.add('ExecStart=${cfg.execStart.trim()}');
  if (cfg.execStop.trim().isNotEmpty) {
    lines.add('ExecStop=${cfg.execStop.trim()}');
  }
  if (cfg.execReload.trim().isNotEmpty) {
    lines.add('ExecReload=${cfg.execReload.trim()}');
  }
  lines.add('Restart=${cfg.restart}');
  if (cfg.restartSec.trim().isNotEmpty) {
    lines.add('RestartSec=${cfg.restartSec.trim()}');
  }
  if (cfg.timeoutStopSec.trim().isNotEmpty) {
    lines.add('TimeoutStopSec=${cfg.timeoutStopSec.trim()}');
  }
  if (cfg.limitNofile.trim().isNotEmpty) {
    lines.add('LimitNOFILE=${cfg.limitNofile.trim()}');
  }
  if (cfg.type == 'oneshot') lines.add('RemainAfterExit=yes');
  lines.add('StandardOutput=journal');
  lines.add('StandardError=journal');
  lines.add('');
  lines.add('[Install]');
  lines.add(
    'WantedBy=${cfg.wantedBy.trim().isEmpty ? 'multi-user.target' : cfg.wantedBy.trim()}',
  );
  return '${lines.join('\n')}\n';
}

/// 生成安装 / 排障命令（含写入 heredoc）。
String buildSystemdInstallCommands(SystemdConfig cfg) {
  final unit = systemdUnitName(cfg.name);
  final short = systemdServiceShortName(cfg.name);
  final unitFile = buildSystemdUnitFile(cfg).trimRight();
  final text = <String>[
    '# 1. 写入 unit 文件 (改完必须 daemon-reload)',
    "sudo tee /etc/systemd/system/$unit > /dev/null <<'EOF'",
    unitFile,
    'EOF',
    '',
    '# 2. 重载并设为开机自启 + 立即启动',
    'sudo systemctl daemon-reload',
    'sudo systemctl enable --now $unit',
    '',
    '# 3. 查看状态与最近日志',
    'sudo systemctl status $short --no-pager',
    'journalctl -u $short -n 50 --no-pager',
    '',
    '# 4. 修改配置后重新加载',
    'sudo systemctl daemon-reload && sudo systemctl restart $short',
  ].join('\n');
  return '$text\n';
}
