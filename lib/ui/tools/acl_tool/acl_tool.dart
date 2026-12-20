/// ACL 规则助手的计算部分（纯 Dart）。
library;

import '../../../core/ipv4.dart';

/// ACL 动作。
enum AclAction { permit, deny }

/// ACL 地址写法。
enum AclAddrKind { any, host, wildcard }

/// 解析后的地址。
class AclAddress {
  const AclAddress({
    required this.kind,
    required this.ip,
    required this.wildcard,
    required this.text,
    required this.cidr,
  });

  final AclAddrKind kind;
  final int ip;
  final int wildcard;
  final String text;
  final String? cidr;
}

/// 一条 ACL 规则。
class AclRule {
  const AclRule({
    required this.line,
    required this.raw,
    required this.action,
    required this.protocol,
    required this.src,
    required this.dst,
    required this.portOp,
    required this.port,
  });

  final int line;
  final String raw;
  final AclAction action;
  final String protocol;
  final AclAddress src;
  final AclAddress dst;
  final String? portOp;
  final String? port;

  String get actionText => action == AclAction.permit ? 'permit' : 'deny';
}

/// 解析错误（文案键 + 参数）。
class AclError {
  const AclError({
    required this.line,
    required this.raw,
    required this.messageKey,
    this.args = const <String>[],
  });

  final int line;
  final String raw;
  final String messageKey;
  final List<String> args;
}

/// 冲突记录。
class AclConflict {
  const AclConflict({
    required this.a,
    required this.b,
    required this.reasonKey,
  });

  final int a;
  final int b;
  final String reasonKey;
}

/// 解析结果。
class AclParseResult {
  const AclParseResult({
    required this.rules,
    required this.errors,
    required this.conflicts,
  });

  final List<AclRule> rules;
  final List<AclError> errors;
  final List<AclConflict> conflicts;
}

/// 示例输入。
const String kAclSample =
    'permit tcp 192.168.1.0 0.0.0.255 any eq 80\n'
    'deny ip 192.168.1.0 0.0.0.255 10.0.0.0 0.255.255.255\n'
    'permit ip 192.168.1.128 0.0.0.127 any\n'
    'host any-invalid';

const AclAddress _anyAddress = AclAddress(
  kind: AclAddrKind.any,
  ip: 0,
  wildcard: 0xFFFFFFFF,
  text: 'any',
  cidr: '0.0.0.0/0',
);

String? _addrToCidr(int ip, int wildcard) {
  final mask = (~wildcard) & 0xFFFFFFFF;
  final prefix = prefixForMaskValue(mask);
  if (prefix == null) return null;
  return '${formatIpv4(ip & mask)}/$prefix';
}

AclAddress _makeWildcard(int ip, int wildcard) => AclAddress(
  kind: AclAddrKind.wildcard,
  ip: ip,
  wildcard: wildcard,
  text: '${formatIpv4(ip)} ${formatIpv4(wildcard)}',
  cidr: _addrToCidr(ip, wildcard),
);

({AclAddress addr, int next})? _parseAddress(List<String> tokens, int start) {
  if (start >= tokens.length) return null;
  final token = tokens[start];
  final lower = token.toLowerCase();
  if (lower == 'any') {
    return (addr: _anyAddress, next: start + 1);
  }
  if (lower == 'host') {
    final ip = parseIpv4(start + 1 < tokens.length ? tokens[start + 1] : '');
    if (ip == null) return null;
    final text = formatIpv4(ip);
    return (
      addr: AclAddress(
        kind: AclAddrKind.host,
        ip: ip,
        wildcard: 0,
        text: 'host $text',
        cidr: '$text/32',
      ),
      next: start + 2,
    );
  }
  final ip = parseIpv4(token);
  if (ip == null) return null;
  final wildcardText = start + 1 < tokens.length ? tokens[start + 1] : null;
  final wildcard = wildcardText == null ? null : parseIpv4(wildcardText);
  if (wildcard != null) {
    return (addr: _makeWildcard(ip, wildcard), next: start + 2);
  }
  final text = formatIpv4(ip);
  return (
    addr: AclAddress(
      kind: AclAddrKind.host,
      ip: ip,
      wildcard: 0,
      text: '$text/32',
      cidr: '$text/32',
    ),
    next: start + 1,
  );
}

bool _addressesOverlap(AclAddress a, AclAddress b) {
  final fixedA = (~a.wildcard) & 0xFFFFFFFF;
  final fixedB = (~b.wildcard) & 0xFFFFFFFF;
  return ((a.ip ^ b.ip) & fixedA & fixedB) == 0;
}

const List<String> _portOps = ['eq', 'neq', 'gt', 'lt', 'range'];

/// 解析多行 ACL 规则（Cisco 风格：permit|deny proto src dst [eq port]）。
AclParseResult parseAcl(String text) {
  final rules = <AclRule>[];
  final errors = <AclError>[];
  final lines = text.split(RegExp(r'\r?\n'));
  for (var index = 0; index < lines.length; index++) {
    final raw = lines[index].trim();
    if (raw.isEmpty || raw.startsWith('#') || raw.startsWith('!')) continue;
    final tokens = raw.split(RegExp(r'\s+'));
    final actionText = tokens[0].toLowerCase();
    if (actionText != 'permit' && actionText != 'deny') {
      errors.add(
        AclError(line: index + 1, raw: raw, messageKey: 'errRuleAction'),
      );
      continue;
    }
    final protocol = tokens.length > 1 ? tokens[1].toLowerCase() : '';
    if (protocol.isEmpty) {
      errors.add(
        AclError(line: index + 1, raw: raw, messageKey: 'errRuleProto'),
      );
      continue;
    }
    final srcParsed = _parseAddress(tokens, 2);
    if (srcParsed == null) {
      errors.add(AclError(line: index + 1, raw: raw, messageKey: 'errSrc'));
      continue;
    }
    final dstParsed = _parseAddress(tokens, srcParsed.next);
    if (dstParsed == null) {
      errors.add(AclError(line: index + 1, raw: raw, messageKey: 'errDst'));
      continue;
    }
    var cursor = dstParsed.next;
    String? portOp;
    String? port;
    final op = cursor < tokens.length ? tokens[cursor].toLowerCase() : '';
    if (_portOps.contains(op)) {
      portOp = op;
      if (op == 'range') {
        final p1 = cursor + 1 < tokens.length ? tokens[cursor + 1] : null;
        final p2 = cursor + 2 < tokens.length ? tokens[cursor + 2] : null;
        if (p1 == null || p2 == null) {
          errors.add(
            AclError(line: index + 1, raw: raw, messageKey: 'errRange'),
          );
          continue;
        }
        port = '$p1-$p2';
        cursor += 3;
      } else {
        final p = cursor + 1 < tokens.length ? tokens[cursor + 1] : null;
        if (p == null) {
          errors.add(
            AclError(
              line: index + 1,
              raw: raw,
              messageKey: 'errOpMissing',
              args: [op],
            ),
          );
          continue;
        }
        port = p;
        cursor += 2;
      }
    }
    if (cursor < tokens.length) {
      errors.add(
        AclError(
          line: index + 1,
          raw: raw,
          messageKey: 'errTrailing',
          args: [tokens.sublist(cursor).join(' ')],
        ),
      );
      continue;
    }
    rules.add(
      AclRule(
        line: index + 1,
        raw: raw,
        action: actionText == 'permit' ? AclAction.permit : AclAction.deny,
        protocol: protocol,
        src: srcParsed.addr,
        dst: dstParsed.addr,
        portOp: portOp,
        port: port,
      ),
    );
  }
  final conflicts = <AclConflict>[];
  for (var i = 0; i < rules.length; i++) {
    for (var j = i + 1; j < rules.length; j++) {
      final a = rules[i];
      final b = rules[j];
      if (a.action == b.action) continue;
      final protoMatch =
          a.protocol == b.protocol || a.protocol == 'ip' || b.protocol == 'ip';
      if (!protoMatch) continue;
      if (!_addressesOverlap(a.src, b.src) ||
          !_addressesOverlap(a.dst, b.dst)) {
        continue;
      }
      final aAnyPort = a.port == null && a.portOp == null;
      final bAnyPort = b.port == null && b.portOp == null;
      final portMatch =
          aAnyPort || bAnyPort || (a.port == b.port && a.portOp == b.portOp);
      if (!portMatch) continue;
      conflicts.add(
        AclConflict(a: a.line, b: b.line, reasonKey: 'conflictReason'),
      );
    }
  }
  return AclParseResult(rules: rules, errors: errors, conflicts: conflicts);
}

/// 生成 Cisco 与华为配置参考。
String buildAclConfig(List<AclRule> rules, String vendor) {
  if (rules.isEmpty) return '';
  if (vendor == 'cisco') {
    return rules
        .map(
          (rule) =>
              'access-list 100 ${rule.actionText} ${rule.protocol} '
              '${rule.src.text} ${rule.dst.text}'
              '${rule.portOp != null && rule.port != null ? ' ${rule.portOp} ${rule.port}' : ''}',
        )
        .join('\n');
  }
  final lines = <String>['acl number 3000'];
  for (var i = 0; i < rules.length; i++) {
    final rule = rules[i];
    final srcPart = rule.src.text == 'any'
        ? 'source any'
        : 'source ${rule.src.text.replaceFirst(RegExp(r'^host '), '')}';
    final dstPart = rule.dst.text == 'any'
        ? 'destination any'
        : 'destination ${rule.dst.text.replaceFirst(RegExp(r'^host '), '')}';
    final portPart = rule.portOp != null && rule.port != null
        ? ' destination-port ${rule.portOp} ${rule.port}'
        : '';
    lines.add(
      ' rule ${(i + 1) * 5} ${rule.actionText} ${rule.protocol} '
      '$srcPart $dstPart$portPart',
    );
  }
  return lines.join('\n');
}
