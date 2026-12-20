import 'dart:convert';
import 'dart:io' show gzip;

import 'package:flutter/services.dart' show rootBundle;

import 'mac_vendor.dart';

/// 内置 IEEE OUI 厂商库的懒加载入口。
///
/// 资产是 gzip 压缩的 TSV（约 1.9 MB → 解压 5 MB），只在打开「MAC 地址厂商」
/// 时读一次，之后全局复用；所有平台都随安装包离线携带，不发起网络请求。
class OuiStore {
  OuiStore._();

  static const String assetPath = 'assets/db/ieee_oui.tsv.gz';

  static MacVendorDatabase? _instance;
  static Future<MacVendorDatabase>? _opening;

  /// 打开（或复用）全局唯一的厂商库。
  static Future<MacVendorDatabase> instance() {
    final opened = _instance;
    if (opened != null) return Future<MacVendorDatabase>.value(opened);
    return _opening ??= _open();
  }

  static Future<MacVendorDatabase> _open() async {
    try {
      final data = await rootBundle.load(assetPath);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      final tsv = utf8.decode(gzip.decode(bytes));
      final database = MacVendorDatabase.fromTsv(tsv);
      _instance = database;
      return database;
    } finally {
      _opening = null;
    }
  }
}
