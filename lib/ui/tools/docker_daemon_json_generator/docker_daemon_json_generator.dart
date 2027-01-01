/// Docker daemon.json 生成：可视化拼装 /etc/docker/daemon.json，
/// 校验参数并生成部署与排障命令。
library;

import 'dart:convert';

enum DockerRiskLevel { high, medium, low }

class WindowsPathGuard {
  const WindowsPathGuard();
}

class DockerDaemonInput {
  const DockerDaemonInput({
    required this.dataRoot,
    required this.storageDriver,
    required this.cgroupDriver,
    required this.logDriver,
    required this.maxSize,
    required this.maxFile,
    required this.liveRestore,
    required this.bip,
    required this.fixedCidr,
    required this.addressPoolBase,
    required this.addressPoolSize,
    required this.disableBridge,
    required this.iptables,
    required this.ipForward,
    required this.ipMasq,
    required this.userlandProxy,
    required this.registryMirrors,
    required this.insecureRegistries,
    required this.dns,
    required this.dnsSearch,
    required this.maxConcurrentDownloads,
    required this.maxConcurrentUploads,
    required this.metricsAddr,
    required this.noNewPrivileges,
    required this.enableUlimits,
    required this.ulimits,
    required this.experimental,
  });

  final String dataRoot;
  final String storageDriver;
  final String cgroupDriver;
  final String logDriver;
  final String maxSize;
  final String maxFile;
  final bool liveRestore;
  final String bip;
  final String fixedCidr;
  final String addressPoolBase;
  final String addressPoolSize;
  final bool disableBridge;
  final bool iptables;
  final bool ipForward;
  final bool ipMasq;
  final bool userlandProxy;
  final String registryMirrors;
  final String insecureRegistries;
  final String dns;
  final String dnsSearch;
  final String maxConcurrentDownloads;
  final String maxConcurrentUploads;
  final String metricsAddr;
  final bool noNewPrivileges;
  final bool enableUlimits;
  final String ulimits;
  final bool experimental;

  DockerDaemonInput copyWith({
    String? dataRoot,
    String? storageDriver,
    String? cgroupDriver,
    String? logDriver,
    String? maxSize,
    String? maxFile,
    bool? liveRestore,
    String? bip,
    String? fixedCidr,
    String? addressPoolBase,
    String? addressPoolSize,
    bool? disableBridge,
    bool? iptables,
    bool? ipForward,
    bool? ipMasq,
    bool? userlandProxy,
    String? registryMirrors,
    String? insecureRegistries,
    String? dns,
    String? dnsSearch,
    String? maxConcurrentDownloads,
    String? maxConcurrentUploads,
    String? metricsAddr,
    bool? noNewPrivileges,
    bool? enableUlimits,
    String? ulimits,
    bool? experimental,
  }) => DockerDaemonInput(
    dataRoot: dataRoot ?? this.dataRoot,
    storageDriver: storageDriver ?? this.storageDriver,
    cgroupDriver: cgroupDriver ?? this.cgroupDriver,
    logDriver: logDriver ?? this.logDriver,
    maxSize: maxSize ?? this.maxSize,
    maxFile: maxFile ?? this.maxFile,
    liveRestore: liveRestore ?? this.liveRestore,
    bip: bip ?? this.bip,
    fixedCidr: fixedCidr ?? this.fixedCidr,
    addressPoolBase: addressPoolBase ?? this.addressPoolBase,
    addressPoolSize: addressPoolSize ?? this.addressPoolSize,
    disableBridge: disableBridge ?? this.disableBridge,
    iptables: iptables ?? this.iptables,
    ipForward: ipForward ?? this.ipForward,
    ipMasq: ipMasq ?? this.ipMasq,
    userlandProxy: userlandProxy ?? this.userlandProxy,
    registryMirrors: registryMirrors ?? this.registryMirrors,
    insecureRegistries: insecureRegistries ?? this.insecureRegistries,
    dns: dns ?? this.dns,
    dnsSearch: dnsSearch ?? this.dnsSearch,
    maxConcurrentDownloads:
        maxConcurrentDownloads ?? this.maxConcurrentDownloads,
    maxConcurrentUploads: maxConcurrentUploads ?? this.maxConcurrentUploads,
    metricsAddr: metricsAddr ?? this.metricsAddr,
    noNewPrivileges: noNewPrivileges ?? this.noNewPrivileges,
    enableUlimits: enableUlimits ?? this.enableUlimits,
    ulimits: ulimits ?? this.ulimits,
    experimental: experimental ?? this.experimental,
  );
}

const String kDaemonJsonPath = '/etc/docker/daemon.json';
const String kDefaultDataRoot = '/var/lib/docker';

const DockerDaemonInput kDefaultDockerInput = DockerDaemonInput(
  dataRoot: kDefaultDataRoot,
  storageDriver: 'overlay2',
  cgroupDriver: '',
  logDriver: 'json-file',
  maxSize: '100m',
  maxFile: '3',
  liveRestore: true,
  bip: '',
  fixedCidr: '',
  addressPoolBase: '',
  addressPoolSize: '',
  disableBridge: false,
  iptables: true,
  ipForward: true,
  ipMasq: true,
  userlandProxy: true,
  registryMirrors: '',
  insecureRegistries: '',
  dns: '',
  dnsSearch: '',
  maxConcurrentDownloads: '',
  maxConcurrentUploads: '',
  metricsAddr: '',
  noNewPrivileges: false,
  enableUlimits: false,
  ulimits: '65535:65535',
  experimental: false,
);

class DockerPreset {
  const DockerPreset({
    required this.key,
    required this.labelKey,
    required this.descKey,
    required this.input,
  });

  final String key;
  final String labelKey;
  final String descKey;
  final DockerDaemonInput input;
}

const List<DockerPreset> kDockerPresets = <DockerPreset>[
  DockerPreset(
    key: 'prod',
    labelKey: 'presetProd',
    descKey: 'presetProdDesc',
    input: kDefaultDockerInput,
  ),
  DockerPreset(
    key: 'logrotate',
    labelKey: 'presetLogrotate',
    descKey: 'presetLogrotateDesc',
    input: DockerDaemonInput(
      dataRoot: kDefaultDataRoot,
      storageDriver: 'overlay2',
      cgroupDriver: '',
      logDriver: 'json-file',
      maxSize: '100m',
      maxFile: '5',
      liveRestore: true,
      bip: '',
      fixedCidr: '',
      addressPoolBase: '',
      addressPoolSize: '',
      disableBridge: false,
      iptables: true,
      ipForward: true,
      ipMasq: true,
      userlandProxy: true,
      registryMirrors: '',
      insecureRegistries: '',
      dns: '',
      dnsSearch: '',
      maxConcurrentDownloads: '',
      maxConcurrentUploads: '',
      metricsAddr: '',
      noNewPrivileges: false,
      enableUlimits: false,
      ulimits: '65535:65535',
      experimental: false,
    ),
  ),
  DockerPreset(
    key: 'k8s',
    labelKey: 'presetK8s',
    descKey: 'presetK8sDesc',
    input: DockerDaemonInput(
      dataRoot: kDefaultDataRoot,
      storageDriver: 'overlay2',
      cgroupDriver: 'systemd',
      logDriver: 'json-file',
      maxSize: '100m',
      maxFile: '3',
      liveRestore: true,
      bip: '',
      fixedCidr: '',
      addressPoolBase: '10.20.0.0/16',
      addressPoolSize: '24',
      disableBridge: false,
      iptables: true,
      ipForward: true,
      ipMasq: true,
      userlandProxy: false,
      registryMirrors: '',
      insecureRegistries: '',
      dns: '',
      dnsSearch: '',
      maxConcurrentDownloads: '',
      maxConcurrentUploads: '',
      metricsAddr: '',
      noNewPrivileges: false,
      enableUlimits: false,
      ulimits: '65535:65535',
      experimental: false,
    ),
  ),
  DockerPreset(
    key: 'mirror',
    labelKey: 'presetMirror',
    descKey: 'presetMirrorDesc',
    input: DockerDaemonInput(
      dataRoot: kDefaultDataRoot,
      storageDriver: 'overlay2',
      cgroupDriver: '',
      logDriver: 'json-file',
      maxSize: '100m',
      maxFile: '3',
      liveRestore: true,
      bip: '',
      fixedCidr: '',
      addressPoolBase: '',
      addressPoolSize: '',
      disableBridge: false,
      iptables: true,
      ipForward: true,
      ipMasq: true,
      userlandProxy: true,
      registryMirrors: 'https://docker.m.daocloud.io\nhttps://dockerproxy.com',
      insecureRegistries: '',
      dns: '223.5.5.5, 119.29.29.29',
      dnsSearch: 'example.internal',
      maxConcurrentDownloads: '',
      maxConcurrentUploads: '',
      metricsAddr: '',
      noNewPrivileges: false,
      enableUlimits: false,
      ulimits: '65535:65535',
      experimental: false,
    ),
  ),
  DockerPreset(
    key: 'security',
    labelKey: 'presetSecurity',
    descKey: 'presetSecurityDesc',
    input: DockerDaemonInput(
      dataRoot: kDefaultDataRoot,
      storageDriver: 'overlay2',
      cgroupDriver: '',
      logDriver: 'local',
      maxSize: '100m',
      maxFile: '5',
      liveRestore: true,
      bip: '',
      fixedCidr: '',
      addressPoolBase: '',
      addressPoolSize: '',
      disableBridge: false,
      iptables: true,
      ipForward: true,
      ipMasq: true,
      userlandProxy: true,
      registryMirrors: '',
      insecureRegistries: '',
      dns: '',
      dnsSearch: '',
      maxConcurrentDownloads: '',
      maxConcurrentUploads: '',
      metricsAddr: '127.0.0.1:9323',
      noNewPrivileges: true,
      enableUlimits: true,
      ulimits: '65535:65535',
      experimental: true,
    ),
  ),
];

const List<String> kStorageDrivers = ['', 'overlay2', 'btrfs', 'zfs', 'vfs'];
const List<String> kCgroupDrivers = ['', 'systemd', 'cgroupfs'];
const List<String> kLogDrivers = [
  'json-file',
  'local',
  'journald',
  'syslog',
  'none',
];

class DockerRisk {
  const DockerRisk(this.level, this.key, [this.args = const <Object?>[]]);

  final DockerRiskLevel level;
  final String key;
  final List<Object?> args;
}

List<String> dockerParseLines(String text) => text
    .split(RegExp(r'\r?\n'))
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .toList();

List<String> dockerParseTokens(String text) => text
    .split(RegExp(r'[,\s]+'))
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .toList();

bool isValidDockerIpv4(String ip) {
  final m = RegExp(
    r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$',
  ).firstMatch(ip);
  if (m == null) return false;
  for (var i = 1; i <= 4; i++) {
    final s = m.group(i)!;
    final n = int.parse(s);
    if (n < 0 || n > 255 || '$n' != s) return false;
  }
  return true;
}

int? _ipToInt(String ip) {
  if (!isValidDockerIpv4(ip)) return null;
  final p = ip.split('.').map(int.parse).toList();
  return ((p[0] << 24) | (p[1] << 16) | (p[2] << 8) | p[3]) & 0xffffffff;
}

class ParsedCidr {
  const ParsedCidr(this.ip, this.prefix, this.start, this.end);

  final String ip;
  final int prefix;
  final int start;
  final int end;
}

ParsedCidr? parseDockerCidr(String text) {
  final m = RegExp(r'^([^/]+)/(\d{1,2})$').firstMatch(text.trim());
  if (m == null) return null;
  final ipInt = _ipToInt(m.group(1)!);
  final prefix = int.parse(m.group(2)!);
  if (ipInt == null || prefix < 0 || prefix > 32) return null;
  final mask = prefix == 0 ? 0 : (0xffffffff << (32 - prefix)) & 0xffffffff;
  final start = ipInt & mask;
  final size = prefix == 32 ? 1 : 1 << (32 - prefix);
  return ParsedCidr(m.group(1)!, prefix, start, start + size - 1);
}

bool dockerCidrContains(String outer, String inner) {
  final a = parseDockerCidr(outer);
  final b = parseDockerCidr(inner);
  if (a == null || b == null) return false;
  return b.start >= a.start && b.end <= a.end;
}

bool _rangesOverlap(ParsedCidr a, ParsedCidr b) =>
    a.start <= b.end && b.start <= a.end;

bool supportsDockerLogRotation(String driver) =>
    driver == 'json-file' || driver == 'local';

({int soft, int hard})? parseDockerUlimit(String raw) {
  final m = RegExp(r'^(\d+)(?::(\d+))?$').firstMatch(raw.trim());
  if (m == null) return null;
  final soft = int.parse(m.group(1)!);
  final hard = m.group(2) == null ? soft : int.parse(m.group(2)!);
  if (soft > hard) return null;
  return (soft: soft, hard: hard);
}

List<String> validateDockerDaemon(DockerDaemonInput inp) {
  final errors = <String>[];
  final dataRoot = inp.dataRoot.trim();
  if (dataRoot.isEmpty) {
    errors.add('errDataRootEmpty');
  } else if (!dataRoot.startsWith('/')) {
    errors.add('errDataRootAbs');
  } else if (RegExp(r'\s').hasMatch(dataRoot)) {
    errors.add('errDataRootSpace');
  }
  if (supportsDockerLogRotation(inp.logDriver)) {
    final size = inp.maxSize.trim();
    final file = inp.maxFile.trim();
    if (size.isNotEmpty &&
        !RegExp(r'^\d+[kmg]$', caseSensitive: false).hasMatch(size)) {
      errors.add('errMaxSize');
    }
    if (file.isNotEmpty && !RegExp(r'^[1-9]\d*$').hasMatch(file)) {
      errors.add('errMaxFile');
    }
  }
  final bip = inp.bip.trim();
  final fixed = inp.fixedCidr.trim();
  if (inp.disableBridge && (bip.isNotEmpty || fixed.isNotEmpty)) {
    errors.add('errBridgeBip');
  }
  final bipParsed = bip.isNotEmpty ? parseDockerCidr(bip) : null;
  if (bip.isNotEmpty && bipParsed == null) errors.add('errBip');
  if (fixed.isNotEmpty) {
    final fixedParsed = parseDockerCidr(fixed);
    if (fixedParsed == null) {
      errors.add('errFixedCidr');
    } else if (bipParsed != null && !dockerCidrContains(bip, fixed)) {
      errors.add('errFixedInBip');
    }
  }
  final poolBase = inp.addressPoolBase.trim();
  final poolSize = inp.addressPoolSize.trim();
  if (poolBase.isNotEmpty) {
    final baseParsed = parseDockerCidr(poolBase);
    if (baseParsed == null) {
      errors.add('errPoolBase');
    } else if (poolSize.isEmpty) {
      errors.add('errPoolSizeEmpty');
    } else if (!RegExp(r'^\d+$').hasMatch(poolSize) ||
        int.parse(poolSize) < 16 ||
        int.parse(poolSize) > 32) {
      errors.add('errPoolSizeRange');
    } else if (int.parse(poolSize) < baseParsed.prefix) {
      errors.add('errPoolSizeSmall');
    } else if (bipParsed != null && _rangesOverlap(bipParsed, baseParsed)) {
      errors.add('errPoolOverlapBip');
    }
  } else if (poolSize.isNotEmpty) {
    errors.add('errPoolBaseEmpty');
  }
  for (final m in dockerParseLines(inp.registryMirrors)) {
    if (!RegExp(r'^https?:\/\/[^\s/]+', caseSensitive: false).hasMatch(m)) {
      errors.add('errMirror');
    }
  }
  for (final r in dockerParseLines(inp.insecureRegistries)) {
    final ok =
        !RegExp(r'^https?:\/\/', caseSensitive: false).hasMatch(r) &&
        RegExp(r'^[A-Za-z0-9.\-\[\]:]+(\/\d{1,2})?$').hasMatch(r) &&
        (!r.contains('/') || parseDockerCidr(r) != null);
    if (!ok) errors.add('errInsecure');
  }
  for (final d in dockerParseTokens(inp.dns)) {
    if (!isValidDockerIpv4(d)) errors.add('errDns');
  }
  final domainRe = RegExp(
    r'^[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?(\.[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?)*$',
  );
  for (final s in dockerParseTokens(inp.dnsSearch)) {
    if (!domainRe.hasMatch(s)) errors.add('errDnsSearch');
  }
  if (inp.maxConcurrentDownloads.trim().isNotEmpty &&
      !RegExp(r'^[1-9]\d*$').hasMatch(inp.maxConcurrentDownloads.trim())) {
    errors.add('errDownloads');
  }
  if (inp.maxConcurrentUploads.trim().isNotEmpty &&
      !RegExp(r'^[1-9]\d*$').hasMatch(inp.maxConcurrentUploads.trim())) {
    errors.add('errUploads');
  }
  final metrics = inp.metricsAddr.trim();
  if (metrics.isNotEmpty) {
    final m = RegExp(r'^[A-Za-z0-9.\-\[\]:]+:(\d{1,5})$').firstMatch(metrics);
    final port = m == null ? 0 : int.parse(m.group(1)!);
    if (m == null || port < 1 || port > 65535) errors.add('errMetrics');
  }
  if (inp.enableUlimits) {
    final raw = inp.ulimits.trim();
    if (raw.isEmpty) {
      errors.add('errUlimitEmpty');
    } else if (!RegExp(r'^\d+(?::\d+)?$').hasMatch(raw)) {
      errors.add('errUlimitFormat');
    } else if (parseDockerUlimit(raw) == null) {
      errors.add('errUlimitOrder');
    }
  }
  return errors;
}

Map<String, Object?> buildDockerDaemonConfig(DockerDaemonInput inp) {
  final cfg = <String, Object?>{};
  cfg['data-root'] = inp.dataRoot.trim();
  if (inp.storageDriver.isNotEmpty) cfg['storage-driver'] = inp.storageDriver;
  if (inp.cgroupDriver.isNotEmpty) {
    cfg['exec-opts'] = ['native.cgroupdriver=${inp.cgroupDriver}'];
  }
  cfg['log-driver'] = inp.logDriver;
  if (supportsDockerLogRotation(inp.logDriver)) {
    final logOpts = <String, String>{};
    if (inp.maxSize.trim().isNotEmpty) logOpts['max-size'] = inp.maxSize.trim();
    if (inp.maxFile.trim().isNotEmpty) logOpts['max-file'] = inp.maxFile.trim();
    if (logOpts.isNotEmpty) cfg['log-opts'] = logOpts;
  }
  if (inp.liveRestore) cfg['live-restore'] = true;
  if (inp.disableBridge) cfg['bridge'] = 'none';
  if (inp.bip.trim().isNotEmpty) cfg['bip'] = inp.bip.trim();
  if (inp.fixedCidr.trim().isNotEmpty) cfg['fixed-cidr'] = inp.fixedCidr.trim();
  if (inp.addressPoolBase.trim().isNotEmpty) {
    cfg['default-address-pools'] = [
      {
        'base': inp.addressPoolBase.trim(),
        'size': int.tryParse(inp.addressPoolSize.trim()) ?? 24,
      },
    ];
  }
  if (!inp.iptables) cfg['iptables'] = false;
  if (!inp.ipForward) cfg['ip-forward'] = false;
  if (!inp.ipMasq) cfg['ip-masq'] = false;
  if (!inp.userlandProxy) cfg['userland-proxy'] = false;
  final mirrors = dockerParseLines(inp.registryMirrors);
  if (mirrors.isNotEmpty) cfg['registry-mirrors'] = mirrors;
  final insecure = dockerParseLines(inp.insecureRegistries);
  if (insecure.isNotEmpty) cfg['insecure-registries'] = insecure;
  final dns = dockerParseTokens(inp.dns);
  if (dns.isNotEmpty) cfg['dns'] = dns;
  final search = dockerParseTokens(inp.dnsSearch);
  if (search.isNotEmpty) cfg['dns-search'] = search;
  if (inp.maxConcurrentDownloads.trim().isNotEmpty) {
    cfg['max-concurrent-downloads'] = int.tryParse(
      inp.maxConcurrentDownloads.trim(),
    );
  }
  if (inp.maxConcurrentUploads.trim().isNotEmpty) {
    cfg['max-concurrent-uploads'] = int.tryParse(
      inp.maxConcurrentUploads.trim(),
    );
  }
  if (inp.metricsAddr.trim().isNotEmpty) {
    cfg['metrics-addr'] = inp.metricsAddr.trim();
  }
  if (inp.noNewPrivileges) cfg['no-new-privileges'] = true;
  if (inp.enableUlimits) {
    final lim = parseDockerUlimit(inp.ulimits) ?? (soft: 65535, hard: 65535);
    cfg['default-ulimits'] = {
      'nofile': {'Name': 'nofile', 'Hard': lim.hard, 'Soft': lim.soft},
    };
  }
  if (inp.experimental) cfg['experimental'] = true;
  return cfg;
}

String buildDockerDaemonJson(DockerDaemonInput inp) =>
    const JsonEncoder.withIndent('  ').convert(buildDockerDaemonConfig(inp));

String buildDockerDeployCommands(DockerDaemonInput inp) {
  final root = inp.dataRoot.trim().isEmpty
      ? kDefaultDataRoot
      : inp.dataRoot.trim();
  final lines = <String>[
    '# 1. 备份现有 daemon.json（不存在时忽略）',
    'sudo cp $kDaemonJsonPath $kDaemonJsonPath.bak 2>/dev/null || true',
    '# 2. 将上方生成的 JSON 保存为 ./daemon.json 后写入目标路径（权限 0644）',
    'sudo mkdir -p /etc/docker && sudo install -m 0644 ./daemon.json $kDaemonJsonPath',
    '# 3. 校验 JSON 与 Docker 配置（Docker 20.10+ 支持 --validate）',
    'sudo dockerd --validate --config-file $kDaemonJsonPath',
  ];
  if (root != kDefaultDataRoot) {
    lines.addAll([
      '# 4. 修改了 data-root（$root）：先停 Docker 再同步旧数据，确认新目录磁盘空间充足',
      'sudo systemctl stop docker docker.socket',
      'sudo mkdir -p $root && sudo rsync -aP $kDefaultDataRoot/ $root/',
    ]);
  } else {
    lines.add('# 4. data-root 未修改，无需迁移数据目录');
  }
  lines.addAll([
    '# 5. 重启 Docker 使配置生效（会中断容器，建议在可中断窗口执行）',
    'sudo systemctl daemon-reload && sudo systemctl restart docker',
    '# 6. 验证配置生效',
    "docker info --format '{{.DockerRootDir}} {{.Driver}} {{.LoggingDriver}}'",
    '# 7. 回滚（启动失败时恢复备份并重启）',
    'sudo cp $kDaemonJsonPath.bak $kDaemonJsonPath && sudo systemctl restart docker',
  ]);
  return lines.join('\n');
}

String buildDockerCheckCommands(DockerDaemonInput? inp) {
  final root = inp?.dataRoot.trim().isEmpty ?? true
      ? kDefaultDataRoot
      : inp!.dataRoot.trim();
  return [
    '# 查看配置是否生效（数据目录 / 存储驱动 / 日志驱动 / 镜像加速）',
    "docker info --format '{{.DockerRootDir}} {{.Driver}} {{.LoggingDriver}}'",
    "docker info --format '{{json .RegistryConfig.Mirrors}}'",
    '# 查看存储占用与最大的容器日志文件',
    'sudo du -sh $root',
    "sudo find $root/containers -name '*-json.log' -exec du -h {} + 2>/dev/null | sort -h | tail -10",
    '# 排查 systemd drop-in 与 daemon.json 的冲突参数',
    'grep -R "ExecStart" /etc/systemd/system/docker.service.d/ /lib/systemd/system/docker.service /etc/systemd/system/docker.service 2>/dev/null',
    '# 查看 dockerd 启动日志与报错',
    'sudo journalctl -u docker -n 100 --no-pager',
    '# 查看默认网桥与地址池占用',
    "docker network inspect bridge --format '{{json .IPAM.Config}}'",
  ].join('\n');
}

bool _isLoopbackAddr(String addr) {
  final host = addr.replaceFirst(RegExp(r':\d+$'), '');
  return host == 'localhost' ||
      host == '127.0.0.1' ||
      host == '[::1]' ||
      host == '::1' ||
      host.startsWith('127.');
}

List<DockerRisk> checkDockerRisks(DockerDaemonInput inp) {
  final risks = <DockerRisk>[];
  final root = inp.dataRoot.trim();
  if (root.isNotEmpty && root != kDefaultDataRoot) {
    risks.add(DockerRisk(DockerRiskLevel.medium, 'riskDataRoot', [root]));
  }
  if (inp.storageDriver == 'vfs') {
    risks.add(const DockerRisk(DockerRiskLevel.medium, 'riskVfs'));
  }
  if (inp.cgroupDriver == 'cgroupfs') {
    risks.add(const DockerRisk(DockerRiskLevel.low, 'riskCgroupfs'));
  }
  if (inp.logDriver == 'none') {
    risks.add(const DockerRisk(DockerRiskLevel.high, 'riskLogNone'));
  }
  if (!supportsDockerLogRotation(inp.logDriver)) {
    risks.add(
      DockerRisk(DockerRiskLevel.low, 'riskLogDriver', [inp.logDriver]),
    );
  } else if (inp.maxSize.trim().isEmpty || inp.maxFile.trim().isEmpty) {
    risks.add(const DockerRisk(DockerRiskLevel.medium, 'riskLogRotation'));
  }
  if (inp.liveRestore) {
    risks.add(const DockerRisk(DockerRiskLevel.low, 'riskLiveRestore'));
  }
  if (inp.disableBridge) {
    risks.add(const DockerRisk(DockerRiskLevel.medium, 'riskDisableBridge'));
  }
  if (!inp.iptables && !inp.userlandProxy) {
    risks.add(const DockerRisk(DockerRiskLevel.high, 'riskNoIptablesProxy'));
  } else if (!inp.iptables) {
    risks.add(const DockerRisk(DockerRiskLevel.medium, 'riskNoIptables'));
  } else if (!inp.userlandProxy) {
    risks.add(const DockerRisk(DockerRiskLevel.low, 'riskNoProxy'));
  }
  if (!inp.ipForward) {
    risks.add(const DockerRisk(DockerRiskLevel.medium, 'riskNoIpForward'));
  }
  if (!inp.ipMasq) {
    risks.add(const DockerRisk(DockerRiskLevel.low, 'riskNoIpMasq'));
  }
  if (dockerParseLines(
    inp.registryMirrors,
  ).any((m) => RegExp(r'^http:\/\/', caseSensitive: false).hasMatch(m))) {
    risks.add(const DockerRisk(DockerRiskLevel.medium, 'riskHttpMirror'));
  }
  if (dockerParseLines(inp.insecureRegistries).isNotEmpty) {
    risks.add(const DockerRisk(DockerRiskLevel.medium, 'riskInsecure'));
  }
  if (inp.noNewPrivileges) {
    risks.add(const DockerRisk(DockerRiskLevel.low, 'riskNoNewPriv'));
  }
  if (inp.enableUlimits) {
    risks.add(
      DockerRisk(DockerRiskLevel.low, 'riskUlimits', [inp.ulimits.trim()]),
    );
  }
  final metrics = inp.metricsAddr.trim();
  if (metrics.isNotEmpty) {
    if (_isLoopbackAddr(metrics)) {
      risks.add(DockerRisk(DockerRiskLevel.low, 'riskMetricsLocal', [metrics]));
    } else {
      risks.add(
        DockerRisk(DockerRiskLevel.medium, 'riskMetricsPublic', [metrics]),
      );
    }
  }
  if (inp.experimental) {
    risks.add(const DockerRisk(DockerRiskLevel.low, 'riskExperimental'));
  }
  return risks;
}

DockerRiskLevel overallDockerRisk(List<DockerRisk> risks) {
  if (risks.any((r) => r.level == DockerRiskLevel.high)) {
    return DockerRiskLevel.high;
  }
  if (risks.any((r) => r.level == DockerRiskLevel.medium)) {
    return DockerRiskLevel.medium;
  }
  return DockerRiskLevel.low;
}
