import '../../../services/net_types.dart';
import 'tool_localization.dart';

/// 把 [NetError] 译成当前语言的一句话；[pack] 用各工具自己的文案包
/// （联网类错误文案在 [kToolCommon] 里）。
String netErrorText(ToolStrings pack, NetError error) => switch (error.kind) {
  NetErrorKind.network => toolStr(pack, 'errNetwork'),
  NetErrorKind.timeout => toolStr(pack, 'errTimeout'),
  NetErrorKind.status => toolStrF(pack, 'errStatus', [error.detail ?? '']),
  NetErrorKind.unsupported => toolStr(pack, 'errUnsupported'),
  NetErrorKind.parse => toolStr(pack, 'errParse'),
};
