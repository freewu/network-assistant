import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「Docker daemon.json 生成器」卡片的多语言文案。
const Map<AppLanguage, ToolText>
kDockerDaemonJsonGeneratorLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'Docker daemon.json 生成器',
    '可视化生成 /etc/docker/daemon.json，覆盖数据目录、日志轮转、网络地址池、镜像源与安全选项，附校验与排障命令',
  ),
  AppLanguage.zhHant: ToolText(
    'Docker daemon.json 產生器',
    '視覺化產生 /etc/docker/daemon.json，涵蓋資料目錄、日誌輪替、網路位址池、鏡像來源與安全選項，附校驗與排錯命令',
  ),
  AppLanguage.en: ToolText(
    'Docker daemon.json generator',
    'Visually build /etc/docker/daemon.json covering data-root, log rotation, address pools, registry mirrors and security options, with validation and troubleshooting commands',
  ),
  AppLanguage.ja: ToolText(
    'Docker daemon.json ジェネレーター',
    'データルート・ログローテーション・アドレスプール・ミラー・セキュリティ項目を備えた /etc/docker/daemon.json を生成し、検証とトラブルシュートコマンドを出力',
  ),
  AppLanguage.es: ToolText(
    'Generador de Docker daemon.json',
    'Genera visualmente /etc/docker/daemon.json con data-root, rotación de logs, pools de direcciones, espejos y seguridad, más validación y comandos de diagnóstico',
  ),
};
