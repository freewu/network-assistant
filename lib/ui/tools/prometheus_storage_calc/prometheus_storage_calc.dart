/// Prometheus 存储容量估算：按活跃序列数、采集间隔、每样本字节、保留天数与
/// 磁盘余量估算 TSDB 磁盘需求与写入速率，并生成启动参数、告警规则与分析命令。
library;

enum PromRiskLevel { high, medium, low }

class PromStorageInput {
  const PromStorageInput({
    this.series = 100000,
    this.scrapeInterval = 15,
    this.bytesPerSample = 1.5,
    this.retentionDays = 15,
    this.diskMargin = 25,
    this.tsdbPath = '/var/lib/prometheus',
    this.diskCapacityGb = 200,
    this.instances = 1,
  });

  final double series;
  final double scrapeInterval;
  final double bytesPerSample;
  final double retentionDays;
  final double diskMargin;
  final String tsdbPath;
  final double diskCapacityGb;
  final double instances;

  PromStorageInput copyWith({
    double? series,
    double? scrapeInterval,
    double? bytesPerSample,
    double? retentionDays,
    double? diskMargin,
    String? tsdbPath,
    double? diskCapacityGb,
    double? instances,
  }) => PromStorageInput(
    series: series ?? this.series,
    scrapeInterval: scrapeInterval ?? this.scrapeInterval,
    bytesPerSample: bytesPerSample ?? this.bytesPerSample,
    retentionDays: retentionDays ?? this.retentionDays,
    diskMargin: diskMargin ?? this.diskMargin,
    tsdbPath: tsdbPath ?? this.tsdbPath,
    diskCapacityGb: diskCapacityGb ?? this.diskCapacityGb,
    instances: instances ?? this.instances,
  );
}

const PromStorageInput kDefaultPromStorageInput = PromStorageInput();

class PromStorageResult {
  const PromStorageResult({
    required this.samplesPerSec,
    required this.dailySamples,
    required this.dailyBytes,
    required this.dailyGb,
    required this.retentionGb,
    required this.suggestedDiskGb,
    required this.diskUsagePct,
    required this.supportDays,
    required this.recommendedRetentionSizeGb,
    required this.writeRateMBps,
    required this.monthlyGb,
    required this.yearlyGb,
    required this.totalDiskGb,
    required this.headMemoryMb,
  });

  final double samplesPerSec;
  final double dailySamples;
  final double dailyBytes;
  final double dailyGb;
  final double retentionGb;
  final double suggestedDiskGb;
  final double diskUsagePct;
  final double supportDays;
  final int recommendedRetentionSizeGb;
  final double writeRateMBps;
  final double monthlyGb;
  final double yearlyGb;
  final double totalDiskGb;
  final double headMemoryMb;
}

class PromRisk {
  const PromRisk(this.level, this.key, [this.args = const <Object?>[]]);

  final PromRiskLevel level;
  final String key;
  final List<Object?> args;
}

class PromStoragePreset {
  const PromStoragePreset({
    required this.key,
    required this.labelKey,
    required this.descKey,
    required this.input,
  });

  final String key;
  final String labelKey;
  final String descKey;
  final PromStorageInput input;
}

const PromStorageInput _kPresetHa = PromStorageInput(
  series: 500000,
  retentionDays: 30,
  diskCapacityGb: 500,
  instances: 2,
);
const PromStorageInput _kPresetLarge = PromStorageInput(
  series: 2000000,
  retentionDays: 30,
  diskCapacityGb: 2000,
  instances: 2,
);
const PromStorageInput _kPresetFast = PromStorageInput(
  series: 500000,
  scrapeInterval: 5,
  diskCapacityGb: 1000,
);
const PromStorageInput _kPresetLong = PromStorageInput(
  series: 200000,
  scrapeInterval: 30,
  retentionDays: 90,
  diskCapacityGb: 1000,
);

const List<PromStoragePreset> kPromStoragePresets = <PromStoragePreset>[
  PromStoragePreset(
    key: 'small',
    labelKey: 'presetSmall',
    descKey: 'presetSmallDesc',
    input: kDefaultPromStorageInput,
  ),
  PromStoragePreset(
    key: 'ha',
    labelKey: 'presetHa',
    descKey: 'presetHaDesc',
    input: _kPresetHa,
  ),
  PromStoragePreset(
    key: 'large',
    labelKey: 'presetLarge',
    descKey: 'presetLargeDesc',
    input: _kPresetLarge,
  ),
  PromStoragePreset(
    key: 'fast',
    labelKey: 'presetFast',
    descKey: 'presetFastDesc',
    input: _kPresetFast,
  ),
  PromStoragePreset(
    key: 'long',
    labelKey: 'presetLong',
    descKey: 'presetLongDesc',
    input: _kPresetLong,
  ),
];

bool _isPos(double n) => n.isFinite && n > 0;

bool _isInt(double n) => n.isFinite && n == n.roundToDouble();

/// 校验输入，返回文案键列表（空数组表示合法）。
List<String> validatePromStorage(PromStorageInput inp) {
  final errors = <String>[];
  if (!_isPos(inp.series)) {
    errors.add('errSeriesPos');
  } else if (!_isInt(inp.series)) {
    errors.add('errSeriesInt');
  }
  if (!_isPos(inp.scrapeInterval)) {
    errors.add('errIntervalPos');
  } else if (inp.scrapeInterval > 3600) {
    errors.add('errIntervalMax');
  }
  if (!_isPos(inp.bytesPerSample)) {
    errors.add('errBytesPos');
  } else if (inp.bytesPerSample > 10) {
    errors.add('errBytesMax');
  }
  if (!_isPos(inp.retentionDays)) {
    errors.add('errRetentionPos');
  }
  if (!inp.diskMargin.isFinite || inp.diskMargin < 0) {
    errors.add('errMarginMin');
  } else if (inp.diskMargin > 90) {
    errors.add('errMarginMax');
  }
  final path = inp.tsdbPath.trim();
  if (path.isEmpty) {
    errors.add('errPathEmpty');
  } else if (!path.startsWith('/')) {
    errors.add('errPathAbs');
  }
  if (!_isPos(inp.diskCapacityGb)) {
    errors.add('errCapacityPos');
  }
  if (!inp.instances.isFinite || inp.instances < 1) {
    errors.add('errInstancesMin');
  } else if (!_isInt(inp.instances)) {
    errors.add('errInstancesInt');
  }
  return errors;
}

PromStorageResult calculatePromStorage(PromStorageInput inp) {
  final safeInterval = _isPos(inp.scrapeInterval) ? inp.scrapeInterval : 1.0;
  final safeSeries = _isPos(inp.series) ? inp.series : 0.0;
  final safeBytes = _isPos(inp.bytesPerSample) ? inp.bytesPerSample : 0.0;
  final safeDays = _isPos(inp.retentionDays) ? inp.retentionDays : 0.0;
  final safeMargin = inp.diskMargin.isFinite && inp.diskMargin >= 0
      ? inp.diskMargin
      : 0.0;
  final safeCapacity = _isPos(inp.diskCapacityGb) ? inp.diskCapacityGb : 0.0;
  final safeInstances = _isPos(inp.instances) ? inp.instances : 1.0;

  final samplesPerSec = safeSeries / safeInterval;
  final dailySamples = samplesPerSec * 86400;
  final dailyBytes = dailySamples * safeBytes;
  final dailyGb = dailyBytes / 1e9;
  final retentionGb = dailyGb * safeDays;
  final marginFactor = 1 + safeMargin / 100;
  final suggestedDiskGb = retentionGb * marginFactor;
  final diskUsagePct = safeCapacity > 0
      ? (suggestedDiskGb / safeCapacity) * 100
      : 0.0;
  final supportDays = dailyGb > 0
      ? safeCapacity / (dailyGb * marginFactor)
      : 0.0;
  final recommendedRetentionSizeGb = (safeCapacity * 0.85).floor();
  final writeRateMBps = dailyBytes / 86400 / 1e6;
  final monthlyGb = dailyGb * 30;
  final yearlyGb = dailyGb * 365;
  final totalDiskGb = suggestedDiskGb * safeInstances;
  final headMemoryMb = (safeSeries * 3 * 1024) / 1e6;
  return PromStorageResult(
    samplesPerSec: samplesPerSec,
    dailySamples: dailySamples,
    dailyBytes: dailyBytes,
    dailyGb: dailyGb,
    retentionGb: retentionGb,
    suggestedDiskGb: suggestedDiskGb,
    diskUsagePct: diskUsagePct,
    supportDays: supportDays,
    recommendedRetentionSizeGb: recommendedRetentionSizeGb,
    writeRateMBps: writeRateMBps,
    monthlyGb: monthlyGb,
    yearlyGb: yearlyGb,
    totalDiskGb: totalDiskGb,
    headMemoryMb: headMemoryMb,
  );
}

String promFmtNumber(double n, {int digits = 0}) {
  if (!n.isFinite) return '0';
  final fixed = n.abs().toStringAsFixed(digits);
  final parts = fixed.split('.');
  var intPart = parts[0];
  final buf = StringBuffer();
  for (var i = 0; i < intPart.length; i++) {
    if (i > 0 && (intPart.length - i) % 3 == 0) buf.write(',');
    buf.write(intPart[i]);
  }
  intPart = buf.toString();
  final sign = n < 0 && double.parse(fixed) != 0 ? '-' : '';
  return parts.length > 1 ? '$sign$intPart.${parts[1]}' : '$sign$intPart';
}

String fmtSampleRate(double n) => promFmtNumber(n, digits: 1);

String fmtDailySize(double dailyGb) {
  if (!dailyGb.isFinite || dailyGb <= 0) return '0 MB';
  if (dailyGb < 1) return '${(dailyGb * 1024).toStringAsFixed(1)} MB';
  return '${dailyGb.toStringAsFixed(2)} GB';
}

String fmtPercent(double n) => n.isFinite ? n.toStringAsFixed(1) : '0.0';

List<PromRisk> checkPromStorageRisks(
  PromStorageInput inp,
  PromStorageResult result,
) {
  final risks = <PromRisk>[];
  final instances = inp.instances.isFinite && inp.instances >= 1
      ? inp.instances
      : 1.0;
  if (instances < 2) {
    risks.add(
      PromRisk(PromRiskLevel.medium, 'riskInstances', [
        promFmtNumber(instances),
      ]),
    );
  }
  if (inp.series >= 1000000) {
    risks.add(
      PromRisk(PromRiskLevel.medium, 'riskSeries', [promFmtNumber(inp.series)]),
    );
  }
  if (_isPos(inp.scrapeInterval) && inp.scrapeInterval < 10) {
    risks.add(
      PromRisk(PromRiskLevel.medium, 'riskInterval', [
        promFmtNumber(inp.scrapeInterval),
      ]),
    );
  }
  if (_isPos(inp.bytesPerSample) &&
      (inp.bytesPerSample < 1 || inp.bytesPerSample > 2)) {
    risks.add(
      PromRisk(PromRiskLevel.medium, 'riskBytes', [
        promFmtNumber(
          inp.bytesPerSample,
          digits: inp.bytesPerSample == inp.bytesPerSample.roundToDouble()
              ? 0
              : 1,
        ),
      ]),
    );
  }
  if (inp.diskMargin.isFinite && inp.diskMargin < 20) {
    risks.add(
      PromRisk(PromRiskLevel.high, 'riskMargin', [
        promFmtNumber(inp.diskMargin),
      ]),
    );
  }
  if (_isPos(inp.retentionDays) && inp.retentionDays > 90) {
    risks.add(
      PromRisk(PromRiskLevel.low, 'riskRetention', [
        promFmtNumber(inp.retentionDays),
      ]),
    );
  }
  if (_isPos(inp.diskCapacityGb) &&
      result.suggestedDiskGb > inp.diskCapacityGb) {
    risks.add(
      PromRisk(PromRiskLevel.high, 'riskOverDisk', [
        result.suggestedDiskGb.toStringAsFixed(1),
        promFmtNumber(inp.diskCapacityGb),
      ]),
    );
  } else if (result.diskUsagePct > 85) {
    risks.add(
      PromRisk(PromRiskLevel.high, 'riskHighUsage', [
        fmtPercent(result.diskUsagePct),
      ]),
    );
  }
  return risks;
}

PromRiskLevel overallPromRisk(List<PromRisk> risks) {
  if (risks.any((r) => r.level == PromRiskLevel.high)) {
    return PromRiskLevel.high;
  }
  if (risks.any((r) => r.level == PromRiskLevel.medium)) {
    return PromRiskLevel.medium;
  }
  return PromRiskLevel.low;
}

String buildPromStartupArgs(PromStorageInput inp, PromStorageResult result) {
  final path = inp.tsdbPath.trim().isEmpty
      ? '/var/lib/prometheus'
      : inp.tsdbPath.trim();
  final retentionDays = _isPos(inp.retentionDays)
      ? promFmtNumber(inp.retentionDays)
      : '0';
  final retentionSize = result.recommendedRetentionSizeGb;
  return <String>[
    '# Prometheus 启动参数建议（systemd ExecStart 或容器 args 均可参考）',
    'prometheus \\',
    '  --config.file=/etc/prometheus/prometheus.yml \\',
    '  --storage.tsdb.path=$path \\',
    '  --storage.tsdb.retention.time=${retentionDays}d \\',
    '  --storage.tsdb.retention.size=${retentionSize}GB \\',
    '  --storage.tsdb.wal-compression \\',
    '  --web.enable-lifecycle',
    '# 说明：',
    '# - retention.time 按 $retentionDays 天保留；retention.size=${retentionSize}GB 为单节点磁盘 85% 安全上限',
    '# - 两者同时生效，任一条件先达到都会触发清理；若预计保留期数据 ${result.suggestedDiskGb.toStringAsFixed(1)} GB 超过磁盘，请优先扩容或缩短保留时间',
    '# - 数据目录建议独立分区或独立磁盘，文件系统预留至少 20% 空间给 WAL 与 compaction 峰值',
  ].join('\n');
}

String buildPromAlertRules(PromStorageInput inp, PromStorageResult result) {
  final path = inp.tsdbPath.trim().isEmpty
      ? '/var/lib/prometheus'
      : inp.tsdbPath.trim();
  final days = _isPos(inp.retentionDays)
      ? promFmtNumber(inp.retentionDays)
      : '0';
  return <String>[
    '# Prometheus 磁盘与 TSDB 告警规则建议（保存为 /etc/prometheus/rules/tsdb-storage.yml）',
    'groups:',
    '  - name: prometheus-tsdb-storage',
    '    rules:',
    '      - alert: PrometheusTSDBDiskFullIn7Days',
    '        expr: |',
    '          predict_linear(node_filesystem_avail_bytes{mountpoint="$path"}[6h], 7 * 86400) < 0',
    '        for: 30m',
    '        labels:',
    '          severity: critical',
    '        annotations:',
    '          summary: "Prometheus TSDB 磁盘预计 7 天内写满"',
    '          description: "按当前增长趋势，{{ \$labels.instance }} 的数据目录将在 7 天内写满（目标保留 $days 天，预计需要 ${result.suggestedDiskGb.toStringAsFixed(1)} GB），请扩容或缩短 --storage.tsdb.retention.time。"',
    '      - alert: PrometheusTSDBDiskUsageHigh',
    '        expr: |',
    '          (1 - node_filesystem_avail_bytes{mountpoint="$path"} / node_filesystem_size_bytes{mountpoint="$path"}) * 100 > 85',
    '        for: 15m',
    '        labels:',
    '          severity: warning',
    '        annotations:',
    '          summary: "Prometheus TSDB 磁盘使用率超过 85%"',
    '          description: "{{ \$labels.instance }} 磁盘使用率 {{ \$value | printf \\"%.1f\\" }}%，请检查 retention.size 与磁盘容量。"',
    '      - alert: PrometheusTSDBHighSeriesGrowth',
    '        expr: |',
    '          (prometheus_tsdb_head_series - prometheus_tsdb_head_series offset 1h) / prometheus_tsdb_head_series * 100 > 20',
    '        for: 30m',
    '        labels:',
    '          severity: warning',
    '        annotations:',
    '          summary: "Prometheus 活跃序列数 1 小时内增长超过 20%"',
    '          description: "{{ \$labels.instance }} 活跃序列增长异常，请排查高基数指标或新接入目标。"',
    '      - alert: PrometheusTSDBCompactionFailed',
    '        expr: |',
    '          increase(prometheus_tsdb_compactions_failed_total[1h]) > 0',
    '        for: 10m',
    '        labels:',
    '          severity: critical',
    '        annotations:',
    '          summary: "Prometheus TSDB compaction 失败"',
    '          description: "{{ \$labels.instance }} 最近 1 小时出现 compaction 失败，请检查磁盘空间与 promtool tsdb analyze 结果。"',
  ].join('\n');
}

String buildPromAnalysisCommands(
  PromStorageInput inp,
  PromStorageResult result,
) {
  final path = inp.tsdbPath.trim().isEmpty
      ? '/var/lib/prometheus'
      : inp.tsdbPath.trim();
  final series = _isPos(inp.series) ? promFmtNumber(inp.series) : '0';
  return <String>[
    '# 1. 分析 TSDB 块与标签基数（在 Prometheus 数据目录本机执行）',
    'promtool tsdb analyze $path',
    '# 2. 查看数据目录占用与各 block 大小',
    'du -sh $path',
    'du -sh $path/*',
    '# 3. 查看活跃序列数、样本写入量、block 占用与 compaction 失败次数',
    "curl -s 'http://localhost:9090/api/v1/query?query=prometheus_tsdb_head_series'",
    "curl -s 'http://localhost:9090/api/v1/query?query=prometheus_tsdb_head_samples_appended_total'",
    "curl -s 'http://localhost:9090/api/v1/query?query=prometheus_tsdb_storage_blocks_bytes'",
    "curl -s 'http://localhost:9090/api/v1/query?query=prometheus_tsdb_compactions_failed_total'",
    '# 4. 按指标名统计序列基数 Top 20（定位高基数指标；当前估算活跃序列数 $series）',
    'topk(20, count by (__name__) ({__name__=~".+"}))',
    '# 5. 按 job 汇总抓取样本数 Top 20，定位采集规模增长来源',
    'topk(20, sum by (job) (scrape_samples_scraped))',
    '# 6. 对比估算值与实际磁盘占用，回填每样本字节数进行校准',
    'du -sb $path',
  ].join('\n');
}

String buildPromSummary(PromStorageInput inp, PromStorageResult result) {
  return <String>[
    'Prometheus 存储容量估算结果',
    '每秒样本数: ${fmtSampleRate(result.samplesPerSec)} samples/s',
    '日增数据量: ${fmtDailySize(result.dailyGb)} / 天',
    '保留期单实例数据: ${result.retentionGb.toStringAsFixed(2)} GB',
    '单实例建议磁盘: ${result.suggestedDiskGb.toStringAsFixed(1)} GB',
    '单节点磁盘占用: ${result.suggestedDiskGb.toStringAsFixed(1)} GB / ${promFmtNumber(inp.diskCapacityGb)} GB (${fmtPercent(result.diskUsagePct)}%)',
    '按当前磁盘容量约可支撑: ${result.supportDays.toStringAsFixed(1)} 天（目标保留 ${promFmtNumber(inp.retentionDays)} 天，含 ${promFmtNumber(inp.diskMargin)}% 余量）',
    '推荐 --storage.tsdb.retention.size=${result.recommendedRetentionSizeGb}GB',
    '每日样本数: ${promFmtNumber(result.dailySamples)}',
    '写入速率（压缩后）: ${result.writeRateMBps.toStringAsFixed(2)} MB/s',
    '月增 / 年增数据量: ${result.monthlyGb.toStringAsFixed(2)} GB / ${result.yearlyGb.toStringAsFixed(2)} GB',
    '全部 ${promFmtNumber(inp.instances)} 个实例总磁盘需求: ${result.totalDiskGb.toStringAsFixed(1)} GB',
    'Head 内存粗估（3 KB/序列）: ${result.headMemoryMb.toStringAsFixed(1)} MB',
  ].join('\n');
}
