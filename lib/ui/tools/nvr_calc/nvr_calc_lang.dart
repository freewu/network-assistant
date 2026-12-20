import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「NVR 存储计算器」卡片的多语言文案。
const Map<AppLanguage, ToolText> kNvrCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('NVR 存储计算器', '按码率估算监控录像容量与所需硬盘数量'),
  AppLanguage.zhHant: ToolText('NVR 儲存計算器', '依碼率估算監控錄影容量與所需硬碟數量'),
  AppLanguage.en: ToolText(
    'NVR Storage Calculator',
    'Estimate surveillance recording capacity and disks from bitrate',
  ),
  AppLanguage.ja: ToolText('NVR ストレージ計算', 'ビットレートから録画容量と必要なディスク数を試算'),
  AppLanguage.es: ToolText(
    'Calculadora de almacenamiento NVR',
    'Estima la capacidad de grabación y discos según el bitrate',
  ),
};
