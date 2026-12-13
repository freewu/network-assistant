import '../../../l10n/app_language.dart';
import '../widgets/tool_localization.dart';

/// 「IP 子网计算器」页的文案。
const ToolStrings kIpCalcStrings = <AppLanguage, Map<String, String>>{
  AppLanguage.zhHans: <String, String>{
    'input': '输入',
    'ipHint': '例如 192.168.1.10',
    'maskHint': '例如 24 或 255.255.255.0',
    'result': '计算结果',
    'hostRange': '可用主机范围',
    'addressClass': '地址类别',
    'addressBinary': '地址二进制',
    'maskBinary': '掩码二进制',
    'networkIsNetwork': '输入的地址就是网络地址',
    'networkIsBroadcast': '输入的地址是广播地址，不能分配给主机',
    'pointToPoint': '/31 点对点链路：两个地址都可作为主机地址',
    'singleHost': '/32 主机路由：只有一个地址',
  },
  AppLanguage.zhHant: <String, String>{
    'input': '輸入',
    'ipHint': '例如 192.168.1.10',
    'maskHint': '例如 24 或 255.255.255.0',
    'result': '計算結果',
    'hostRange': '可用主機範圍',
    'addressClass': '位址類別',
    'addressBinary': '位址二進位',
    'maskBinary': '遮罩二進位',
    'networkIsNetwork': '輸入的位址就是網路位址',
    'networkIsBroadcast': '輸入的位址是廣播位址，不能分配給主機',
    'pointToPoint': '/31 點對點鏈路：兩個位址都可作為主機位址',
    'singleHost': '/32 主機路由：只有一個位址',
  },
  AppLanguage.en: <String, String>{
    'input': 'Input',
    'ipHint': 'e.g. 192.168.1.10',
    'maskHint': 'e.g. 24 or 255.255.255.0',
    'result': 'Result',
    'hostRange': 'Usable host range',
    'addressClass': 'Address class',
    'addressBinary': 'Address in binary',
    'maskBinary': 'Mask in binary',
    'networkIsNetwork': 'The given address is the network address',
    'networkIsBroadcast':
        'The given address is the broadcast address and cannot be assigned',
    'pointToPoint': '/31 point-to-point: both addresses are usable',
    'singleHost': '/32 host route: a single address',
  },
};
