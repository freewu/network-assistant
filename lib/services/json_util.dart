/// 解析 JSON 字段的小工具：接口字段缺失或类型不符时给出安全的默认值，
/// 避免各处 `as String` 崩在 null 上。
library;

/// 取字符串字段；数字转成字符串，其它一律空串。
String jsonString(Object? value) => switch (value) {
  final String text => text,
  final num number => '$number',
  _ => '',
};

/// 取小数；解析不出来返回 null。
double? jsonDouble(Object? value) => switch (value) {
  final num number => number.toDouble(),
  final String text => double.tryParse(text),
  _ => null,
};

/// 取对象数组，非数组时返回空表。
List<Map<String, Object?>> jsonObjects(Object? value) => <Map<String, Object?>>[
  if (value is List)
    for (final item in value)
      if (item is Map<String, Object?>) item,
];
