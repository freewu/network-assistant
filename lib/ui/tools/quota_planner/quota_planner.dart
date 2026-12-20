/// 文件系统配额估算（纯 Dart）。
library;

/// 配额文件系统类型。
enum QuotaFs { ext4, xfs }

/// inode 上限填写方式。
enum InodeMode { auto, manual }

/// 配额结论。
enum QuotaVerdict { ok, capacity, inode, both }

/// 配额输入。
class QuotaInput {
  const QuotaInput({
    required this.fs,
    required this.users,
    required this.quotaPerUserGb,
    required this.reservePct,
    required this.filesPerUser,
    required this.avgFileSizeKb,
    required this.inodeMode,
    required this.inodeLimit,
    required this.mountPoint,
    required this.device,
  });

  final QuotaFs fs;
  final int users;
  final double quotaPerUserGb;
  final double reservePct;
  final int filesPerUser;
  final double avgFileSizeKb;
  final InodeMode inodeMode;
  final int inodeLimit;
  final String mountPoint;
  final String device;
}

/// 配额估算结果。
class QuotaPlan {
  const QuotaPlan({
    required this.quotaTotalGb,
    required this.neededPhysicalGb,
    required this.requiredFiles,
    required this.avgUsageGb,
    required this.inodeAvailable,
    required this.inodeMargin,
    required this.capacityFiles,
    required this.capacityEnough,
    required this.inodeEnough,
    required this.verdict,
  });

  final double quotaTotalGb;
  final double neededPhysicalGb;
  final int requiredFiles;
  final double avgUsageGb;
  final int inodeAvailable;
  final int inodeMargin;
  final int capacityFiles;
  final bool capacityEnough;
  final bool inodeEnough;
  final QuotaVerdict verdict;
}

/// 默认配额输入。
const QuotaInput kDefaultQuotaInput = QuotaInput(
  fs: QuotaFs.ext4,
  users: 50,
  quotaPerUserGb: 20,
  reservePct: 10,
  filesPerUser: 20000,
  avgFileSizeKb: 512,
  inodeMode: InodeMode.auto,
  inodeLimit: 1000000,
  mountPoint: '/data',
  device: '/dev/sdb1',
);

/// ext4 默认每 16KB 数据 1 个 inode。
const int kExt4BytesPerInode = 16384;
const int _mb = 1024 * 1024;

/// 自动估算 inode 数。
int estimateQuotaInodes(double physicalGb) =>
    (physicalGb * 1024 * 1024 * 1024 / kExt4BytesPerInode).floor();

/// 计算配额规划。
QuotaPlan computeQuotaPlan(QuotaInput input) {
  final quotaTotalGb = input.users * input.quotaPerUserGb;
  final neededPhysicalGb = quotaTotalGb * (1 + input.reservePct / 100);
  final requiredFiles = input.users * input.filesPerUser;
  final avgUsageGb = requiredFiles * input.avgFileSizeKb / _mb;
  final inodeAvailable = input.inodeMode == InodeMode.auto
      ? estimateQuotaInodes(neededPhysicalGb)
      : input.inodeLimit;
  final inodeMargin = inodeAvailable - requiredFiles;
  final capacityFiles = input.avgFileSizeKb > 0
      ? (quotaTotalGb * _mb / input.avgFileSizeKb).floor()
      : 0;
  final capacityEnough = avgUsageGb <= quotaTotalGb;
  final inodeEnough = requiredFiles <= inodeAvailable;
  final verdict = !capacityEnough && !inodeEnough
      ? QuotaVerdict.both
      : !capacityEnough
      ? QuotaVerdict.capacity
      : !inodeEnough
      ? QuotaVerdict.inode
      : QuotaVerdict.ok;
  return QuotaPlan(
    quotaTotalGb: quotaTotalGb,
    neededPhysicalGb: neededPhysicalGb,
    requiredFiles: requiredFiles,
    avgUsageGb: avgUsageGb,
    inodeAvailable: inodeAvailable,
    inodeMargin: inodeMargin,
    capacityFiles: capacityFiles,
    capacityEnough: capacityEnough,
    inodeEnough: inodeEnough,
    verdict: verdict,
  );
}

/// 校验输入，返回错误码列表。
List<String> validateQuotaInput(QuotaInput input) {
  final errors = <String>[];
  if (input.users <= 0) errors.add('errUsers');
  if (!(input.quotaPerUserGb > 0)) errors.add('errQuota');
  if (input.reservePct < 0 || input.reservePct > 90) errors.add('errReserve');
  if (input.filesPerUser <= 0) errors.add('errFiles');
  if (!(input.avgFileSizeKb > 0)) errors.add('errAvgSize');
  if (input.inodeMode == InodeMode.manual && input.inodeLimit <= 0) {
    errors.add('errInodeLimit');
  }
  final mp = input.mountPoint.trim();
  if (!mp.startsWith('/') || RegExp(r'\s').hasMatch(mp)) {
    errors.add('errMountPoint');
  }
  if (!input.device.trim().startsWith('/')) errors.add('errDevice');
  return errors;
}

String trimQuotaNum(num v, {int digits = 2}) {
  final s = v.toStringAsFixed(digits);
  return s.replaceFirst(RegExp(r'\.?0+$'), '');
}

/// 格式化容量。
String formatQuotaGb(double gb) {
  if (gb >= 1024) return '${trimQuotaNum(gb / 1024)} TB';
  return '${trimQuotaNum(gb, digits: 1)} GB';
}

/// 格式化文件数。
String formatQuotaFileCount(int n) {
  if (n >= 100000000) return '${trimQuotaNum(n / 100000000)} 亿';
  if (n >= 10000) return '${trimQuotaNum(n / 10000)} 万';
  return '$n';
}

/// 建议的 ext4 -i 参数（每 inode 字节数）。
int suggestedQuotaBytesPerInode(double avgFileSizeKb) {
  final raw = avgFileSizeKb * 1024 / 8;
  final rounded = (raw / 4096).floor() * 4096;
  return rounded.clamp(16384, 1048576);
}

/// 生成配额设置命令。
String buildQuotaCommands(QuotaInput input, [QuotaPlan? planArg]) {
  final plan = planArg ?? computeQuotaPlan(input);
  final mp = input.mountPoint.trim().isEmpty
      ? '/data'
      : input.mountPoint.trim();
  final dev = input.device.trim().isEmpty ? '/dev/sdb1' : input.device.trim();
  final softG = '${trimQuotaNum(input.quotaPerUserGb)}G';
  final hardG = '${trimQuotaNum(input.quotaPerUserGb * 1.1)}G';
  final softI = '${input.filesPerUser}';
  final hardI = '${(input.filesPerUser * 1.1).round()}';
  if (input.fs == QuotaFs.xfs) {
    return <String>[
      '# 1. XFS 的 inode 动态分配，无需按 -i 预留',
      'mkfs.xfs -f $dev',
      '# 2. 挂载时启用用户与组配额（也可写进 /etc/fstab）',
      'mount -o remount,usrquota,grpquota $mp',
      '# 3. 首次启用需要初始化配额',
      "xfs_quota -x -c 'enable' $mp",
      '# 4. 给单个用户设置配额：容量软/硬限 + inode 软/硬限',
      "xfs_quota -x -c 'limit -u bsoft=$softG bhard=$hardG isoft=$softI ihard=$hardI <用户>' $mp",
      '# 5. 查看与核对',
      "xfs_quota -x -c 'report -uh' $mp",
      'df -h $mp && df -i $mp',
    ].join('\n');
  }
  final bytesPerInode = suggestedQuotaBytesPerInode(input.avgFileSizeKb);
  return <String>[
    '# 1. 容量规划参考（inode 密度按平均 ${trimQuotaNum(input.avgFileSizeKb)}KB 文件给建议值，预计需要 inode ${plan.inodeAvailable} 个）',
    'mkfs.ext4 -i $bytesPerInode -I 256 $dev',
    '# 2. 挂载时启用用户与组配额（也可写进 /etc/fstab）',
    'mount -o remount,usrquota,grpquota $mp',
    'quotacheck -cum $mp && quotaon -vug $mp',
    '# 3. 给单个用户设置配额：块软限/硬限 + inode 软限/硬限',
    'setquota -u <用户> $softG $hardG $softI $hardI $mp',
    '# 4. 查看与核对',
    'repquota -a | grep $mp',
    'df -h $mp && df -i $mp',
  ].join('\n');
}
