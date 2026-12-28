/// 日志容量与保留估算：估算日志存储需求、ES 分片与节点容量，
/// 并生成 ILM / logrotate / Loki 配置建议。
library;

import 'dart:convert';

enum RiskLevel { high, medium, low }

class LogCapacityInput {
  const LogCapacityInput({
    this.singleHostDailyGb = 5,
    this.hosts = 10,
    this.compressionRatio = 4,
    this.replicas = 2,
    this.overheadPct = 10,
    this.retentionDays = 30,
    this.nodeDiskTb = 4,
    this.nodeDiskCount = 1,
    this.watermarkPct = 85,
    this.shardTargetGb = 30,
    this.localRetentionDays = 7,
    this.rotateSizeMb = 1000,
  });

  final double singleHostDailyGb;
  final double hosts;
  final double compressionRatio;
  final double replicas;
  final double overheadPct;
  final double retentionDays;
  final double nodeDiskTb;
  final double nodeDiskCount;
  final double watermarkPct;
  final double shardTargetGb;
  final double localRetentionDays;
  final double rotateSizeMb;

  LogCapacityInput copyWith({
    double? singleHostDailyGb,
    double? hosts,
    double? compressionRatio,
    double? replicas,
    double? overheadPct,
    double? retentionDays,
    double? nodeDiskTb,
    double? nodeDiskCount,
    double? watermarkPct,
    double? shardTargetGb,
    double? localRetentionDays,
    double? rotateSizeMb,
  }) => LogCapacityInput(
    singleHostDailyGb: singleHostDailyGb ?? this.singleHostDailyGb,
    hosts: hosts ?? this.hosts,
    compressionRatio: compressionRatio ?? this.compressionRatio,
    replicas: replicas ?? this.replicas,
    overheadPct: overheadPct ?? this.overheadPct,
    retentionDays: retentionDays ?? this.retentionDays,
    nodeDiskTb: nodeDiskTb ?? this.nodeDiskTb,
    nodeDiskCount: nodeDiskCount ?? this.nodeDiskCount,
    watermarkPct: watermarkPct ?? this.watermarkPct,
    shardTargetGb: shardTargetGb ?? this.shardTargetGb,
    localRetentionDays: localRetentionDays ?? this.localRetentionDays,
    rotateSizeMb: rotateSizeMb ?? this.rotateSizeMb,
  );
}

const LogCapacityInput kDefaultLogCapacityInput = LogCapacityInput();

class LogCapacityResult {
  const LogCapacityResult({
    required this.dailyRawGb,
    required this.dailySingleStoredGb,
    required this.dailyTotalGb,
    required this.totalRawGb,
    required this.storageGb,
    required this.avgWriteMbps,
    required this.monthlyGb,
    required this.effectiveRatio,
    required this.shardsPerDay,
    required this.avgShardGb,
    required this.primaryShardsTotal,
    required this.totalShardsWithReplicas,
    required this.nodeBareTb,
    required this.nodeEffectiveTb,
    required this.storageTb,
    required this.minNodes,
    required this.clusterBareTb,
    required this.clusterEffectiveTb,
    required this.clusterUsagePct,
    required this.rotatePerDay,
    required this.rotateFiles,
    required this.localDiskGb,
  });

  final double dailyRawGb;
  final double dailySingleStoredGb;
  final double dailyTotalGb;
  final double totalRawGb;
  final double storageGb;
  final double avgWriteMbps;
  final double monthlyGb;
  final double effectiveRatio;
  final double shardsPerDay;
  final double avgShardGb;
  final double primaryShardsTotal;
  final double totalShardsWithReplicas;
  final double nodeBareTb;
  final double nodeEffectiveTb;
  final double storageTb;
  final double minNodes;
  final double clusterBareTb;
  final double clusterEffectiveTb;
  final double clusterUsagePct;
  final double rotatePerDay;
  final double rotateFiles;
  final double localDiskGb;
}

class LogCapacityPreset {
  const LogCapacityPreset({
    required this.key,
    required this.labelKey,
    required this.descKey,
    required this.input,
  });

  final String key;
  final String labelKey;
  final String descKey;
  final LogCapacityInput input;
}

final List<LogCapacityPreset> kLogCapacityPresets = [
  LogCapacityPreset(
    key: 'p1',
    labelKey: 'presetP1',
    descKey: 'presetP1Desc',
    input: kDefaultLogCapacityInput.copyWith(
      hosts: 10,
      singleHostDailyGb: 5,
      retentionDays: 30,
    ),
  ),
  LogCapacityPreset(
    key: 'p2',
    labelKey: 'presetP2',
    descKey: 'presetP2Desc',
    input: kDefaultLogCapacityInput.copyWith(
      hosts: 50,
      singleHostDailyGb: 20,
      retentionDays: 15,
    ),
  ),
  LogCapacityPreset(
    key: 'p3',
    labelKey: 'presetP3',
    descKey: 'presetP3Desc',
    input: kDefaultLogCapacityInput.copyWith(
      hosts: 3,
      singleHostDailyGb: 1,
      retentionDays: 90,
    ),
  ),
  LogCapacityPreset(
    key: 'p4',
    labelKey: 'presetP4',
    descKey: 'presetP4Desc',
    input: kDefaultLogCapacityInput.copyWith(
      hosts: 100,
      singleHostDailyGb: 50,
      retentionDays: 7,
    ),
  ),
];

class LogRisk {
  const LogRisk(this.level, this.key);

  final RiskLevel level;
  final String key;
}

List<String> validateLogCapacity(LogCapacityInput inp) {
  final errors = <String>[];
  if (!(inp.singleHostDailyGb > 0)) errors.add('errDaily');
  if (!(inp.hosts >= 1)) errors.add('errHosts');
  if (!(inp.compressionRatio >= 1)) errors.add('errCompression');
  if (!(inp.replicas >= 1)) errors.add('errReplicas');
  if (inp.overheadPct < 0 || inp.overheadPct > 200) errors.add('errOverhead');
  if (!(inp.retentionDays >= 1)) errors.add('errRetention');
  if (!(inp.nodeDiskTb > 0)) errors.add('errNodeDisk');
  if (!(inp.nodeDiskCount >= 1)) errors.add('errNodeDiskCount');
  if (!(inp.watermarkPct > 0) || inp.watermarkPct > 100) {
    errors.add('errWatermark');
  }
  if (!(inp.shardTargetGb > 0)) errors.add('errShardTarget');
  if (!(inp.localRetentionDays >= 1)) errors.add('errLocalRetention');
  if (!(inp.rotateSizeMb >= 1)) errors.add('errRotateSize');
  return errors;
}

LogCapacityResult calcLogCapacity(LogCapacityInput inp) {
  final dailyRawGb = inp.singleHostDailyGb * inp.hosts;
  final dailySingleStoredGb =
      dailyRawGb / inp.compressionRatio * (1 + inp.overheadPct / 100);
  final dailyTotalGb = dailySingleStoredGb * inp.replicas;
  final totalRawGb = dailyRawGb * inp.retentionDays;
  final storageGb = dailyTotalGb * inp.retentionDays;
  final avgWriteMbps = dailyRawGb * 1000 / 86400;
  final monthlyGb = dailyTotalGb * 30;
  final effectiveRatio = storageGb > 0 ? totalRawGb / storageGb : 0.0;
  final rawShards = dailySingleStoredGb / inp.shardTargetGb;
  final shardsPerDay = _max1(rawShards.ceilToDouble());
  final avgShardGb = dailySingleStoredGb / shardsPerDay;
  final primaryShardsTotal = shardsPerDay * inp.retentionDays;
  final totalShardsWithReplicas = primaryShardsTotal * inp.replicas;
  final nodeBareTb = inp.nodeDiskTb * inp.nodeDiskCount;
  final nodeEffectiveTb = nodeBareTb * inp.watermarkPct / 100;
  final storageTb = storageGb / 1000;
  final minNodes = nodeEffectiveTb > 0
      ? _max1((storageTb / nodeEffectiveTb).ceilToDouble())
      : 1.0;
  final clusterBareTb = nodeBareTb * minNodes;
  final clusterEffectiveTb = nodeEffectiveTb * minNodes;
  final clusterUsagePct = clusterEffectiveTb > 0
      ? storageTb / clusterEffectiveTb * 100
      : 0.0;
  final rotatePerDay = _max1(
    (inp.singleHostDailyGb * 1024 / inp.rotateSizeMb).ceilToDouble(),
  );
  final rotateFiles = rotatePerDay * inp.localRetentionDays;
  final localDiskGb =
      inp.singleHostDailyGb +
      inp.singleHostDailyGb * inp.localRetentionDays / inp.compressionRatio;
  return LogCapacityResult(
    dailyRawGb: dailyRawGb,
    dailySingleStoredGb: dailySingleStoredGb,
    dailyTotalGb: dailyTotalGb,
    totalRawGb: totalRawGb,
    storageGb: storageGb,
    avgWriteMbps: avgWriteMbps,
    monthlyGb: monthlyGb,
    effectiveRatio: effectiveRatio,
    shardsPerDay: shardsPerDay,
    avgShardGb: avgShardGb,
    primaryShardsTotal: primaryShardsTotal,
    totalShardsWithReplicas: totalShardsWithReplicas,
    nodeBareTb: nodeBareTb,
    nodeEffectiveTb: nodeEffectiveTb,
    storageTb: storageTb,
    minNodes: minNodes,
    clusterBareTb: clusterBareTb,
    clusterEffectiveTb: clusterEffectiveTb,
    clusterUsagePct: clusterUsagePct,
    rotatePerDay: rotatePerDay,
    rotateFiles: rotateFiles,
    localDiskGb: localDiskGb,
  );
}

double _max1(double v) => v > 1 ? v : 1;

String _trim(double n, [int digits = 2]) {
  if (!n.isFinite) return '—';
  final s = n.toStringAsFixed(digits);
  if (!s.contains('.')) return s;
  return s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
}

/// 暴露给页面的数字裁剪（去掉末尾 0）。
String logTrim(double n, [int digits = 2]) => _trim(n, digits);

String formatGb(double gb) {
  if (!gb.isFinite) return '—';
  if (gb.abs() >= 1000) return '${_trim(gb / 1000, 2)} TB';
  return '${_trim(gb, 1)} GB';
}

String formatRate(double mbps) => '${_trim(mbps, 2)} MB/s';

Object _jsonNum(double v) => v == v.roundToDouble() ? v.toInt() : v;

String buildEsIlm(LogCapacityInput inp) {
  final warmAge = inp.retentionDays.clamp(1, 7).toDouble();
  final policy = <String, Object?>{
    'policy': {
      'phases': {
        'hot': {
          'actions': {
            'rollover': {
              'max_primary_shard_size': '${_trim(inp.shardTargetGb, 2)}gb',
              'max_age': '7d',
            },
          },
        },
        'warm': {
          'min_age': '${_jsonNum(warmAge)}d',
          'actions': {
            'forcemerge': {'max_num_segments': 1},
            'shrink': {'number_of_shards': 1},
          },
        },
        'delete': {
          'min_age': '${_jsonNum(inp.retentionDays)}d',
          'actions': <String, Object?>{},
        },
      },
    },
  };
  final text = const JsonEncoder.withIndent('  ').convert(policy);
  return 'PUT _ilm/policy/app-logs\n$text';
}

String buildLogrotate(LogCapacityInput inp, double rotateFiles) {
  return [
    '/var/log/app/*.log {',
    '  daily',
    '  maxsize ${inp.rotateSizeMb.round()}M',
    '  rotate ${_jsonNum(rotateFiles)}',
    '  compress',
    '  delaycompress',
    '  missingok',
    '  notifempty',
    '  copytruncate',
    '}',
  ].join('\n');
}

String buildLokiConfig(LogCapacityInput inp, double replicas) {
  return [
    'limits_config:',
    '  retention_period: ${_jsonNum(inp.retentionDays * 24)}h',
    'compactor:',
    '  retention_enabled: true',
    '  delete_request_store: s3   # 当前按 ${_jsonNum(replicas)} 份副本估算，建议对象存储保存日志块',
  ].join('\n');
}

List<LogRisk> checkLogRisks(LogCapacityInput inp, LogCapacityResult r) {
  final risks = <LogRisk>[];
  if (r.dailySingleStoredGb < inp.shardTargetGb / 2) {
    risks.add(const LogRisk(RiskLevel.medium, 'riskSmallShard'));
  }
  if (r.shardsPerDay > 1) {
    risks.add(const LogRisk(RiskLevel.medium, 'riskMultiShard'));
  }
  if (inp.replicas < 2) {
    risks.add(const LogRisk(RiskLevel.medium, 'riskSingleReplica'));
  }
  if (inp.watermarkPct > 90) {
    risks.add(const LogRisk(RiskLevel.medium, 'riskHighWatermark'));
  }
  if (inp.compressionRatio < 2) {
    risks.add(const LogRisk(RiskLevel.low, 'riskLowCompression'));
  }
  if (inp.retentionDays > 90) {
    risks.add(const LogRisk(RiskLevel.low, 'riskLongRetention'));
  }
  if (r.clusterUsagePct > 80) {
    risks.add(const LogRisk(RiskLevel.high, 'riskUsageHigh'));
  } else if (r.clusterUsagePct > 60) {
    risks.add(const LogRisk(RiskLevel.medium, 'riskUsageMedium'));
  }
  if (r.rotateFiles > 100) {
    risks.add(const LogRisk(RiskLevel.low, 'riskManyRotateFiles'));
  }
  if (r.rotatePerDay > 24) {
    risks.add(const LogRisk(RiskLevel.low, 'riskFrequentRotate'));
  }
  return risks;
}

RiskLevel overallLogRisk(List<LogRisk> risks) {
  if (risks.any((r) => r.level == RiskLevel.high)) return RiskLevel.high;
  if (risks.any((r) => r.level == RiskLevel.medium)) return RiskLevel.medium;
  return RiskLevel.low;
}
