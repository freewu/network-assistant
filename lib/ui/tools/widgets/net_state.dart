import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../services/net_client.dart';
import '../../../services/net_types.dart';
import '../../../theme/app_theme.dart';
import 'tool_localization.dart';

/// 联网工具页的公共状态：请求进行中 / 失败原因。
///
/// 用法：页面 `with AppAppearanceAware, NetToolStateMixin<XxxPage>`，
/// 请求写在 `runNet(() async { ... })` 里，异常自动转成 [netError]。
mixin NetToolStateMixin<T extends StatefulWidget> on State<T> {
  /// 是否有请求正在进行（按钮置灰 + 转圈）。
  bool netBusy = false;

  /// 上一次请求的失败原因，成功后清空。
  NetError? netError;

  /// 跑一段网络请求：维护 loading 与错误提示，异常不往外抛。
  Future<void> runNet(Future<void> Function() action) async {
    if (netBusy) return;
    setState(() {
      netBusy = true;
      netError = null;
    });
    try {
      await action();
    } on NetError catch (error) {
      if (mounted) setState(() => netError = error);
    } on FormatException catch (error) {
      if (mounted) {
        setState(() => netError = NetError(NetErrorKind.parse, error.message));
      }
    } finally {
      if (mounted) setState(() => netBusy = false);
    }
  }
}

/// 发一个 GET 并返回正文；非 2xx 当作 [NetErrorKind.status]。
Future<String> netGetBody(
  Uri uri, {
  Map<String, String> headers = const <String, String>{},
  Duration timeout = const Duration(seconds: 15),
}) async {
  final reply = await netGet(uri, headers: headers, timeout: timeout);
  if (!reply.ok) {
    throw NetError(NetErrorKind.status, '${reply.status}');
  }
  return reply.body;
}

/// 发一个 GET 并解成 JSON 对象。
Future<Map<String, Object?>> netGetJson(
  Uri uri, {
  Map<String, String> headers = const <String, String>{},
  Duration timeout = const Duration(seconds: 15),
}) async {
  final body = await netGetBody(uri, headers: headers, timeout: timeout);
  final decoded = jsonDecode(body);
  if (decoded is! Map<String, Object?>) {
    throw const NetError(NetErrorKind.parse);
  }
  return decoded;
}

/// 联网工具标题行右侧的「需要联网」小标。
class NeedNetworkBadge extends StatelessWidget {
  const NeedNetworkBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.cloud_queue_rounded, size: 12, color: AppColors.secondary),
        const SizedBox(width: 4),
        Text(
          toolStr(kToolCommon, 'needNetwork'),
          style: TextStyle(color: AppColors.secondary, fontSize: 10.5),
        ),
      ],
    );
  }
}
