/// Swap 与 ulimit 规划：按内存 / 场景估算 Swap 与 swappiness，
/// 按并发连接推算 nofile / nproc 并生成 sysctl、limits.conf、systemd 配置。
library;

enum SwapScenario { general, database, redis, k8s, desktop }

enum SwapKind { swapfile, partition, lvm }

enum SwapRiskLevel { high, medium, low }

class SwapUlimitInput {
  const SwapUlimitInput({
    required this.ramGb,
    required this.scenario,
    required this.swappiness,
    required this.customSwapGb,
    required this.currentSwapGb,
    required this.swapKind,
    required this.swapPath,
    required this.enableSwap,
    required this.hibernate,
    required this.concurrency,
    required this.fdPerConn,
    required this.fdRedundancy,
    required this.nprocTarget,
    required this.limitsTarget,
    required this.memlockUnlimited,
  });

  final double ramGb;
  final SwapScenario scenario;
  final int swappiness;
  final double customSwapGb;
  final double currentSwapGb;
  final SwapKind swapKind;
  final String swapPath;
  final bool enableSwap;
  final bool hibernate;
  final int concurrency;
  final double fdPerConn;
  final double fdRedundancy;
  final int nprocTarget;
  final String limitsTarget;
  final bool memlockUnlimited;

  SwapUlimitInput copyWith({
    double? ramGb,
    SwapScenario? scenario,
    int? swappiness,
    double? customSwapGb,
    double? currentSwapGb,
    SwapKind? swapKind,
    String? swapPath,
    bool? enableSwap,
    bool? hibernate,
    int? concurrency,
    double? fdPerConn,
    double? fdRedundancy,
    int? nprocTarget,
    String? limitsTarget,
    bool? memlockUnlimited,
  }) => SwapUlimitInput(
    ramGb: ramGb ?? this.ramGb,
    scenario: scenario ?? this.scenario,
    swappiness: swappiness ?? this.swappiness,
    customSwapGb: customSwapGb ?? this.customSwapGb,
    currentSwapGb: currentSwapGb ?? this.currentSwapGb,
    swapKind: swapKind ?? this.swapKind,
    swapPath: swapPath ?? this.swapPath,
    enableSwap: enableSwap ?? this.enableSwap,
    hibernate: hibernate ?? this.hibernate,
    concurrency: concurrency ?? this.concurrency,
    fdPerConn: fdPerConn ?? this.fdPerConn,
    fdRedundancy: fdRedundancy ?? this.fdRedundancy,
    nprocTarget: nprocTarget ?? this.nprocTarget,
    limitsTarget: limitsTarget ?? this.limitsTarget,
    memlockUnlimited: memlockUnlimited ?? this.memlockUnlimited,
  );
}

const SwapUlimitInput kDefaultSwapInput = SwapUlimitInput(
  ramGb: 16,
  scenario: SwapScenario.general,
  swappiness: 10,
  customSwapGb: 0,
  currentSwapGb: 0,
  swapKind: SwapKind.swapfile,
  swapPath: '/swapfile',
  enableSwap: true,
  hibernate: false,
  concurrency: 10000,
  fdPerConn: 2,
  fdRedundancy: 20,
  nprocTarget: 4096,
  limitsTarget: '*',
  memlockUnlimited: false,
);

class SwapPreset {
  const SwapPreset({
    required this.key,
    required this.labelKey,
    required this.descKey,
    required this.input,
  });

  final String key;
  final String labelKey;
  final String descKey;
  final SwapUlimitInput input;
}

const List<SwapPreset> kSwapPresets = <SwapPreset>[
  SwapPreset(
    key: 'general',
    labelKey: 'presetGeneral',
    descKey: 'presetGeneralDesc',
    input: kDefaultSwapInput,
  ),
  SwapPreset(
    key: 'database',
    labelKey: 'presetDatabase',
    descKey: 'presetDatabaseDesc',
    input: SwapUlimitInput(
      ramGb: 64,
      scenario: SwapScenario.database,
      swappiness: 1,
      customSwapGb: 0,
      currentSwapGb: 0,
      swapKind: SwapKind.lvm,
      swapPath: '/dev/vg0/swap_lv',
      enableSwap: true,
      hibernate: false,
      concurrency: 5000,
      fdPerConn: 1,
      fdRedundancy: 25,
      nprocTarget: 8192,
      limitsTarget: '*',
      memlockUnlimited: false,
    ),
  ),
  SwapPreset(
    key: 'redis',
    labelKey: 'presetRedis',
    descKey: 'presetRedisDesc',
    input: SwapUlimitInput(
      ramGb: 32,
      scenario: SwapScenario.redis,
      swappiness: 1,
      customSwapGb: 0,
      currentSwapGb: 0,
      swapKind: SwapKind.swapfile,
      swapPath: '/swapfile',
      enableSwap: true,
      hibernate: false,
      concurrency: 20000,
      fdPerConn: 1,
      fdRedundancy: 20,
      nprocTarget: 4096,
      limitsTarget: '*',
      memlockUnlimited: false,
    ),
  ),
  SwapPreset(
    key: 'k8s',
    labelKey: 'presetK8s',
    descKey: 'presetK8sDesc',
    input: SwapUlimitInput(
      ramGb: 64,
      scenario: SwapScenario.k8s,
      swappiness: 0,
      customSwapGb: 0,
      currentSwapGb: 0,
      swapKind: SwapKind.swapfile,
      swapPath: '/swapfile',
      enableSwap: false,
      hibernate: false,
      concurrency: 50000,
      fdPerConn: 1,
      fdRedundancy: 20,
      nprocTarget: 8192,
      limitsTarget: '*',
      memlockUnlimited: false,
    ),
  ),
  SwapPreset(
    key: 'gateway',
    labelKey: 'presetGateway',
    descKey: 'presetGatewayDesc',
    input: SwapUlimitInput(
      ramGb: 32,
      scenario: SwapScenario.general,
      swappiness: 10,
      customSwapGb: 0,
      currentSwapGb: 0,
      swapKind: SwapKind.swapfile,
      swapPath: '/swapfile',
      enableSwap: true,
      hibernate: false,
      concurrency: 100000,
      fdPerConn: 2,
      fdRedundancy: 20,
      nprocTarget: 16384,
      limitsTarget: '*',
      memlockUnlimited: false,
    ),
  ),
  SwapPreset(
    key: 'desktop',
    labelKey: 'presetDesktop',
    descKey: 'presetDesktopDesc',
    input: SwapUlimitInput(
      ramGb: 32,
      scenario: SwapScenario.desktop,
      swappiness: 60,
      customSwapGb: 0,
      currentSwapGb: 0,
      swapKind: SwapKind.swapfile,
      swapPath: '/swapfile',
      enableSwap: true,
      hibernate: true,
      concurrency: 2000,
      fdPerConn: 2,
      fdRedundancy: 20,
      nprocTarget: 4096,
      limitsTarget: '*',
      memlockUnlimited: false,
    ),
  ),
];

const List<int> kNoFileTiers = <int>[
  1024,
  2048,
  4096,
  8192,
  16384,
  32768,
  65535,
  131072,
  262144,
  524288,
  1048576,
];

const List<int> kNprocTiers = <int>[
  512,
  1024,
  2048,
  4096,
  8192,
  16384,
  32768,
  65536,
  131072,
  262144,
];

class SwapRisk {
  const SwapRisk(this.level, this.key, [this.args = const <Object?>[]]);

  final SwapRiskLevel level;
  final String key;
  final List<Object?> args;
}

class SwapPlan {
  const SwapPlan({
    required this.recommendedSwapGb,
    required this.plannedSwapGb,
    required this.swapMb,
    required this.hibernateNeedGb,
    required this.fdRaw,
    required this.fdWithRedundancy,
    required this.fdTotal,
    required this.nofileSoft,
    required this.nofileHard,
    required this.nprocSoft,
    required this.nprocHard,
    required this.fsNrOpen,
    required this.fsFileMax,
    required this.currentSwapConfigured,
  });

  final double recommendedSwapGb;
  final double plannedSwapGb;
  final int swapMb;
  final double hibernateNeedGb;
  final double fdRaw;
  final double fdWithRedundancy;
  final double fdTotal;
  final int nofileSoft;
  final int nofileHard;
  final int nprocSoft;
  final int nprocHard;
  final int fsNrOpen;
  final int fsFileMax;
  final bool currentSwapConfigured;
}

String swapFmtInt(int n) {
  final s = n.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return buf.toString();
}

String swapFmtNum(double n) {
  final fixed = (n * 100).round() / 100;
  final parts = fixed.toString().split('.');
  final head = swapFmtInt(int.parse(parts.first));
  if (parts.length < 2) return head;
  return '$head.${parts[1]}';
}

String fmtGb(double n) => '${swapFmtNum(n)} GB';

int _ceilTier(double v, List<int> tiers) {
  for (final t in tiers) {
    if (v <= t) return t;
  }
  return tiers.last;
}

int _tierAbove(num v, List<int> tiers) {
  for (final t in tiers) {
    if (t > v) return t;
  }
  return tiers.last;
}

double recommendSwapGb(double ramGb, SwapScenario scenario, bool hibernate) {
  double base;
  switch (scenario) {
    case SwapScenario.k8s:
      base = 0;
    case SwapScenario.general:
      if (ramGb <= 2) {
        base = ramGb * 2;
      } else if (ramGb <= 8) {
        base = ramGb;
      } else if (ramGb <= 64) {
        base = ramGb * 0.5;
      } else {
        base = ramGb * 0.25 > 32 ? 32 : ramGb * 0.25;
      }
    case SwapScenario.database:
      final v = ramGb * 0.25;
      base = v < 1 ? 1 : (v > 8 ? 8 : v);
    case SwapScenario.redis:
      final v = ramGb * 0.125;
      base = v < 1 ? 1 : (v > 4 ? 4 : v);
    case SwapScenario.desktop:
      final v = ramGb * 0.5;
      base = v < 2 ? 2 : (v > 16 ? 16 : v);
  }
  if (hibernate && scenario != SwapScenario.k8s) {
    final hib = ramGb * 1.1;
    if (hib > base) base = hib;
  }
  return (base * 10).round() / 10;
}

int recommendSwappiness(SwapScenario s) => switch (s) {
  SwapScenario.database || SwapScenario.redis => 1,
  SwapScenario.k8s => 0,
  SwapScenario.desktop => 60,
  SwapScenario.general => 10,
};

List<String> validateSwapInput(SwapUlimitInput inp) {
  final errors = <String>[];
  if (!inp.ramGb.isFinite || inp.ramGb <= 0) {
    errors.add('errRam');
  } else if (inp.ramGb > 4096) {
    errors.add('errRamMax');
  }
  if (inp.swappiness < 0 || inp.swappiness > 100) {
    errors.add('errSwappiness');
  }
  if (!inp.customSwapGb.isFinite || inp.customSwapGb < 0) {
    errors.add('errCustomSwap');
  }
  if (!inp.currentSwapGb.isFinite || inp.currentSwapGb < 0) {
    errors.add('errCurrentSwap');
  }
  if (inp.enableSwap) {
    final path = inp.swapPath.trim();
    if (path.isEmpty) {
      errors.add('errPathEmpty');
    } else if (inp.swapKind == SwapKind.swapfile) {
      if (!RegExp(r'^/[A-Za-z0-9._/-]+$').hasMatch(path) ||
          path.endsWith('/')) {
        errors.add('errPathSwapfile');
      }
    } else if (inp.swapKind == SwapKind.partition) {
      if (!RegExp(r'^/dev/[A-Za-z0-9._/-]+$').hasMatch(path)) {
        errors.add('errPathPartition');
      }
    } else if (!RegExp(
      r'^/dev/[A-Za-z0-9._/-]+/[A-Za-z0-9._-]+$',
    ).hasMatch(path)) {
      errors.add('errPathLvm');
    }
  }
  if (inp.hibernate) {
    if (!inp.enableSwap) {
      errors.add('errHibernateSwap');
    } else {
      final planned = inp.customSwapGb > 0
          ? inp.customSwapGb
          : recommendSwapGb(inp.ramGb, inp.scenario, inp.hibernate);
      if (inp.ramGb.isFinite && planned < inp.ramGb * 1.1) {
        errors.add('errHibernateSize');
      }
    }
  }
  if (inp.concurrency <= 0) errors.add('errConcurrency');
  if (!inp.fdPerConn.isFinite || inp.fdPerConn <= 0) errors.add('errFdPerConn');
  if (!inp.fdRedundancy.isFinite ||
      inp.fdRedundancy < 0 ||
      inp.fdRedundancy > 300) {
    errors.add('errFdRedundancy');
  }
  if (inp.nprocTarget <= 0) errors.add('errNproc');
  final target = inp.limitsTarget.trim();
  if (target.isEmpty) {
    errors.add('errTargetEmpty');
  } else if (target != '*' &&
      !RegExp(r'^@?[A-Za-z_][A-Za-z0-9_.-]*$').hasMatch(target)) {
    errors.add('errTargetFormat');
  }
  return errors;
}

SwapPlan calcSwapPlan(SwapUlimitInput inp) {
  final recommended = recommendSwapGb(inp.ramGb, inp.scenario, inp.hibernate);
  final planned = inp.enableSwap
      ? (inp.customSwapGb > 0 ? inp.customSwapGb : recommended)
      : 0.0;
  final fdRaw = inp.concurrency * inp.fdPerConn;
  final fdWithRedundancy = fdRaw * (1 + inp.fdRedundancy / 100);
  final fdTotal = fdWithRedundancy + 1024;
  final nofileSoft = _ceilTier(fdTotal, kNoFileTiers);
  final nofileHard = _tierAbove(nofileSoft, kNoFileTiers);
  final nprocSoft = _ceilTier(inp.nprocTarget.toDouble(), kNprocTiers);
  final nprocHard = _tierAbove(nprocSoft, kNprocTiers);
  final fsNrOpen = 1048576 > _ceilTier(nofileHard * 2, kNoFileTiers)
      ? 1048576
      : _ceilTier(nofileHard * 2, kNoFileTiers);
  final fsFileMax = fsNrOpen > 1048576 ? fsNrOpen : 1048576;
  return SwapPlan(
    recommendedSwapGb: recommended,
    plannedSwapGb: planned,
    swapMb: (planned * 1024).round(),
    hibernateNeedGb: (inp.ramGb * 1.1 * 10).round() / 10,
    fdRaw: fdRaw,
    fdWithRedundancy: fdWithRedundancy,
    fdTotal: fdTotal,
    nofileSoft: nofileSoft,
    nofileHard: nofileHard,
    nprocSoft: nprocSoft,
    nprocHard: nprocHard,
    fsNrOpen: fsNrOpen,
    fsFileMax: fsFileMax,
    currentSwapConfigured: inp.currentSwapGb > 0,
  );
}

List<SwapRisk> checkSwapRisks(SwapUlimitInput inp, SwapPlan plan) {
  final risks = <SwapRisk>[];
  if (inp.enableSwap && inp.swappiness == 0) {
    risks.add(const SwapRisk(SwapRiskLevel.medium, 'riskSwappiness0'));
  }
  if ((inp.scenario == SwapScenario.database ||
          inp.scenario == SwapScenario.redis) &&
      inp.swappiness > 10) {
    risks.add(
      SwapRisk(SwapRiskLevel.medium, 'riskDbSwappiness', [inp.swappiness]),
    );
  }
  if ((inp.scenario == SwapScenario.database ||
          inp.scenario == SwapScenario.redis) &&
      inp.enableSwap &&
      plan.plannedSwapGb > 8) {
    risks.add(
      SwapRisk(SwapRiskLevel.low, 'riskDbSwapBig', [fmtGb(plan.plannedSwapGb)]),
    );
  }
  if (inp.scenario == SwapScenario.k8s && inp.enableSwap) {
    risks.add(const SwapRisk(SwapRiskLevel.high, 'riskK8sSwap'));
  }
  if (inp.enableSwap && inp.swapKind == SwapKind.swapfile) {
    risks.add(
      SwapRisk(SwapRiskLevel.medium, 'riskSwapfile', [inp.swapPath.trim()]),
    );
  }
  if (inp.enableSwap && inp.swapKind == SwapKind.partition) {
    risks.add(
      SwapRisk(SwapRiskLevel.high, 'riskPartition', [inp.swapPath.trim()]),
    );
  }
  if (inp.hibernate) {
    risks.add(const SwapRisk(SwapRiskLevel.medium, 'riskHibernate'));
  }
  if (plan.nofileSoft > 262144) {
    risks.add(
      SwapRisk(SwapRiskLevel.medium, 'riskNoFileHigh', [
        swapFmtInt(plan.nofileSoft),
      ]),
    );
  }
  if (inp.nprocTarget > 65536) {
    risks.add(
      SwapRisk(SwapRiskLevel.medium, 'riskNprocHigh', [
        swapFmtInt(inp.nprocTarget),
      ]),
    );
  }
  if (inp.memlockUnlimited) {
    risks.add(const SwapRisk(SwapRiskLevel.medium, 'riskMemlock'));
  }
  if (inp.customSwapGb > 0 &&
      inp.enableSwap &&
      inp.customSwapGb != plan.recommendedSwapGb) {
    risks.add(
      SwapRisk(SwapRiskLevel.low, 'riskCustomSwap', [
        fmtGb(inp.customSwapGb),
        fmtGb(plan.recommendedSwapGb),
      ]),
    );
  }
  if (plan.currentSwapConfigured &&
      plan.plannedSwapGb > 0 &&
      inp.currentSwapGb != plan.plannedSwapGb) {
    risks.add(
      SwapRisk(SwapRiskLevel.low, 'riskCurrentSwap', [
        fmtGb(inp.currentSwapGb),
        fmtGb(plan.plannedSwapGb),
      ]),
    );
  }
  return risks;
}

SwapRiskLevel overallSwapRisk(List<SwapRisk> risks) {
  if (risks.any((r) => r.level == SwapRiskLevel.high)) {
    return SwapRiskLevel.high;
  }
  if (risks.any((r) => r.level == SwapRiskLevel.medium)) {
    return SwapRiskLevel.medium;
  }
  return SwapRiskLevel.low;
}

const String _header = '# 由网工助手「Swap / ulimit 规划器」生成';

String buildSwapScript(SwapUlimitInput inp, SwapPlan plan) {
  final swappiness = inp.swappiness;
  final path = inp.swapPath.trim().isEmpty ? '/swapfile' : inp.swapPath.trim();
  if (!inp.enableSwap) {
    return [
      '#!/usr/bin/env bash',
      _header,
      '# 当前配置：禁用 Swap（Kubernetes 节点等场景建议禁用）',
      'set -euo pipefail',
      '# 1. 临时关闭全部 Swap',
      'sudo swapoff -a',
      '# 2. 注释 /etc/fstab 中的 Swap 持久化条目',
      'sudo cp -a /etc/fstab /root/fstab.bak.\$(date +%F-%H%M)',
      "sudo sed -i.bak -E 's/^([^#].*[[:space:]]swap[[:space:]].*)\$/\\# \\1/' /etc/fstab",
      '# 3. 如使用 swapfile，可按需删除（确认已不再使用）',
      '# sudo rm -f "$path"',
      '# 4. 验证',
      'swapon --show',
      'free -h',
      'grep -i swap /etc/fstab',
    ].join('\n');
  }
  final lines = <String>[
    '#!/usr/bin/env bash',
    _header,
    '# 规划 Swap 大小：${fmtGb(plan.plannedSwapGb)}（${plan.swapMb} MB）',
    'set -euo pipefail',
  ];
  if (inp.swapKind == SwapKind.swapfile) {
    lines.addAll([
      '# 0. 确认目标分区剩余空间足够（swapfile 与所在分区共享磁盘空间）',
      'df -h "\$(dirname "$path")"',
      '# 1. 创建 swapfile（fallocate 失败时自动改用 dd）',
      'sudo fallocate -l ${plan.swapMb}M "$path" || { sudo rm -f "$path"; sudo dd if=/dev/zero of="$path" bs=1M count=${plan.swapMb} status=progress; }',
      'sudo chmod 600 "$path"',
      'sudo mkswap "$path"',
      'sudo swapon "$path"',
      '# 2. 写入 /etc/fstab（已存在则不重复添加）',
      'sudo cp -a /etc/fstab /root/fstab.bak.\$(date +%F-%H%M)',
      'grep -qE "^$path[[:space:]]" /etc/fstab || echo "$path none swap sw 0 0" | sudo tee -a /etc/fstab',
    ]);
  } else if (inp.swapKind == SwapKind.partition) {
    lines.addAll([
      '# 0. 确认设备路径无误（mkswap 会覆盖分区签名，请先备份数据）',
      'lsblk "$path"',
      '# 1. 将分区格式化为 Swap 并启用',
      'sudo mkswap "$path"',
      'sudo swapon "$path"',
      '# 2. 写入 /etc/fstab（使用 UUID 持久化）',
      'sudo cp -a /etc/fstab /root/fstab.bak.\$(date +%F-%H%M)',
      'SWAP_UUID=\$(sudo blkid -s UUID -o value "$path")',
      'grep -qE "^UUID=\${SWAP_UUID}[[:space:]]" /etc/fstab || echo "UUID=\${SWAP_UUID} none swap sw 0 0" | sudo tee -a /etc/fstab',
    ]);
  } else {
    final seg = path.split('/').where((s) => s.isNotEmpty).toList();
    final vg = seg.length >= 3 ? seg[1] : 'vg0';
    final lv = seg.length >= 3 ? seg[2] : 'swap_lv';
    lines.addAll([
      '# 0. 确认卷组剩余空间足够（逻辑卷需留余量）',
      'sudo vgs',
      '# 1. 创建 Swap 逻辑卷（按需修改卷组与逻辑卷名称）',
      'sudo lvcreate -L ${plan.swapMb}M -n $lv $vg',
      'sudo mkswap "$path"',
      'sudo swapon "$path"',
      '# 2. 写入 /etc/fstab（已存在则不重复添加）',
      'sudo cp -a /etc/fstab /root/fstab.bak.\$(date +%F-%H%M)',
      'grep -qE "^$path[[:space:]]" /etc/fstab || echo "$path none swap sw 0 0" | sudo tee -a /etc/fstab',
    ]);
  }
  lines.addAll([
    '# 3. 调整 swappiness（持久化配置见 sysctl 标签页）',
    'sudo sysctl -w vm.swappiness=$swappiness',
    '# 4. 验证',
    'swapon --show',
    'free -h',
    'cat /proc/swaps',
    'grep -i swap /etc/fstab',
  ]);
  return lines.join('\n');
}

String buildSwapSysctl(SwapUlimitInput inp, SwapPlan plan) => [
  _header,
  '# 保存为 /etc/sysctl.d/99-swap-ulimit.conf，执行 sudo sysctl --system 生效',
  'vm.swappiness = ${inp.swappiness}',
  'fs.nr_open = ${plan.fsNrOpen}',
  'fs.file-max = ${plan.fsFileMax}',
].join('\n');

String buildSwapLimits(SwapUlimitInput inp, SwapPlan plan) {
  final target = inp.limitsTarget.trim().isEmpty
      ? '*'
      : inp.limitsTarget.trim();
  final lines = <String>[
    _header,
    '# 保存为 /etc/security/limits.d/99-limits.conf（仅影响 PAM 登录会话，systemd 服务需用 systemd 限制）',
    '$target soft nofile ${plan.nofileSoft}',
    '$target hard nofile ${plan.nofileHard}',
    '$target soft nproc ${plan.nprocSoft}',
    '$target hard nproc ${plan.nprocHard}',
  ];
  if (inp.memlockUnlimited) {
    lines.add('$target soft memlock unlimited');
    lines.add('$target hard memlock unlimited');
  }
  return lines.join('\n');
}

String buildSwapSystemd(SwapUlimitInput inp, SwapPlan plan) {
  final target = inp.limitsTarget.trim().isEmpty
      ? '*'
      : inp.limitsTarget.trim();
  final lines = <String>[
    _header,
    '# 1) 全局默认限制：保存为 /etc/systemd/system.conf.d/99-limits.conf',
    '[Manager]',
    'DefaultLimitNOFILE=${plan.nofileHard}',
    'DefaultLimitNPROC=${plan.nprocHard}',
  ];
  if (inp.memlockUnlimited) lines.add('DefaultLimitMEMLOCK=infinity');
  lines.addAll([
    '',
    '# 2) 服务级 drop-in：/etc/systemd/system/<unit>.service.d/limits.conf',
    '#    systemd 服务不受 limits.conf 约束，需通过 drop-in 或 DefaultLimit* 设置',
    '[Service]',
    'LimitNOFILE=${plan.nofileHard}',
    'LimitNPROC=${plan.nprocHard}',
    '# TasksMax 可按需调整（接近 nproc 目标）',
    '# TasksMax=${plan.nprocHard}',
    '# 生效对象: $target（drop-in 对该服务生效，与 limits.conf 目标无关）',
  ]);
  return lines.join('\n');
}

String buildSwapDeploySteps(SwapUlimitInput inp, SwapPlan plan) => [
  '# 1. 备份现有配置（fstab / sysctl.d / limits.d / systemd）',
  'sudo cp -a /etc/fstab /root/fstab.bak.\$(date +%F-%H%M)',
  'sudo tar czf /root/swap-ulimit-backup-\$(date +%F-%H%M).tgz /etc/fstab /etc/sysctl.d /etc/security/limits.d /etc/systemd/system.conf.d 2>/dev/null || true',
  '# 2. 按各标签页内容写入对应文件后，先校验再应用',
  '#    /etc/sysctl.d/99-swap-ulimit.conf -> vm.swappiness=${inp.swappiness} 等',
  'sudo sysctl --system',
  '# 3. 使 systemd 全局配置生效，并重启相关服务',
  'sudo systemctl daemon-reexec',
  'sudo systemctl daemon-reload',
  'sudo systemctl restart <your-service>',
  '# 4. 验证',
  'sysctl vm.swappiness fs.file-max fs.nr_open',
  'ulimit -Sn; ulimit -Hn; ulimit -Su; ulimit -Hu',
  'swapon --show && free -h',
  '# 5. 回滚（将备份的时间戳替换为实际文件名）',
  '# sudo cp -a /root/fstab.bak.<时间戳> /etc/fstab && sudo sysctl --system && sudo systemctl daemon-reexec',
].join('\n');
