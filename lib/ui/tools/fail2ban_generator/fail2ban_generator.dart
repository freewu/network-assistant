/// fail2ban 配置生成：按 Jail 与封禁策略生成 jail.local，
/// 附风险检查、验证与解封命令。
library;

enum BreakTimeUnit { s, m, h, d, w }

enum BanAction {
  iptablesMultiport,
  nftablesMultiport,
  firewallcmdRichRules,
  ufw,
}

extension BanActionValue on BanAction {
  String get value => switch (this) {
    BanAction.iptablesMultiport => 'iptables-multiport',
    BanAction.nftablesMultiport => 'nftables-multiport',
    BanAction.firewallcmdRichRules => 'firewallcmd-rich-rules',
    BanAction.ufw => 'ufw',
  };
}

enum SshLogPreset { debian, rhel, systemd }

enum RiskLevel { high, medium, low }

class Fail2banJails {
  const Fail2banJails({
    this.sshd = true,
    this.nginxHttpAuth = false,
    this.nginxLimitReq = false,
    this.nginxBotsearch = false,
  });

  final bool sshd;
  final bool nginxHttpAuth;
  final bool nginxLimitReq;
  final bool nginxBotsearch;

  Fail2banJails copyWith({
    bool? sshd,
    bool? nginxHttpAuth,
    bool? nginxLimitReq,
    bool? nginxBotsearch,
  }) => Fail2banJails(
    sshd: sshd ?? this.sshd,
    nginxHttpAuth: nginxHttpAuth ?? this.nginxHttpAuth,
    nginxLimitReq: nginxLimitReq ?? this.nginxLimitReq,
    nginxBotsearch: nginxBotsearch ?? this.nginxBotsearch,
  );
}

class Fail2banConfig {
  const Fail2banConfig({
    this.ignoreip = '127.0.0.1/8 ::1',
    this.bantimeValue = 1,
    this.bantimeUnit = BreakTimeUnit.h,
    this.findtimeValue = 10,
    this.findtimeUnit = BreakTimeUnit.m,
    this.maxretry = 5,
    this.banaction = BanAction.iptablesMultiport,
    this.increment = false,
    this.sshLogPreset = SshLogPreset.debian,
    this.sshPort = 'ssh',
    this.webPort = 'http,https',
    this.jails = const Fail2banJails(),
    this.customJails = '',
  });

  final String ignoreip;
  final double bantimeValue;
  final BreakTimeUnit bantimeUnit;
  final double findtimeValue;
  final BreakTimeUnit findtimeUnit;
  final double maxretry;
  final BanAction banaction;
  final bool increment;
  final SshLogPreset sshLogPreset;
  final String sshPort;
  final String webPort;
  final Fail2banJails jails;
  final String customJails;

  Fail2banConfig copyWith({
    String? ignoreip,
    double? bantimeValue,
    BreakTimeUnit? bantimeUnit,
    double? findtimeValue,
    BreakTimeUnit? findtimeUnit,
    double? maxretry,
    BanAction? banaction,
    bool? increment,
    SshLogPreset? sshLogPreset,
    String? sshPort,
    String? webPort,
    Fail2banJails? jails,
    String? customJails,
  }) => Fail2banConfig(
    ignoreip: ignoreip ?? this.ignoreip,
    bantimeValue: bantimeValue ?? this.bantimeValue,
    bantimeUnit: bantimeUnit ?? this.bantimeUnit,
    findtimeValue: findtimeValue ?? this.findtimeValue,
    findtimeUnit: findtimeUnit ?? this.findtimeUnit,
    maxretry: maxretry ?? this.maxretry,
    banaction: banaction ?? this.banaction,
    increment: increment ?? this.increment,
    sshLogPreset: sshLogPreset ?? this.sshLogPreset,
    sshPort: sshPort ?? this.sshPort,
    webPort: webPort ?? this.webPort,
    jails: jails ?? this.jails,
    customJails: customJails ?? this.customJails,
  );
}

const Fail2banConfig kDefaultF2bConfig = Fail2banConfig();

class F2bRisk {
  const F2bRisk(this.level, this.key);

  final RiskLevel level;
  final String key;
}

class JailDef {
  const JailDef({
    required this.key,
    required this.labelKey,
    required this.configSection,
    required this.descKey,
    required this.logPath,
    required this.behaviorKey,
    required this.noteKey,
  });

  final String key;
  final String labelKey;
  final String configSection;
  final String descKey;
  final String logPath;
  final String behaviorKey;
  final String noteKey;
}

const List<JailDef> kJails = [
  JailDef(
    key: 'sshd',
    labelKey: 'jailSshd',
    configSection: 'sshd',
    descKey: 'jailSshdDesc',
    logPath: '/var/log/auth.log 或 /var/log/secure',
    behaviorKey: 'jailSshdBehavior',
    noteKey: 'jailSshdNote',
  ),
  JailDef(
    key: 'nginxHttpAuth',
    labelKey: 'jailNginxHttpAuth',
    configSection: 'nginx-http-auth',
    descKey: 'jailNginxHttpAuthDesc',
    logPath: '/var/log/nginx/error.log',
    behaviorKey: 'jailNginxHttpAuthBehavior',
    noteKey: 'jailNginxHttpAuthNote',
  ),
  JailDef(
    key: 'nginxLimitReq',
    labelKey: 'jailNginxLimitReq',
    configSection: 'nginx-limit-req',
    descKey: 'jailNginxLimitReqDesc',
    logPath: '/var/log/nginx/error.log',
    behaviorKey: 'jailNginxLimitReqBehavior',
    noteKey: 'jailNginxLimitReqNote',
  ),
  JailDef(
    key: 'nginxBotsearch',
    labelKey: 'jailNginxBotsearch',
    configSection: 'nginx-botsearch',
    descKey: 'jailNginxBotsearchDesc',
    logPath: '/var/log/nginx/access.log',
    behaviorKey: 'jailNginxBotsearchBehavior',
    noteKey: 'jailNginxBotsearchNote',
  ),
];

class BanActionInfo {
  const BanActionInfo(this.value, this.descKey);

  final BanAction value;
  final String descKey;
}

const List<BanActionInfo> kBanActions = [
  BanActionInfo(BanAction.iptablesMultiport, 'banActionIptables'),
  BanActionInfo(BanAction.nftablesMultiport, 'banActionNftables'),
  BanActionInfo(BanAction.firewallcmdRichRules, 'banActionFirewalld'),
  BanActionInfo(BanAction.ufw, 'banActionUfw'),
];

class SshLogPresetInfo {
  const SshLogPresetInfo({
    required this.value,
    required this.labelKey,
    required this.logPath,
  });

  final SshLogPreset value;
  final String labelKey;
  final String logPath;
}

const List<SshLogPresetInfo> kSshLogPresets = [
  SshLogPresetInfo(
    value: SshLogPreset.debian,
    labelKey: 'logPresetDebian',
    logPath: '/var/log/auth.log',
  ),
  SshLogPresetInfo(
    value: SshLogPreset.rhel,
    labelKey: 'logPresetRhel',
    logPath: '/var/log/secure',
  ),
  SshLogPresetInfo(
    value: SshLogPreset.systemd,
    labelKey: 'logPresetSystemd',
    logPath: '',
  ),
];

class F2bPreset {
  const F2bPreset({
    required this.key,
    required this.labelKey,
    required this.descKey,
    required this.config,
  });

  final String key;
  final String labelKey;
  final String descKey;
  final Fail2banConfig config;
}

final List<F2bPreset> kF2bPresets = [
  F2bPreset(
    key: 'ssh',
    labelKey: 'presetSsh',
    descKey: 'presetSshDesc',
    config: kDefaultF2bConfig.copyWith(
      bantimeValue: 1,
      bantimeUnit: BreakTimeUnit.h,
      findtimeValue: 10,
      findtimeUnit: BreakTimeUnit.m,
      maxretry: 5,
      banaction: BanAction.iptablesMultiport,
      increment: true,
      sshPort: 'ssh',
      jails: const Fail2banJails(sshd: true),
    ),
  ),
  F2bPreset(
    key: 'ssh-nginx',
    labelKey: 'presetSshNginx',
    descKey: 'presetSshNginxDesc',
    config: kDefaultF2bConfig.copyWith(
      bantimeValue: 2,
      bantimeUnit: BreakTimeUnit.h,
      findtimeValue: 10,
      findtimeUnit: BreakTimeUnit.m,
      maxretry: 5,
      banaction: BanAction.iptablesMultiport,
      increment: true,
      sshPort: 'ssh',
      webPort: 'http,https',
      jails: const Fail2banJails(
        sshd: true,
        nginxHttpAuth: true,
        nginxLimitReq: true,
        nginxBotsearch: true,
      ),
    ),
  ),
  F2bPreset(
    key: 'centos',
    labelKey: 'presetCentos',
    descKey: 'presetCentosDesc',
    config: kDefaultF2bConfig.copyWith(
      bantimeValue: 1,
      bantimeUnit: BreakTimeUnit.h,
      findtimeValue: 10,
      findtimeUnit: BreakTimeUnit.m,
      maxretry: 5,
      banaction: BanAction.firewallcmdRichRules,
      increment: false,
      sshLogPreset: SshLogPreset.rhel,
      sshPort: 'ssh',
      jails: const Fail2banJails(sshd: true),
    ),
  ),
  F2bPreset(
    key: 'strict',
    labelKey: 'presetStrict',
    descKey: 'presetStrictDesc',
    config: kDefaultF2bConfig.copyWith(
      bantimeValue: 1,
      bantimeUnit: BreakTimeUnit.d,
      findtimeValue: 5,
      findtimeUnit: BreakTimeUnit.m,
      maxretry: 3,
      banaction: BanAction.iptablesMultiport,
      increment: true,
      sshPort: 'ssh',
      webPort: 'http,https',
      jails: const Fail2banJails(
        sshd: true,
        nginxHttpAuth: true,
        nginxLimitReq: true,
        nginxBotsearch: true,
      ),
    ),
  ),
];

const Map<BreakTimeUnit, double> _kUnitSeconds = {
  BreakTimeUnit.s: 1,
  BreakTimeUnit.m: 60,
  BreakTimeUnit.h: 3600,
  BreakTimeUnit.d: 86400,
  BreakTimeUnit.w: 604800,
};

double toSeconds(double value, BreakTimeUnit unit) =>
    (value < 0 ? 0 : value) * _kUnitSeconds[unit]!;

String formatDuration(double seconds) {
  final s = seconds < 0 ? 0 : seconds.round();
  if (s == 0) return '0';
  if (s % 604800 == 0) return '${s ~/ 604800}w';
  if (s % 86400 == 0) return '${s ~/ 86400}d';
  if (s % 3600 == 0) return '${s ~/ 3600}h';
  if (s % 60 == 0) return '${s ~/ 60}m';
  return '$s';
}

String sshLogPath(SshLogPreset preset) {
  for (final p in kSshLogPresets) {
    if (p.value == preset) return p.logPath;
  }
  return '';
}

List<String> parseCustomJails(String text) {
  final seen = <String>{};
  final out = <String>[];
  final valid = RegExp(r'^[A-Za-z0-9_.-]+$');
  for (final raw in text.split(RegExp(r'\r?\n'))) {
    final name = raw.trim();
    if (name.isEmpty || name.startsWith('#')) continue;
    if (!valid.hasMatch(name)) continue;
    if (!seen.add(name)) continue;
    out.add(name);
  }
  return out;
}

List<String> enabledJailNames(Fail2banConfig cfg) {
  final names = <String>[];
  if (cfg.jails.sshd) names.add('sshd');
  if (cfg.jails.nginxHttpAuth) names.add('nginx-http-auth');
  if (cfg.jails.nginxLimitReq) names.add('nginx-limit-req');
  if (cfg.jails.nginxBotsearch) names.add('nginx-botsearch');
  for (final c in parseCustomJails(cfg.customJails)) {
    if (!names.contains(c)) names.add(c);
  }
  return names;
}

List<String> validateF2b(Fail2banConfig cfg) {
  final errors = <String>[];
  if (!(cfg.bantimeValue > 0)) errors.add('errBantime');
  if (!(cfg.findtimeValue > 0)) errors.add('errFindtime');
  if (!(cfg.maxretry > 0)) errors.add('errMaxretry');
  if (enabledJailNames(cfg).isEmpty) errors.add('errNoJail');
  if (cfg.jails.sshd && cfg.sshPort.trim().isEmpty) errors.add('errSshPort');
  if (cfg.sshPort.contains('\n')) errors.add('errSshPortNewline');
  if (cfg.webPort.trim().isEmpty &&
      (cfg.jails.nginxHttpAuth ||
          cfg.jails.nginxLimitReq ||
          cfg.jails.nginxBotsearch)) {
    errors.add('errWebPort');
  }
  return errors;
}

String buildJailLocal(Fail2banConfig cfg) {
  final bantime = formatDuration(toSeconds(cfg.bantimeValue, cfg.bantimeUnit));
  final findtime = formatDuration(
    toSeconds(cfg.findtimeValue, cfg.findtimeUnit),
  );
  final jailNames = enabledJailNames(cfg);
  final lines = <String>[];
  lines.add('# fail2ban 配置（jail.local）');
  lines.add('# 建议保存为: /etc/fail2ban/jail.local');
  lines.add(
    '# 全局: bantime=$bantime findtime=$findtime maxretry=${_fmtNum(cfg.maxretry)} banaction=${cfg.banaction.value}',
  );
  lines.add(
    '# 启用 Jail: ${jailNames.isNotEmpty ? jailNames.join(', ') : '(无)'}',
  );
  lines.add('# 校验命令: sudo fail2ban-client -t');
  lines.add('# 应用配置: sudo systemctl restart fail2ban');
  lines.add('# 注意: 修改前先备份现有配置；本文件覆盖 /etc/fail2ban/jail.conf，不要直接修改 jail.conf');
  lines.add('[DEFAULT]');
  final ignore = cfg.ignoreip.trim();
  lines.add('ignoreip = ${ignore.isEmpty ? '127.0.0.1/8 ::1' : ignore}');
  lines.add('bantime = $bantime');
  lines.add('findtime = $findtime');
  lines.add('maxretry = ${_fmtNum(cfg.maxretry)}');
  lines.add('banaction = ${cfg.banaction.value}');
  if (cfg.increment) {
    lines.add('bantime.increment = true');
    lines.add('bantime.factor = 2');
    lines.add('bantime.maxtime = 1w');
  }

  if (cfg.jails.sshd) {
    lines.add('[sshd]');
    lines.add('enabled = true');
    lines.add('filter = sshd');
    final port = cfg.sshPort.trim();
    lines.add('port = ${port.isEmpty ? 'ssh' : port}');
    if (cfg.sshLogPreset == SshLogPreset.systemd) {
      lines.add('backend = systemd');
    } else {
      lines.add('logpath = ${sshLogPath(cfg.sshLogPreset)}');
    }
  }
  final webPortRaw = cfg.webPort.trim();
  final webPort = webPortRaw.isEmpty ? 'http,https' : webPortRaw;
  final nginxJails = [
    (
      on: cfg.jails.nginxHttpAuth,
      section: 'nginx-http-auth',
      log: '/var/log/nginx/error.log',
    ),
    (
      on: cfg.jails.nginxLimitReq,
      section: 'nginx-limit-req',
      log: '/var/log/nginx/error.log',
    ),
    (
      on: cfg.jails.nginxBotsearch,
      section: 'nginx-botsearch',
      log: '/var/log/nginx/access.log',
    ),
  ];
  for (final j in nginxJails) {
    if (!j.on) continue;
    lines.add('[${j.section}]');
    lines.add('enabled = true');
    lines.add('filter = ${j.section}');
    lines.add('port = http,https');
    lines.add('logpath = ${j.log}');
  }
  if (cfg.jails.nginxHttpAuth ||
      cfg.jails.nginxLimitReq ||
      cfg.jails.nginxBotsearch) {
    lines.add('# Nginx 端口参考: $webPort');
  }
  for (final name in parseCustomJails(cfg.customJails)) {
    lines.add('[$name]');
    lines.add('enabled = true');
    lines.add('filter = $name');
    lines.add('logpath = /var/log/$name.log');
  }
  return lines.join('\n');
}

String _fmtNum(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : '$v';

String buildF2bCommands(Fail2banConfig cfg) {
  final jailNames = enabledJailNames(cfg);
  final sampleJail = jailNames.isNotEmpty ? jailNames.first : 'sshd';
  final logFile = cfg.sshLogPreset == SshLogPreset.systemd
      ? '/var/log/auth.log'
      : sshLogPath(cfg.sshLogPreset);
  final lines = [
    '# 1. 备份现有配置（如不存在则忽略）',
    'sudo cp -a /etc/fail2ban/jail.local /etc/fail2ban/jail.local.bak 2>/dev/null || true',
    '# 2. 将生成内容保存为 /etc/fail2ban/jail.local 后校验语法',
    'sudo fail2ban-client -t',
    '# 3. 重启服务并查看 jail 状态',
    'sudo systemctl restart fail2ban',
    'sudo systemctl status fail2ban --no-pager',
    'sudo fail2ban-client status',
    'sudo fail2ban-client status $sampleJail',
    '# 4. 查看/解封封禁 IP（示例 IP 请替换为实际地址）',
    'sudo fail2ban-client set $sampleJail unbanip 203.0.113.10',
    '# 5. 测试 filter 是否匹配本机日志（按需执行）',
    'sudo fail2ban-regex $logFile $sampleJail',
    '# 6. 测试封禁与解封动作（使用测试 IP，避免误封自己）',
    'sudo fail2ban-client set $sampleJail banip 203.0.113.50',
    'sudo fail2ban-client set $sampleJail unbanip 203.0.113.50',
    '# 7. 跟踪 fail2ban 日志确认封禁动作生效',
    'sudo tail -f /var/log/fail2ban.log',
  ];
  return lines.join('\n');
}

List<F2bRisk> checkF2bRisks(Fail2banConfig cfg) {
  final risks = <F2bRisk>[];
  final jailNames = enabledJailNames(cfg);
  if (jailNames.isEmpty) {
    risks.add(const F2bRisk(RiskLevel.high, 'riskNoJail'));
  }
  if (cfg.jails.sshd && cfg.sshPort.trim().isEmpty) {
    risks.add(const F2bRisk(RiskLevel.high, 'riskSshPort'));
  }
  final ignore = cfg.ignoreip.trim();
  if (ignore.isEmpty) {
    risks.add(const F2bRisk(RiskLevel.medium, 'riskIgnoreEmpty'));
  }
  if (RegExp(r'(^|[\s,])0\.0\.0\.0/0([\s,]|$)').hasMatch(ignore) ||
      RegExp(r'(^|\s)\*(\s|$)').hasMatch(ignore)) {
    risks.add(const F2bRisk(RiskLevel.high, 'riskIgnoreAll'));
  }
  if (cfg.maxretry < 3) {
    risks.add(const F2bRisk(RiskLevel.high, 'riskMaxretryLow'));
  }
  final banSec = toSeconds(cfg.bantimeValue, cfg.bantimeUnit);
  if (banSec < 600) {
    risks.add(const F2bRisk(RiskLevel.medium, 'riskBanShort'));
  }
  final findSec = toSeconds(cfg.findtimeValue, cfg.findtimeUnit);
  if (findSec > banSec * 4) {
    risks.add(const F2bRisk(RiskLevel.low, 'riskFindLong'));
  }
  if (cfg.jails.sshd && cfg.banaction == BanAction.ufw) {
    risks.add(const F2bRisk(RiskLevel.low, 'riskUfw'));
  }
  if (cfg.jails.sshd &&
      cfg.sshLogPreset != SshLogPreset.systemd &&
      cfg.sshLogPreset == SshLogPreset.debian &&
      cfg.banaction == BanAction.firewallcmdRichRules) {
    risks.add(const F2bRisk(RiskLevel.low, 'riskFirewalldDebian'));
  }
  if (cfg.increment && banSec < 600) {
    risks.add(const F2bRisk(RiskLevel.low, 'riskIncrementShort'));
  }
  if (cfg.jails.nginxHttpAuth ||
      cfg.jails.nginxLimitReq ||
      cfg.jails.nginxBotsearch) {
    risks.add(const F2bRisk(RiskLevel.low, 'riskNginxLogs'));
  }
  return risks;
}

RiskLevel overallRisk(List<F2bRisk> risks) {
  if (risks.any((r) => r.level == RiskLevel.high)) return RiskLevel.high;
  if (risks.any((r) => r.level == RiskLevel.medium)) return RiskLevel.medium;
  return RiskLevel.low;
}
