/// sshd_config 生成器（纯 Dart）。
library;

enum PermitRootLogin { prohibitPassword, no, yes, forcedCommandsOnly }

enum ForwardMode { yes, no, local, remote }

enum SshdLogLevel { quiet, fatal, error, info, verbose }

enum SftpSubsystem { internalSftp, opensshUsrLib, opensshUsrLibexec }

extension PermitRootLoginText on PermitRootLogin {
  String get value => switch (this) {
    PermitRootLogin.prohibitPassword => 'prohibit-password',
    PermitRootLogin.no => 'no',
    PermitRootLogin.yes => 'yes',
    PermitRootLogin.forcedCommandsOnly => 'forced-commands-only',
  };
  String get labelKey => switch (this) {
    PermitRootLogin.prohibitPassword => 'rootProhibit',
    PermitRootLogin.no => 'rootNo',
    PermitRootLogin.yes => 'rootYes',
    PermitRootLogin.forcedCommandsOnly => 'rootForced',
  };
}

extension ForwardModeText on ForwardMode {
  String get value => name;
}

extension SshdLogLevelText on SshdLogLevel {
  String get value => name.toUpperCase();
}

extension SftpSubsystemText on SftpSubsystem {
  String get value => switch (this) {
    SftpSubsystem.internalSftp => 'internal-sftp',
    SftpSubsystem.opensshUsrLib => '/usr/lib/openssh/sftp-server',
    SftpSubsystem.opensshUsrLibexec => '/usr/libexec/openssh/sftp-server',
  };
}

class SshdConfig {
  const SshdConfig({
    this.port = 22,
    this.listenAddress = '',
    this.permitRootLogin = PermitRootLogin.prohibitPassword,
    this.passwordAuthentication = false,
    this.pubkeyAuthentication = true,
    this.kbdInteractiveAuthentication = false,
    this.permitEmptyPasswords = false,
    this.usePAM = true,
    this.maxAuthTries = 3,
    this.maxSessions = 10,
    this.loginGraceTime = '30s',
    this.clientAliveInterval = 300,
    this.clientAliveCountMax = 3,
    this.authorizedKeysFile = '.ssh/authorized_keys',
    this.subsystemSftp = SftpSubsystem.internalSftp,
    this.allowUsers = '',
    this.allowGroups = '',
    this.denyUsers = '',
    this.x11Forwarding = false,
    this.allowTcpForwarding = ForwardMode.no,
    this.allowAgentForwarding = false,
    this.useDNS = false,
    this.gssapiAuthentication = false,
    this.printMotd = false,
    this.banner = '',
    this.logLevel = SshdLogLevel.info,
  });

  final int port;
  final String listenAddress;
  final PermitRootLogin permitRootLogin;
  final bool passwordAuthentication;
  final bool pubkeyAuthentication;
  final bool kbdInteractiveAuthentication;
  final bool permitEmptyPasswords;
  final bool usePAM;
  final int maxAuthTries;
  final int maxSessions;
  final String loginGraceTime;
  final int clientAliveInterval;
  final int clientAliveCountMax;
  final String authorizedKeysFile;
  final SftpSubsystem subsystemSftp;
  final String allowUsers;
  final String allowGroups;
  final String denyUsers;
  final bool x11Forwarding;
  final ForwardMode allowTcpForwarding;
  final bool allowAgentForwarding;
  final bool useDNS;
  final bool gssapiAuthentication;
  final bool printMotd;
  final String banner;
  final SshdLogLevel logLevel;

  SshdConfig copyWith({
    int? port,
    String? listenAddress,
    PermitRootLogin? permitRootLogin,
    bool? passwordAuthentication,
    bool? pubkeyAuthentication,
    bool? kbdInteractiveAuthentication,
    bool? permitEmptyPasswords,
    bool? usePAM,
    int? maxAuthTries,
    int? maxSessions,
    String? loginGraceTime,
    int? clientAliveInterval,
    int? clientAliveCountMax,
    String? authorizedKeysFile,
    SftpSubsystem? subsystemSftp,
    String? allowUsers,
    String? allowGroups,
    String? denyUsers,
    bool? x11Forwarding,
    ForwardMode? allowTcpForwarding,
    bool? allowAgentForwarding,
    bool? useDNS,
    bool? gssapiAuthentication,
    bool? printMotd,
    String? banner,
    SshdLogLevel? logLevel,
  }) => SshdConfig(
    port: port ?? this.port,
    listenAddress: listenAddress ?? this.listenAddress,
    permitRootLogin: permitRootLogin ?? this.permitRootLogin,
    passwordAuthentication:
        passwordAuthentication ?? this.passwordAuthentication,
    pubkeyAuthentication: pubkeyAuthentication ?? this.pubkeyAuthentication,
    kbdInteractiveAuthentication:
        kbdInteractiveAuthentication ?? this.kbdInteractiveAuthentication,
    permitEmptyPasswords: permitEmptyPasswords ?? this.permitEmptyPasswords,
    usePAM: usePAM ?? this.usePAM,
    maxAuthTries: maxAuthTries ?? this.maxAuthTries,
    maxSessions: maxSessions ?? this.maxSessions,
    loginGraceTime: loginGraceTime ?? this.loginGraceTime,
    clientAliveInterval: clientAliveInterval ?? this.clientAliveInterval,
    clientAliveCountMax: clientAliveCountMax ?? this.clientAliveCountMax,
    authorizedKeysFile: authorizedKeysFile ?? this.authorizedKeysFile,
    subsystemSftp: subsystemSftp ?? this.subsystemSftp,
    allowUsers: allowUsers ?? this.allowUsers,
    allowGroups: allowGroups ?? this.allowGroups,
    denyUsers: denyUsers ?? this.denyUsers,
    x11Forwarding: x11Forwarding ?? this.x11Forwarding,
    allowTcpForwarding: allowTcpForwarding ?? this.allowTcpForwarding,
    allowAgentForwarding: allowAgentForwarding ?? this.allowAgentForwarding,
    useDNS: useDNS ?? this.useDNS,
    gssapiAuthentication: gssapiAuthentication ?? this.gssapiAuthentication,
    printMotd: printMotd ?? this.printMotd,
    banner: banner ?? this.banner,
    logLevel: logLevel ?? this.logLevel,
  );
}

const SshdConfig kDefaultSshdConfig = SshdConfig();

class SshdIssue {
  const SshdIssue(this.level, this.code);

  final String level;
  final String code;
}

class SshdPreset {
  const SshdPreset(this.key, this.labelKey, this.descKey, this.patch);

  final String key;
  final String labelKey;
  final String descKey;
  final SshdConfig Function(SshdConfig) patch;
}

final List<SshdPreset> kSshdPresets = <SshdPreset>[
  SshdPreset(
    'hardened',
    'presetHardened',
    'presetHardenedDesc',
    (c) => c.copyWith(
      permitRootLogin: PermitRootLogin.prohibitPassword,
      passwordAuthentication: false,
      pubkeyAuthentication: true,
      kbdInteractiveAuthentication: false,
      permitEmptyPasswords: false,
      maxAuthTries: 3,
      loginGraceTime: '30s',
      x11Forwarding: false,
      allowTcpForwarding: ForwardMode.no,
      allowAgentForwarding: false,
      useDNS: false,
      gssapiAuthentication: false,
      logLevel: SshdLogLevel.info,
    ),
  ),
  SshdPreset(
    'key-only',
    'presetKeyOnly',
    'presetKeyOnlyDesc',
    (c) => c.copyWith(
      permitRootLogin: PermitRootLogin.no,
      passwordAuthentication: false,
      pubkeyAuthentication: true,
      kbdInteractiveAuthentication: false,
      permitEmptyPasswords: false,
      maxAuthTries: 3,
      x11Forwarding: false,
      allowTcpForwarding: ForwardMode.no,
      allowAgentForwarding: false,
      useDNS: false,
      gssapiAuthentication: false,
    ),
  ),
  SshdPreset(
    'intranet',
    'presetIntranet',
    'presetIntranetDesc',
    (c) => c.copyWith(
      permitRootLogin: PermitRootLogin.yes,
      passwordAuthentication: true,
      pubkeyAuthentication: true,
      kbdInteractiveAuthentication: true,
      maxAuthTries: 6,
      loginGraceTime: '2m',
      x11Forwarding: false,
      allowTcpForwarding: ForwardMode.yes,
      allowAgentForwarding: false,
      useDNS: false,
      gssapiAuthentication: false,
      printMotd: true,
      logLevel: SshdLogLevel.verbose,
    ),
  ),
];

String _yesNo(bool v) => v ? 'yes' : 'no';

String buildSshdConfig(SshdConfig cfg) {
  final lines = <String>[
    '# /etc/ssh/sshd_config.d/99-custom.conf',
    '# 修改后执行: sshd -t && systemctl reload sshd',
    '',
    '# 网络与认证',
    'Port ${cfg.port}',
  ];
  if (cfg.listenAddress.trim().isNotEmpty) {
    lines.add('ListenAddress ${cfg.listenAddress.trim()}');
  }
  lines.addAll([
    'PermitRootLogin ${cfg.permitRootLogin.value}',
    'PubkeyAuthentication ${_yesNo(cfg.pubkeyAuthentication)}',
    'PasswordAuthentication ${_yesNo(cfg.passwordAuthentication)}',
    'KbdInteractiveAuthentication ${_yesNo(cfg.kbdInteractiveAuthentication)}',
    'PermitEmptyPasswords ${_yesNo(cfg.permitEmptyPasswords)}',
    'UsePAM ${_yesNo(cfg.usePAM)}',
    'AuthorizedKeysFile ${cfg.authorizedKeysFile.trim().isEmpty ? '.ssh/authorized_keys' : cfg.authorizedKeysFile.trim()}',
    'MaxAuthTries ${cfg.maxAuthTries}',
    'LoginGraceTime ${cfg.loginGraceTime.trim().isEmpty ? '30s' : cfg.loginGraceTime.trim()}',
    'LogLevel ${cfg.logLevel.value}',
    '',
    '# 会话保活',
    'ClientAliveInterval ${cfg.clientAliveInterval}',
    'ClientAliveCountMax ${cfg.clientAliveCountMax}',
    'MaxSessions ${cfg.maxSessions}',
    '',
    '# 访问控制',
    cfg.allowUsers.trim().isNotEmpty
        ? 'AllowUsers ${cfg.allowUsers.trim()}'
        : '# AllowUsers user1 user2',
    cfg.allowGroups.trim().isNotEmpty
        ? 'AllowGroups ${cfg.allowGroups.trim()}'
        : '# AllowGroups ssh-users',
    cfg.denyUsers.trim().isNotEmpty
        ? 'DenyUsers ${cfg.denyUsers.trim()}'
        : '# DenyUsers baduser',
    '',
    '# 转发与其他',
    'X11Forwarding ${_yesNo(cfg.x11Forwarding)}',
    'AllowTcpForwarding ${cfg.allowTcpForwarding.value}',
    'AllowAgentForwarding ${_yesNo(cfg.allowAgentForwarding)}',
    'UseDNS ${_yesNo(cfg.useDNS)}',
    'GSSAPIAuthentication ${_yesNo(cfg.gssapiAuthentication)}',
    'PrintMotd ${_yesNo(cfg.printMotd)}',
  ]);
  if (cfg.banner.trim().isNotEmpty) {
    lines.add('Banner ${cfg.banner.trim()}');
  }
  lines.add('Subsystem sftp ${cfg.subsystemSftp.value}');
  return lines.join('\n');
}

List<SshdIssue> validateSshd(SshdConfig cfg) {
  final issues = <SshdIssue>[];
  void err(String code) => issues.add(SshdIssue('error', code));
  void warn(String code) => issues.add(SshdIssue('warning', code));

  if (cfg.port < 1 || cfg.port > 65535) err('errPort');
  final listen = cfg.listenAddress.trim();
  if (listen.isNotEmpty && !RegExp(r'^[0-9a-fA-F:.]+$').hasMatch(listen)) {
    err('errListen');
  }
  if (cfg.maxAuthTries < 1 || cfg.maxAuthTries > 10) {
    err('errMaxAuth');
  } else if (cfg.maxAuthTries > 6) {
    warn('warnMaxAuth');
  }
  if (cfg.maxSessions < 1) err('errMaxSessions');
  if (cfg.clientAliveInterval < 0) err('errAliveInterval');
  if (cfg.clientAliveCountMax < 0) err('errAliveCount');
  if (!RegExp(r'^\d+[smhd]?$').hasMatch(cfg.loginGraceTime.trim())) {
    err('errGrace');
  }
  final banner = cfg.banner.trim();
  if (banner.isNotEmpty && !banner.startsWith('/')) err('errBanner');
  if ([
    cfg.allowUsers,
    cfg.allowGroups,
    cfg.denyUsers,
  ].any((v) => v.contains(','))) {
    err('errComma');
  }
  if (cfg.permitEmptyPasswords) err('errEmptyPassword');
  if (!cfg.pubkeyAuthentication &&
      !cfg.passwordAuthentication &&
      !cfg.kbdInteractiveAuthentication) {
    warn('warnNoAuth');
  }
  if (cfg.permitRootLogin == PermitRootLogin.yes) {
    warn('warnRootYes');
  }
  if (cfg.passwordAuthentication) warn('warnPassword');
  if (cfg.x11Forwarding) warn('warnX11');
  if (cfg.allowTcpForwarding == ForwardMode.yes) warn('warnTcpForward');
  if (cfg.allowAgentForwarding) warn('warnAgentForward');
  if (cfg.useDNS) warn('warnUseDns');
  if (cfg.gssapiAuthentication) warn('warnGssapi');
  if (!cfg.usePAM && cfg.passwordAuthentication) warn('warnNoPam');
  return issues;
}

String buildSshdTestCommands(SshdConfig cfg) {
  final port = cfg.port > 0 && cfg.port <= 65535 ? cfg.port : 22;
  return [
    '# 1. 校验配置语法',
    'sudo sshd -t -f /etc/ssh/sshd_config.d/99-custom.conf',
    '# 2. 查看最终生效值',
    "sudo sshd -T | grep -Ei '^(port|permitrootlogin|passwordauthentication|pubkeyauthentication|maxauthtries)'",
    '# 3. 平滑重载（保持当前会话不断开）',
    'sudo systemctl reload sshd || sudo systemctl reload ssh',
    '# 4. 从另一终端验证登录',
    'ssh -p $port -o PubkeyAuthentication=yes -o PasswordAuthentication=no user@host',
    '# 5. 端口监听确认',
    "ss -tlnp | grep ':$port'",
  ].join('\n');
}
