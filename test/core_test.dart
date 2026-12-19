import 'package:flutter_test/flutter_test.dart';
import 'package:network_assistant/core/number_format.dart';
import 'package:network_assistant/core/template.dart';

void main() {
  group('数字格式化', () {
    test('去除浮点噪声', () {
      expect(formatNumber(0.1 + 0.2), '0.3');
      expect(formatNumber(1 / 3), '0.333333333333');
      expect(formatNumber(2), '2');
      expect(formatNumber(-0.0), '0');
    });

    test('科学计数法', () {
      expect(formatNumber(1.5e20), '1.5e20');
      expect(formatNumber(1.2e-12), '1.2e-12');
      expect(formatNumber(double.infinity), '∞');
      expect(formatNumber(double.nan), 'NaN');
    });
  });

  group('模板占位符', () {
    test('按位置替换并保留未知占位符', () {
      expect(fill('{0} 部手册 · {1} 条命令', [32, 4121]), '32 部手册 · 4121 条命令');
      expect(fill('{0} {1}', ['只有参数']), '{0} {1}'.replaceFirst('{0}', '只有参数'));
    });
  });
}
