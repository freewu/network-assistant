/// K8s 节点与 Pod 资源规划：按节点规格、预留与 Pod Requests/Limits
/// 估算可调度 Pod、所需节点与利用率。
library;

enum K8sQos { guaranteed, burstable, bestEffort }

extension K8sQosLabel on K8sQos {
  String get label => switch (this) {
    K8sQos.guaranteed => 'Guaranteed',
    K8sQos.burstable => 'Burstable',
    K8sQos.bestEffort => 'BestEffort',
  };
}

enum K8sBottleneck { cpu, mem, maxPods }

enum RiskLevel { high, medium, low }

class K8sInput {
  const K8sInput({
    this.nodes = 3,
    this.nodeCpu = 16,
    this.nodeMem = 64,
    this.maxPods = 110,
    this.cpuReservePct = 10,
    this.memReservePct = 20,
    this.dsCpu = 0.5,
    this.dsMem = 1,
    this.reqCpu = 0.5,
    this.reqMem = 1,
    this.limCpu = 1,
    this.limMem = 2,
    this.targetPods = 30,
    this.redundancy = 1,
  });

  final double nodes;
  final double nodeCpu;
  final double nodeMem;
  final double maxPods;
  final double cpuReservePct;
  final double memReservePct;
  final double dsCpu;
  final double dsMem;
  final double reqCpu;
  final double reqMem;
  final double limCpu;
  final double limMem;
  final double targetPods;
  final double redundancy;

  K8sInput copyWith({
    double? nodes,
    double? nodeCpu,
    double? nodeMem,
    double? maxPods,
    double? cpuReservePct,
    double? memReservePct,
    double? dsCpu,
    double? dsMem,
    double? reqCpu,
    double? reqMem,
    double? limCpu,
    double? limMem,
    double? targetPods,
    double? redundancy,
  }) => K8sInput(
    nodes: nodes ?? this.nodes,
    nodeCpu: nodeCpu ?? this.nodeCpu,
    nodeMem: nodeMem ?? this.nodeMem,
    maxPods: maxPods ?? this.maxPods,
    cpuReservePct: cpuReservePct ?? this.cpuReservePct,
    memReservePct: memReservePct ?? this.memReservePct,
    dsCpu: dsCpu ?? this.dsCpu,
    dsMem: dsMem ?? this.dsMem,
    reqCpu: reqCpu ?? this.reqCpu,
    reqMem: reqMem ?? this.reqMem,
    limCpu: limCpu ?? this.limCpu,
    limMem: limMem ?? this.limMem,
    targetPods: targetPods ?? this.targetPods,
    redundancy: redundancy ?? this.redundancy,
  );
}

const K8sInput kDefaultK8sInput = K8sInput();

class K8sPreset {
  const K8sPreset({
    required this.key,
    required this.labelKey,
    required this.descKey,
    required this.input,
  });

  final String key;
  final String labelKey;
  final String descKey;
  final K8sInput input;
}

final List<K8sPreset> kK8sPresets = [
  K8sPreset(
    key: 'general',
    labelKey: 'presetGeneral',
    descKey: 'presetGeneralDesc',
    input: kDefaultK8sInput,
  ),
  K8sPreset(
    key: 'prod',
    labelKey: 'presetProd',
    descKey: 'presetProdDesc',
    input: kDefaultK8sInput.copyWith(
      nodes: 6,
      nodeCpu: 32,
      nodeMem: 128,
      reqCpu: 1,
      reqMem: 2,
      limCpu: 2,
      limMem: 4,
      targetPods: 60,
      redundancy: 2,
    ),
  ),
  K8sPreset(
    key: 'compute',
    labelKey: 'presetCompute',
    descKey: 'presetComputeDesc',
    input: kDefaultK8sInput.copyWith(
      nodes: 8,
      nodeCpu: 64,
      nodeMem: 256,
      reqCpu: 2,
      reqMem: 4,
      limCpu: 4,
      limMem: 8,
      targetPods: 48,
      redundancy: 2,
    ),
  ),
  K8sPreset(
    key: 'micro',
    labelKey: 'presetMicro',
    descKey: 'presetMicroDesc',
    input: kDefaultK8sInput.copyWith(
      nodes: 3,
      nodeCpu: 8,
      nodeMem: 32,
      reqCpu: 0.25,
      reqMem: 0.5,
      limCpu: 0.5,
      limMem: 1,
      targetPods: 50,
      redundancy: 1,
    ),
  ),
];

double roundTo(double value, [int digits = 2]) {
  final f = _pow10(digits);
  return (value * f).round() / f;
}

double _pow10(int n) {
  var r = 1.0;
  for (var i = 0; i < n; i++) {
    r *= 10;
  }
  return r;
}

class K8sResult {
  const K8sResult({
    required this.usableCpuPerNode,
    required this.usableMemPerNode,
    required this.podsByCpu,
    required this.podsByMem,
    required this.podsPerNode,
    required this.bottleneck,
    required this.capacity,
    required this.minNodes,
    required this.recommendedNodes,
    required this.totalReqCpu,
    required this.totalReqMem,
    required this.totalLimCpu,
    required this.totalLimMem,
    required this.cpuOversell,
    required this.memOversell,
    required this.qos,
    required this.clusterCpu,
    required this.clusterMem,
    required this.cpuUtilPct,
    required this.memUtilPct,
    required this.slotUtilPct,
  });

  final double usableCpuPerNode;
  final double usableMemPerNode;
  final int podsByCpu;
  final int podsByMem;
  final int podsPerNode;
  final K8sBottleneck bottleneck;
  final double capacity;
  final double minNodes;
  final double recommendedNodes;
  final double totalReqCpu;
  final double totalReqMem;
  final double totalLimCpu;
  final double totalLimMem;
  final double cpuOversell;
  final double memOversell;
  final K8sQos qos;
  final double clusterCpu;
  final double clusterMem;
  final double cpuUtilPct;
  final double memUtilPct;
  final double slotUtilPct;
}

class K8sRisk {
  const K8sRisk(this.level, this.key);

  final RiskLevel level;
  final String key;
}

List<String> validateK8s(K8sInput inp) {
  final errors = <String>[];
  if (!(inp.nodes >= 1)) errors.add('errNodes');
  if (!(inp.nodeCpu > 0)) errors.add('errNodeCpu');
  if (!(inp.nodeMem > 0)) errors.add('errNodeMem');
  if (!(inp.maxPods >= 1)) errors.add('errMaxPods');
  if (inp.cpuReservePct < 0 || inp.cpuReservePct >= 100) {
    errors.add('errCpuReserve');
  }
  if (inp.memReservePct < 0 || inp.memReservePct >= 100) {
    errors.add('errMemReserve');
  }
  if (inp.dsCpu < 0) errors.add('errDsCpu');
  if (inp.dsMem < 0) errors.add('errDsMem');
  if (!(inp.reqCpu > 0)) errors.add('errReqCpu');
  if (!(inp.reqMem > 0)) errors.add('errReqMem');
  if (inp.limCpu < 0) errors.add('errLimCpu');
  if (inp.limMem < 0) errors.add('errLimMem');
  if (inp.limCpu > 0 && inp.limCpu < inp.reqCpu) errors.add('errLimCpuLt');
  if (inp.limMem > 0 && inp.limMem < inp.reqMem) errors.add('errLimMemLt');
  if (!(inp.targetPods >= 1)) errors.add('errTargetPods');
  if (inp.redundancy < 0) errors.add('errRedundancy');
  final usableCpu =
      inp.nodeCpu - inp.nodeCpu * inp.cpuReservePct / 100 - inp.dsCpu;
  final usableMem =
      inp.nodeMem - inp.nodeMem * inp.memReservePct / 100 - inp.dsMem;
  if (inp.nodeCpu > 0 && inp.nodeMem > 0) {
    if (usableCpu <= 0) errors.add('errCpuExhausted');
    if (usableMem <= 0) errors.add('errMemExhausted');
    if (usableCpu > 0 && usableMem > 0 && inp.reqCpu > 0 && inp.reqMem > 0) {
      if ((usableCpu / inp.reqCpu).floor() < 1 ||
          (usableMem / inp.reqMem).floor() < 1) {
        errors.add('errTooSmall');
      }
    }
  }
  return errors;
}

K8sResult calcK8s(K8sInput inp) {
  final usableCpuPerNode = _max0(
    inp.nodeCpu * (1 - inp.cpuReservePct / 100) - inp.dsCpu,
  );
  final usableMemPerNode = _max0(
    inp.nodeMem * (1 - inp.memReservePct / 100) - inp.dsMem,
  );
  final podsByCpu = inp.reqCpu > 0
      ? (usableCpuPerNode / inp.reqCpu).floor()
      : 0;
  final podsByMem = inp.reqMem > 0
      ? (usableMemPerNode / inp.reqMem).floor()
      : 0;
  final maxPods = inp.maxPods.floor();
  final rawMin = podsByCpu < podsByMem ? podsByCpu : podsByMem;
  final podsPerNode = _max0Int(rawMin < maxPods ? rawMin : maxPods);
  var bottleneck = K8sBottleneck.maxPods;
  if (podsPerNode == rawMin && rawMin < maxPods) {
    bottleneck = podsByCpu <= podsByMem ? K8sBottleneck.cpu : K8sBottleneck.mem;
  } else if (rawMin == maxPods) {
    bottleneck = podsByCpu <= podsByMem ? K8sBottleneck.cpu : K8sBottleneck.mem;
  }
  final capacity = podsPerNode * inp.nodes;
  final minNodes = podsPerNode > 0
      ? (inp.targetPods / podsPerNode).ceilToDouble()
      : 0.0;
  final recommendedNodes = _maxDouble(minNodes + inp.redundancy, minNodes);
  final totalReqCpu = inp.reqCpu * inp.targetPods;
  final totalReqMem = inp.reqMem * inp.targetPods;
  final totalLimCpu = inp.limCpu * inp.targetPods;
  final totalLimMem = inp.limMem * inp.targetPods;
  final cpuOversell = inp.reqCpu > 0 && inp.limCpu > 0
      ? inp.limCpu / inp.reqCpu
      : 0.0;
  final memOversell = inp.reqMem > 0 && inp.limMem > 0
      ? inp.limMem / inp.reqMem
      : 0.0;
  var qos = K8sQos.burstable;
  if (inp.reqCpu > 0 &&
      inp.reqMem > 0 &&
      inp.limCpu > 0 &&
      inp.limMem > 0 &&
      inp.reqCpu == inp.limCpu &&
      inp.reqMem == inp.limMem) {
    qos = K8sQos.guaranteed;
  } else if (inp.reqCpu == 0 &&
      inp.reqMem == 0 &&
      inp.limCpu == 0 &&
      inp.limMem == 0) {
    qos = K8sQos.bestEffort;
  }
  final clusterCpu = usableCpuPerNode * inp.nodes;
  final clusterMem = usableMemPerNode * inp.nodes;
  final cpuUtilPct = clusterCpu > 0 ? totalReqCpu / clusterCpu * 100 : 0.0;
  final memUtilPct = clusterMem > 0 ? totalReqMem / clusterMem * 100 : 0.0;
  final slotUtilPct = capacity > 0 ? inp.targetPods / capacity * 100 : 0.0;
  return K8sResult(
    usableCpuPerNode: usableCpuPerNode,
    usableMemPerNode: usableMemPerNode,
    podsByCpu: podsByCpu,
    podsByMem: podsByMem,
    podsPerNode: podsPerNode,
    bottleneck: bottleneck,
    capacity: capacity,
    minNodes: minNodes,
    recommendedNodes: recommendedNodes,
    totalReqCpu: totalReqCpu,
    totalReqMem: totalReqMem,
    totalLimCpu: totalLimCpu,
    totalLimMem: totalLimMem,
    cpuOversell: cpuOversell,
    memOversell: memOversell,
    qos: qos,
    clusterCpu: clusterCpu,
    clusterMem: clusterMem,
    cpuUtilPct: cpuUtilPct,
    memUtilPct: memUtilPct,
    slotUtilPct: slotUtilPct,
  );
}

double _max0(double v) => v > 0 ? v : 0;
int _max0Int(int v) => v > 0 ? v : 0;
double _maxDouble(double a, double b) => a > b ? a : b;

/// CPU 核数转 Kubernetes quantity（500m / 1 / 1500m）。
String cpuQuantity(double cores) {
  if (!cores.isFinite || cores <= 0) return '0';
  if (cores == cores.roundToDouble()) return cores.toInt().toString();
  final milli = (cores * 1000).round();
  if ((milli / 1000 - cores).abs() < 1e-9) return '${milli}m';
  return '${milli}m';
}

/// 内存 GiB 转 quantity。
String memQuantity(double gib) {
  if (!gib.isFinite || gib <= 0) return '0Gi';
  final rounded = roundTo(gib, 3);
  return '${_trimNum(rounded)}Gi';
}

String _trimNum(double v) {
  if (v == v.roundToDouble()) return v.toInt().toString();
  var s = v.toString();
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '');
    s = s.replaceFirst(RegExp(r'\.$'), '');
  }
  return s;
}

String buildDeploymentYaml(K8sInput inp, K8sQos qos) {
  final lines = <String>[];
  lines.add('apiVersion: apps/v1');
  lines.add('kind: Deployment');
  lines.add('metadata:');
  lines.add('  name: app');
  lines.add('spec:');
  lines.add('  replicas: ${_trimNum(inp.targetPods)}');
  lines.add('  selector:');
  lines.add('    matchLabels:');
  lines.add('      app: app');
  lines.add('  template:');
  lines.add('    metadata:');
  lines.add('      labels:');
  lines.add('        app: app');
  lines.add('    spec:');
  lines.add('      containers:');
  lines.add('        - name: app');
  lines.add('          image: your-image:latest');
  lines.add('          resources:');
  lines.add('            requests:');
  lines.add('              cpu: "${cpuQuantity(inp.reqCpu)}"');
  lines.add('              memory: "${memQuantity(inp.reqMem)}"');
  lines.add('            limits:');
  if (inp.limCpu > 0) {
    lines.add('              cpu: "${cpuQuantity(inp.limCpu)}"');
  }
  if (inp.limMem > 0) {
    lines.add('              memory: "${memQuantity(inp.limMem)}"');
  }
  if (inp.limCpu <= 0 && inp.limMem <= 0) lines.add('              {}');
  lines.add('          # QoS: ${qos.label}');
  return lines.join('\n');
}

List<K8sRisk> checkK8sRisks(K8sInput inp, K8sResult r) {
  final risks = <K8sRisk>[];
  if (r.memOversell > 1.2) {
    risks.add(
      K8sRisk(
        r.memOversell > 2 ? RiskLevel.high : RiskLevel.medium,
        'riskMemOversell',
      ),
    );
  }
  if (r.cpuOversell > 4) {
    risks.add(const K8sRisk(RiskLevel.medium, 'riskCpuOversell'));
  }
  if (inp.maxPods > 64) {
    risks.add(const K8sRisk(RiskLevel.medium, 'riskMaxPods'));
  }
  if (inp.targetPods > r.capacity) {
    risks.add(const K8sRisk(RiskLevel.high, 'riskCapacity'));
  }
  if (inp.nodes < r.minNodes) {
    risks.add(const K8sRisk(RiskLevel.high, 'riskNodes'));
  }
  if (inp.redundancy == 0) {
    risks.add(const K8sRisk(RiskLevel.low, 'riskNoRedundancy'));
  }
  if (r.qos == K8sQos.burstable) {
    risks.add(const K8sRisk(RiskLevel.low, 'riskBurstable'));
  }
  if (inp.limCpu <= 0 || inp.limMem <= 0) {
    risks.add(const K8sRisk(RiskLevel.medium, 'riskNoLimits'));
  }
  return risks;
}

RiskLevel overallK8sRisk(List<K8sRisk> risks) {
  if (risks.any((r) => r.level == RiskLevel.high)) return RiskLevel.high;
  if (risks.any((r) => r.level == RiskLevel.medium)) return RiskLevel.medium;
  return RiskLevel.low;
}
