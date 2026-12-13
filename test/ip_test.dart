import 'package:flutter_test/flutter_test.dart';
import 'package:network_assistant/core/ipv4.dart';
import 'package:network_assistant/core/ipv6.dart';

void main() {
  group('IPv4 解析与格式化', () {
    test('解析合法地址', () {
      expect(parseIpv4('0.0.0.0'), 0);
      expect(parseIpv4('192.168.1.1'), 0xC0A80101);
      expect(parseIpv4('255.255.255.255'), 0xFFFFFFFF);
      expect(parseIpv4(' 10.0.0.1 '), 0x0A000001);
    });

    test('拒绝非法地址', () {
      for (final bad in [
        '',
        '10.0.0',
        '10.0.0.256',
        '10.0.0.-1',
        'a.b.c.d',
        '10.0.0.1.1',
        '10..0.1',
      ]) {
        expect(parseIpv4(bad), isNull, reason: bad);
        expect(isValidIpv4(bad), isFalse);
      }
    });

    test('格式化与二进制 / 十六进制', () {
      expect(formatIpv4(0xC0A80101), '192.168.1.1');
      expect(formatIpv4(0), '0.0.0.0');
      expect(ipv4Hex(0xC0A80101), '0xC0A80101');
      expect(ipv4BinaryGrouped(0xC0A80101).contains(' '), isTrue);
      expect(ipv4BinaryGrouped(0xC0A80101).contains('.'), isFalse);
      expect(ipv4Binary(0).split('.').length, 4);
    });

    test('地址分类', () {
      expect(ipv4Class(0x0A000001), 'A');
      expect(ipv4Class(0x80000001), 'B');
      expect(ipv4Class(0xC0A80101), 'C');
      expect(ipv4Class(0xE0000001), 'D');
      expect(ipv4Class(0xF0000001), 'E');
    });
  });

  group('掩码', () {
    test('前缀与掩码互转', () {
      expect(formatIpv4(maskForPrefix(24)), '255.255.255.0');
      expect(formatIpv4(maskForPrefix(0)), '0.0.0.0');
      expect(formatIpv4(maskForPrefix(32)), '255.255.255.255');
      expect(prefixForMaskValue(maskForPrefix(20)), 20);
      expect(wildcardForMask(maskForPrefix(24)), 255);
      expect(wildcardForMask(maskForPrefix(32)), 0);
    });

    test('连续性判断', () {
      expect(isContiguousMask(maskForPrefix(16)), isTrue);
      expect(isContiguousMask(0xFF00FF00), isFalse);
    });

    test('parseMask 接受多种写法', () {
      expect(parseMask('/24'), 24);
      expect(parseMask('24'), 24);
      expect(parseMask('255.255.255.0'), 24);
      expect(parseMask('255.0.255.0'), isNull);
      expect(parseMask('33'), isNull);
    });

    test('可用主机数', () {
      expect(usableHosts(24), 254);
      expect(usableHosts(30), 2);
      expect(usableHosts(31), greaterThanOrEqualTo(0));
      expect(totalAddresses(24), 256);
    });
  });

  group('CIDR', () {
    test('网络地址与广播地址', () {
      final cidr = parseCidr('192.168.1.130/25')!;
      expect(cidr.networkText, '192.168.1.128');
      expect(formatIpv4(cidr.broadcast), '192.168.1.255');
      expect(cidr.label, '192.168.1.128/25');
      expect(cidr.mask, maskForPrefix(25));
    });

    test('重叠判断', () {
      final a = parseCidr('10.0.0.0/24')!;
      final b = parseCidr('10.0.0.128/25')!;
      final c = parseCidr('10.0.1.0/24')!;
      expect(a.overlaps(b), isTrue);
      expect(b.overlaps(a), isTrue);
      expect(a.overlaps(c), isFalse);
      expect(a == parseCidr('10.0.0.9/24'), isTrue);
    });

    test('非法 CIDR', () {
      expect(parseCidr('10.0.0.1/33'), isNull);
      expect(parseCidr('10.0.0.1/'), isNull);
      expect(parseCidr('300.0.0.1/24'), isNull);
    });
  });

  group('IPv6', () {
    test('解析与压缩输出', () {
      expect(
        formatIpv6(parseIpv6('2001:0db8:0000:0000:0000:0000:0000:0001')!),
        '2001:db8::1',
      );
      expect(formatIpv6(parseIpv6('::')!), '::');
      expect(formatIpv6(parseIpv6('::1')!), '::1');
      expect(formatIpv6(parseIpv6('fe80::1%eth0')!), 'fe80::1');
      expect(formatIpv6(parseIpv6('[2001:db8::1]')!), '2001:db8::1');
    });

    test('完整写法与二进制', () {
      final groups = parseIpv6('2001:db8::1')!;
      expect(formatIpv6Full(groups), '2001:0db8:0000:0000:0000:0000:0000:0001');
      expect(formatIpv6Binary(groups).length, greaterThan(100));
    });

    test('内嵌 IPv4', () {
      final groups = parseIpv6('::ffff:192.168.1.1')!;
      expect(formatIpv6(groups), '::ffff:c0a8:101');
    });

    test('捕获非法输入', () {
      expect(parseIpv6('2001:db8::1::2'), isNull);
      expect(parseIpv6('gggg::1'), isNull);
      expect(parseIpv6('12345::1'), isNull);
    });

    test('网段与地址类型', () {
      final groups = parseIpv6('2001:db8:1:2:3:4:5:6')!;
      expect(formatIpv6(networkOfIpv6(groups, 64)), '2001:db8:1:2::');
      expect(ipv6MaskText(64), 'ffff:ffff:ffff:ffff:0000:0000:0000:0000');
      expect(ipv6MaskText(0), '0000:0000:0000:0000:0000:0000:0000:0000');
      expect(ipv6KindOf(parseIpv6('::1')!), Ipv6Kind.loopback);
      expect(ipv6KindOf(parseIpv6('::')!), Ipv6Kind.unspecified);
      expect(ipv6KindOf(parseIpv6('fe80::1')!), Ipv6Kind.linkLocal);
      expect(ipv6KindOf(parseIpv6('fc00::1')!), Ipv6Kind.uniqueLocal);
      expect(ipv6KindOf(parseIpv6('ff02::1')!), Ipv6Kind.multicast);
      expect(ipv6KindOf(parseIpv6('2001:db8::1')!), Ipv6Kind.documentation);
      expect(ipv6KindOf(parseIpv6('2400:3200::1')!), Ipv6Kind.globalUnicast);
      expect(ipv6SubnetCount(48, 56), 256);
    });
  });
}
