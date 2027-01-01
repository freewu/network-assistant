/// 服务器并发与带宽估算：按日均 PV、峰值系数、响应时间/大小与 Keep-Alive
/// 参数估算 QPS、并发连接、带宽与服务器台数，并生成配置建议与压测命令。
library;

enum CapacityBottleneck { connections, bandwidth, balanced }

enum CapacityRiskLevel { high, medium, low }

class CapacityInput {
  const CapacityInput({
    this.dailyPv = 1000000,
    this.peakFactor = 3,
    this.responseTimeMs = 200,
    this.responseSizeKb = 100,
    this.requestBodyKb = 2,
    this.keepAlive = true,
    this.keepAliveTimeoutSec = 5,
    this.requestsPerConnection = 10,
    this.safetyMarginPct = 30,
    this.instanceMaxConnections = 2000,
    this.nicBandwidthMbps = 1000,
    this.targetUtilizationPct = 70,
    this.cpuCores = 8,
    this.highAvailability = true,
  });

  final double dailyPv;
  final double peakFactor;
  final double responseTimeMs;
  final double responseSizeKb;
  final double requestBodyKb;
  final bool keepAlive;
  final double keepAliveTimeoutSec;
  final double requestsPerConnection;
  final double safetyMarginPct;
  final double instanceMaxConnections;
  final double nicBandwidthMbps;
  final double targetUtilizationPct;
  final double cpuCores;
  final bool highAvailability;

  CapacityInput copyWith({
    double? dailyPv,
    double? peakFactor,
    double? responseTimeMs,
    double? responseSizeKb,
    double? requestBodyKb,
    bool? keepAlive,
    double? keepAliveTimeoutSec,
    double? requestsPerConnection,
    double? safetyMarginPct,
    double? instanceMaxConnections,
    double? nicBandwidthMbps,
    double? targetUtilizationPct,
    double? cpuCores,
    bool? highAvailability,
  }) => CapacityInput(
    dailyPv: dailyPv ?? this.dailyPv,
    peakFactor: peakFactor ?? this.peakFactor,
    responseTimeMs: responseTimeMs ?? this.responseTimeMs,
    responseSizeKb: responseSizeKb ?? this.responseSizeKb,
    requestBodyKb: requestBodyKb ?? this.requestBodyKb,
    keepAlive: keepAlive ?? this.keepAlive,
    keepAliveTimeoutSec: keepAliveTimeoutSec ?? this.keepAliveTimeoutSec,
    requestsPerConnection: requestsPerConnection ?? this.requestsPerConnection,
    safetyMarginPct: safetyMarginPct ?? this.safetyMarginPct,
    instanceMaxConnections:
        instanceMaxConnections ?? this.instanceMaxConnections,
    nicBandwidthMbps: nicBandwidthMbps ?? this.nicBandwidthMbps,
    targetUtilizationPct: targetUtilizationPct ?? this.targetUtilizationPct,
    cpuCores: cpuCores ?? this.cpuCores,
    highAvailability: highAvailability ?? this.highAvailability,
  );
}

const CapacityInput kDefaultCapacityInput = CapacityInput();

class CapacityResult {
  const CapacityResult({
    required this.avgQps,
    required this.peakQps,
    required this.activeConcurrency,
    required this.idleConnections,
    required this.totalConnections,
    required this.plannedConnections,
    required this.outboundMbps,
    required this.inboundMbps,
    required this.totalMbps,
    required this.plannedMbps,
    required this.effectiveBandwidthMbps,
    required this.connServers,
    required this.bwServers,
    required this.minServers,
    required this.servers,
    required this.bottleneck,
    required this.perServerConnections,
    required this.perServerPeakQps,
    required this.perServerMbps,
    required this.perServerActive,
    required this.maxQpsPerInstance,
    required this.connUtilPct,
    required this.bwUtilPct,
    required this.dailyOutGb,
    required this.dailyInGb,
    required this.dailyTotalGb,
    required this.monthlyOutTb,
    required this.monthlyInTb,
    required this.monthlyTotalTb,
  });

  final double avgQps;
  final double peakQps;
  final double activeConcurrency;
  final double idleConnections;
  final double totalConnections;
  final double plannedConnections;
  final double outboundMbps;
  final double inboundMbps;
  final double totalMbps;
  final double plannedMbps;
  final double effectiveBandwidthMbps;
  final int connServers;
  final int bwServers;
  final int minServers;
  final int servers;
  final CapacityBottleneck bottleneck;
  final double perServerConnections;
  final double perServerPeakQps;
  final double perServerMbps;
  final double perServerActive;
  final double maxQpsPerInstance;
  final double connUtilPct;
  final double bwUtilPct;
  final double dailyOutGb;
  final double dailyInGb;
  final double dailyTotalGb;
  final double monthlyOutTb;
  final double monthlyInTb;
  final double monthlyTotalTb;
}

class CapacityRisk {
  const CapacityRisk(this.level, this.key, [this.args = const <Object?>[]]);

  final CapacityRiskLevel level;
  final String key;
  final List<Object?> args;
}

class CapacityPreset {
  const CapacityPreset({
    required this.key,
    required this.labelKey,
    required this.descKey,
    required this.patch,
  });

  final String key;
  final String labelKey;
  final String descKey;
  final CapacityInput patch;
}

const List<CapacityPreset> kCapacityPresets = <CapacityPreset>[
  CapacityPreset(
    key: 'web',
    labelKey: 'presetWeb',
    descKey: 'presetWebDesc',
    patch: kDefaultCapacityInput,
  ),
  CapacityPreset(
    key: 'seckill',
    labelKey: 'presetSeckill',
    descKey: 'presetSeckillDesc',
    patch: CapacityInput(
      dailyPv: 50000000,
      peakFactor: 10,
      responseTimeMs: 300,
      responseSizeKb: 120,
      requestBodyKb: 8,
      keepAliveTimeoutSec: 10,
      requestsPerConnection: 20,
      safetyMarginPct: 50,
      instanceMaxConnections: 10000,
      nicBandwidthMbps: 10000,
      targetUtilizationPct: 60,
      cpuCores: 16,
    ),
  ),
  CapacityPreset(
    key: 'api',
    labelKey: 'presetApi',
    descKey: 'presetApiDesc',
    patch: CapacityInput(
      dailyPv: 100000000,
      peakFactor: 4,
      responseTimeMs: 50,
      responseSizeKb: 4,
      requestBodyKb: 1,
      keepAliveTimeoutSec: 10,
      requestsPerConnection: 50,
      safetyMarginPct: 30,
      instanceMaxConnections: 5000,
      nicBandwidthMbps: 10000,
      targetUtilizationPct: 60,
      cpuCores: 8,
    ),
  ),
  CapacityPreset(
    key: 'video',
    labelKey: 'presetVideo',
    descKey: 'presetVideoDesc',
    patch: CapacityInput(
      dailyPv: 10000000,
      peakFactor: 3,
      responseTimeMs: 800,
      responseSizeKb: 5120,
      requestBodyKb: 1,
      keepAlive: false,
      keepAliveTimeoutSec: 5,
      requestsPerConnection: 2,
      safetyMarginPct: 40,
      instanceMaxConnections: 5000,
      nicBandwidthMbps: 10000,
      targetUtilizationPct: 70,
      cpuCores: 8,
    ),
  ),
  CapacityPreset(
    key: 'internal',
    labelKey: 'presetInternal',
    descKey: 'presetInternalDesc',
    patch: CapacityInput(
      dailyPv: 100000,
      peakFactor: 2,
      responseTimeMs: 150,
      responseSizeKb: 50,
      requestBodyKb: 2,
      keepAliveTimeoutSec: 5,
      requestsPerConnection: 10,
      safetyMarginPct: 30,
      instanceMaxConnections: 1000,
      nicBandwidthMbps: 1000,
      targetUtilizationPct: 70,
      cpuCores: 4,
    ),
  ),
];

/// 保留 digits 位小数并去掉多余的 0。
String capFmtNum(double v, {int digits = 1}) {
  if (!v.isFinite) return '0';
  var s = v.toStringAsFixed(digits);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  return s.isEmpty || s == '-' ? '0' : s;
}

/// 整数千分位。
String capFmtInt(double v) {
  if (!v.isFinite) return '0';
  final n = v.round();
  final s = n.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return n < 0 ? '-$buf' : buf.toString();
}

List<String> validateCapacity(CapacityInput inp) {
  final errors = <String>[];
  if (!inp.dailyPv.isFinite || inp.dailyPv <= 0) errors.add('errDailyPv');
  if (!inp.peakFactor.isFinite || inp.peakFactor < 1) errors.add('errPeak');
  if (!inp.responseTimeMs.isFinite || inp.responseTimeMs <= 0) {
    errors.add('errRespTime');
  }
  if (!inp.responseSizeKb.isFinite || inp.responseSizeKb <= 0) {
    errors.add('errRespSize');
  }
  if (!inp.requestBodyKb.isFinite || inp.requestBodyKb < 0) {
    errors.add('errReqBody');
  }
  if (!inp.safetyMarginPct.isFinite ||
      inp.safetyMarginPct < 0 ||
      inp.safetyMarginPct > 90) {
    errors.add('errMargin');
  }
  if (!inp.instanceMaxConnections.isFinite || inp.instanceMaxConnections <= 0) {
    errors.add('errMaxConn');
  }
  if (!inp.nicBandwidthMbps.isFinite || inp.nicBandwidthMbps <= 0) {
    errors.add('errNic');
  }
  if (!inp.targetUtilizationPct.isFinite ||
      inp.targetUtilizationPct <= 0 ||
      inp.targetUtilizationPct > 100) {
    errors.add('errUtil');
  }
  if (!inp.cpuCores.isFinite ||
      inp.cpuCores < 1 ||
      inp.cpuCores != inp.cpuCores.roundToDouble()) {
    errors.add('errCpu');
  }
  if (inp.keepAlive) {
    if (!inp.keepAliveTimeoutSec.isFinite || inp.keepAliveTimeoutSec <= 0) {
      errors.add('errKeepAlive');
    }
    if (!inp.requestsPerConnection.isFinite || inp.requestsPerConnection < 1) {
      errors.add('errReqPerConn');
    }
  }
  return errors;
}

double _safeDiv(double a, double b) => b == 0 || !b.isFinite ? 0 : a / b;

CapacityResult calculateCapacity(CapacityInput inp) {
  final avgQps = inp.dailyPv / 86400;
  final peakQps = avgQps * inp.peakFactor;
  final responseSec = inp.responseTimeMs / 1000;
  final activeConcurrency = peakQps * responseSec;
  final idleConnections = inp.keepAlive
      ? (peakQps /
                (inp.requestsPerConnection < 1
                    ? 1
                    : inp.requestsPerConnection)) *
            inp.keepAliveTimeoutSec
      : 0.0;
  final totalConnections = activeConcurrency + idleConnections;
  final margin = 1 + inp.safetyMarginPct / 100;
  final plannedConnections = totalConnections * margin;
  final outboundMbps = peakQps * inp.responseSizeKb * 1024 * 8 / 1e6;
  final inboundMbps = peakQps * inp.requestBodyKb * 1024 * 8 / 1e6;
  final totalMbps = outboundMbps + inboundMbps;
  final plannedMbps = totalMbps * margin;
  final effectiveBandwidthMbps =
      inp.nicBandwidthMbps * inp.targetUtilizationPct / 100;
  final connServers = _ceilAtLeast1(
    plannedConnections /
        (inp.instanceMaxConnections < 1 ? 1 : inp.instanceMaxConnections),
  );
  final bwServers = _ceilAtLeast1(
    plannedMbps / (effectiveBandwidthMbps < 1 ? 1 : effectiveBandwidthMbps),
  );
  final minServers = connServers > bwServers ? connServers : bwServers;
  final servers = inp.highAvailability && minServers < 2 ? 2 : minServers;
  final bottleneck = connServers > bwServers
      ? CapacityBottleneck.connections
      : bwServers > connServers
      ? CapacityBottleneck.bandwidth
      : CapacityBottleneck.balanced;
  final perServerConnections = _safeDiv(
    plannedConnections.toDouble(),
    servers.toDouble(),
  );
  final perServerPeakQps = _safeDiv(peakQps, servers.toDouble());
  final perServerMbps = _safeDiv(plannedMbps, servers.toDouble());
  final perServerActive = _safeDiv(activeConcurrency, servers.toDouble());
  final maxQpsPerInstance =
      inp.instanceMaxConnections / (responseSec < 0.001 ? 0.001 : responseSec);
  final connUtilPct =
      _safeDiv(
        perServerConnections,
        inp.instanceMaxConnections < 1 ? 1 : inp.instanceMaxConnections,
      ) *
      100;
  final bwUtilPct =
      _safeDiv(
        perServerMbps,
        inp.nicBandwidthMbps < 1 ? 1 : inp.nicBandwidthMbps,
      ) *
      100;
  final dailyOutGb = inp.dailyPv * inp.responseSizeKb * 1024 / 1e9;
  final dailyInGb = inp.dailyPv * inp.requestBodyKb * 1024 / 1e9;
  final dailyTotalGb = dailyOutGb + dailyInGb;
  return CapacityResult(
    avgQps: avgQps,
    peakQps: peakQps,
    activeConcurrency: activeConcurrency,
    idleConnections: idleConnections,
    totalConnections: totalConnections,
    plannedConnections: plannedConnections,
    outboundMbps: outboundMbps,
    inboundMbps: inboundMbps,
    totalMbps: totalMbps,
    plannedMbps: plannedMbps,
    effectiveBandwidthMbps: effectiveBandwidthMbps,
    connServers: connServers,
    bwServers: bwServers,
    minServers: minServers,
    servers: servers,
    bottleneck: bottleneck,
    perServerConnections: perServerConnections,
    perServerPeakQps: perServerPeakQps,
    perServerMbps: perServerMbps,
    perServerActive: perServerActive,
    maxQpsPerInstance: maxQpsPerInstance,
    connUtilPct: connUtilPct,
    bwUtilPct: bwUtilPct,
    dailyOutGb: dailyOutGb,
    dailyInGb: dailyInGb,
    dailyTotalGb: dailyTotalGb,
    monthlyOutTb: dailyOutGb * 30 / 1000,
    monthlyInTb: dailyInGb * 30 / 1000,
    monthlyTotalTb: dailyTotalGb * 30 / 1000,
  );
}

int _ceilAtLeast1(double v) {
  if (!v.isFinite) return 1;
  final c = v.ceil();
  return c < 1 ? 1 : c;
}

double _nextPow2(double n) {
  var p = 1.0;
  while (p < n) {
    p *= 2;
  }
  return p;
}

String buildCapacityNginxConfig(CapacityInput inp, CapacityResult r) {
  final perServerConn = r.perServerConnections.ceil();
  final workerConnections = _nextPow2(perServerConn * 2.0) < 1024
      ? 1024
      : _nextPow2(perServerConn * 2.0);
  final rlimit = workerConnections * 2;
  final timeout = inp.keepAlive ? capFmtNum(inp.keepAliveTimeoutSec) : '0';
  return <String>[
    '# Nginx 并发配置建议',
    '# 单机按 ${r.servers} 台分摊：规划连接约 ${capFmtInt(perServerConn.toDouble())}，峰值 QPS 约 ${capFmtNum(r.perServerPeakQps)}，带宽约 ${capFmtNum(r.perServerMbps)} Mbps',
    '# 计算假设：单机 ${capFmtInt(inp.cpuCores)} 核，反向代理每客户端连接约占 2 个连接槽；纯静态站点可把 worker_connections 减半',
    'worker_processes auto;',
    'worker_rlimit_nofile ${rlimit.toInt()};   # 需同时确保 systemd LimitNOFILE 不小于该值',
    'events {',
    '  worker_connections ${workerConnections.toInt()};',
    '  multi_accept on;',
    '}',
    'http {',
    '  keepalive_timeout ${timeout}s;',
    '  # 建议同时开启 gzip/brotli、静态资源 CDN 与上游 keepalive，降低带宽与连接占用',
    '  # sendfile on; tcp_nopush on; tcp_nodelay on;',
    '}',
    '# 提示：worker_connections × worker_processes 应大于单机规划总连接数，并同步检查系统 ulimit -n 与 fs.file-max。',
  ].join('\n');
}

String buildCapacityTomcatConfig(CapacityInput inp, CapacityResult r) {
  var threadsMax = (r.perServerActive * 4).ceil();
  if (threadsMax < 200) threadsMax = 200;
  if (threadsMax > 2000) threadsMax = 2000;
  final minSpare = (threadsMax * 0.1).ceil() < 20
      ? 20
      : (threadsMax * 0.1).ceil();
  final maxConnections = (r.perServerConnections * 10).ceil() < 10000
      ? 10000
      : (r.perServerConnections * 10).ceil();
  final acceptCount = threadsMax < 100
      ? 100
      : (threadsMax > 1000 ? 1000 : threadsMax);
  return <String>[
    '# Spring Boot / Tomcat 并发配置建议',
    '# 单机分摊：活跃并发约 ${capFmtNum(r.perServerActive)}，规划连接约 ${capFmtInt(r.perServerConnections)}，单机 QPS 约 ${capFmtNum(r.perServerPeakQps)}',
    '# 当前按 ${r.servers} 台分摊、单机 ${capFmtInt(inp.cpuCores)} 核估算，实际线程数请以压测 P99 延迟与 CPU 使用率校准',
    'server.tomcat.threads.max=$threadsMax',
    'server.tomcat.threads.min-spare=$minSpare',
    'server.tomcat.max-connections=$maxConnections',
    'server.tomcat.accept-count=$acceptCount',
    'server.tomcat.connection-timeout=5s',
    '# 如使用连接池/下游依赖，请同时评估数据库连接池、HTTP 客户端连接池与 GC 停顿影响',
  ].join('\n');
}

String buildCapacityBenchmarkCommands(CapacityInput inp, CapacityResult r) {
  var conc = (r.perServerConnections * 4).ceil();
  if (conc < 16) conc = 16;
  if (conc > 2000) conc = 2000;
  final cores = inp.cpuCores.round();
  final threads = cores < 1 ? 1 : (cores > 8 ? 8 : cores);
  return <String>[
    '# 压测与观测命令',
    '# 峰值 QPS 约 ${capFmtNum(r.peakQps)}，单机峰值 QPS 约 ${capFmtNum(r.perServerPeakQps)}，建议先用较低并发摸底再逐步加压',
    '# 将 http://your-service.example.com 替换为实际地址',
    'wrk -t$threads -c$conc -d60s --latency http://your-service.example.com/',
    'ab -n 100000 -c $conc -k http://your-service.example.com/',
    'hey -z 60s -c $conc -q 100 http://your-service.example.com/',
    '',
    '# 服务端 TCP 连接、重传与带宽观测',
    'ss -s',
    "ss -ant | awk '{print \$1}' | sort | uniq -c",
    'nstat -az TcpExtListenOverflows TcpExtListenDrops TcpRetransSegs',
    'sar -n DEV 1 10',
    'iftop -i eth0',
  ].join('\n');
}

List<CapacityRisk> checkCapacityRisks(CapacityInput inp, CapacityResult r) {
  final risks = <CapacityRisk>[];
  if (r.idleConnections > r.activeConcurrency && r.idleConnections > 0) {
    risks.add(
      CapacityRisk(CapacityRiskLevel.medium, 'riskIdle', [
        capFmtInt(r.idleConnections),
        capFmtInt(r.activeConcurrency),
      ]),
    );
  }
  if (inp.highAvailability && r.minServers < 2) {
    risks.add(
      CapacityRisk(CapacityRiskLevel.low, 'riskHaRedundant', [r.minServers]),
    );
  }
  if (!inp.highAvailability && r.minServers < 2) {
    risks.add(CapacityRisk(CapacityRiskLevel.medium, 'riskNoHa'));
  }
  if (inp.safetyMarginPct < 20) {
    risks.add(
      CapacityRisk(CapacityRiskLevel.medium, 'riskMargin', [
        capFmtNum(inp.safetyMarginPct),
      ]),
    );
  }
  if (inp.targetUtilizationPct > 80) {
    risks.add(
      CapacityRisk(CapacityRiskLevel.medium, 'riskUtil', [
        capFmtNum(inp.targetUtilizationPct),
      ]),
    );
  }
  if (inp.responseTimeMs > 1000) {
    risks.add(
      CapacityRisk(CapacityRiskLevel.medium, 'riskSlow', [
        capFmtNum(inp.responseTimeMs, digits: 0),
      ]),
    );
  }
  if (inp.responseSizeKb >= 1024) {
    risks.add(
      CapacityRisk(CapacityRiskLevel.medium, 'riskLargeResp', [
        capFmtNum(inp.responseSizeKb, digits: 0),
      ]),
    );
  }
  if (inp.peakFactor >= 8) {
    risks.add(
      CapacityRisk(CapacityRiskLevel.medium, 'riskPeak', [
        capFmtNum(inp.peakFactor),
      ]),
    );
  }
  if (r.connUtilPct > 60) {
    risks.add(
      CapacityRisk(CapacityRiskLevel.medium, 'riskConnUtil', [
        capFmtNum(r.connUtilPct),
      ]),
    );
  }
  if (r.bottleneck == CapacityBottleneck.connections) {
    risks.add(CapacityRisk(CapacityRiskLevel.low, 'riskBottleneckConn'));
  }
  if (r.bottleneck == CapacityBottleneck.bandwidth) {
    risks.add(CapacityRisk(CapacityRiskLevel.low, 'riskBottleneckBw'));
  }
  if (!inp.keepAlive) {
    risks.add(CapacityRisk(CapacityRiskLevel.low, 'riskNoKeepAlive'));
  }
  return risks;
}

String capacityBottleneckKey(CapacityBottleneck b) => switch (b) {
  CapacityBottleneck.balanced => 'balanced',
  CapacityBottleneck.connections => 'bottleneckConn',
  CapacityBottleneck.bandwidth => 'bottleneckBw',
};

String buildCapacitySummary(
  CapacityInput inp,
  CapacityResult r,
  String bottleneckText,
) {
  return <String>[
    '服务器并发与带宽估算结果',
    '日均 PV：${capFmtInt(inp.dailyPv)}',
    '平均 QPS：${capFmtNum(r.avgQps, digits: 2)}',
    '峰值 QPS：${capFmtNum(r.peakQps, digits: 2)}',
    '活跃请求并发：${capFmtNum(r.activeConcurrency, digits: 2)}',
    'Keep-Alive 空闲连接：${capFmtNum(r.idleConnections, digits: 2)}（峰值总连接 ${capFmtNum(r.totalConnections, digits: 2)}）',
    '峰值带宽（双向）：${capFmtNum(r.totalMbps, digits: 2)} Mbps（出 ${capFmtNum(r.outboundMbps)} / 入 ${capFmtNum(r.inboundMbps)}）',
    '推荐服务器台数：${r.servers} 台（计算最少 ${r.minServers} 台，瓶颈：$bottleneckText）',
    '单机分摊：连接 ${capFmtNum(r.perServerConnections)} / 带宽 ${capFmtNum(r.perServerMbps)} Mbps / 峰值 QPS 约 ${capFmtNum(r.perServerPeakQps)}',
    '单机可承载 QPS：${capFmtInt(r.maxQpsPerInstance)}',
    '日流量：${capFmtNum(r.dailyTotalGb)} GB（出 ${capFmtNum(r.dailyOutGb)} / 入 ${capFmtNum(r.dailyInGb, digits: 2)}）',
    '月流量：${capFmtNum(r.monthlyTotalTb, digits: 2)} TB（出 ${capFmtNum(r.monthlyOutTb, digits: 2)} / 入 ${capFmtNum(r.monthlyInTb, digits: 2)}）',
  ].join('\n');
}
