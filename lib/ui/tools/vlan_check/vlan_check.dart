/// VLAN ID 的合法范围。
const int kVlanMin = 1;
const int kVlanMax = 4094;

/// VLAN ID 的校验结果。
class VlanCheckResult {
  const VlanCheckResult({
    required this.id,
    required this.kind,
    required this.assignable,
  });

  final int id;

  /// `default` / `normal` / `legacy` / `extended` / `zero` / `reserved`。
  final String kind;

  /// 能否分配给用户业务。
  final bool assignable;
}

/// 校验 VLAN ID。
///
/// 返回 null 表示不是数字；数值格式正确但超出范围时 [VlanCheckResult.kind]
/// 为 `zero`（0）或 `reserved`（4095 及其它越界值）。
VlanCheckResult? checkVlan(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return null;
  final id = int.tryParse(trimmed);
  if (id == null) return null;
  if (id == 0) {
    return const VlanCheckResult(id: 0, kind: 'zero', assignable: false);
  }
  if (id < kVlanMin || id > kVlanMax) {
    return VlanCheckResult(id: id, kind: 'reserved', assignable: false);
  }
  if (id == 1) {
    return const VlanCheckResult(id: 1, kind: 'default', assignable: true);
  }
  if (id <= 1001) {
    return VlanCheckResult(id: id, kind: 'normal', assignable: true);
  }
  if (id <= 1005) {
    return VlanCheckResult(id: id, kind: 'legacy', assignable: false);
  }
  return VlanCheckResult(id: id, kind: 'extended', assignable: true);
}
