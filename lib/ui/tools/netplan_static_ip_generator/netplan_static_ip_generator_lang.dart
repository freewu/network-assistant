import '../../../l10n/app_language.dart';
import '../tool_info.dart';

const Map<AppLanguage, ToolText>
kNetplanStaticIpGeneratorLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'Netplan 静态 IP 配置生成',
    '表单化生成 Ubuntu / Debian Netplan YAML，支持多网卡、双栈、静态路由，并附校验与部署命令',
  ),
  AppLanguage.zhHant: ToolText(
    'Netplan 靜態 IP 設定產生器',
    '表單化產生 Ubuntu / Debian Netplan YAML，支援多網卡、雙棧、靜態路由，並附校驗與部署命令',
  ),
  AppLanguage.en: ToolText(
    'Netplan static IP generator',
    'Form-driven Ubuntu / Debian Netplan YAML with multi-NIC, dual-stack, static routes, validation and deploy commands',
  ),
  AppLanguage.ja: ToolText(
    'Netplan 静的 IP 設定ジェネレーター',
    'Ubuntu / Debian 向け Netplan YAML をフォームで生成。複数 NIC・デュアルスタック・静的ルートに対応',
  ),
  AppLanguage.es: ToolText(
    'Generador de IP estática Netplan',
    'Genera YAML de Netplan para Ubuntu / Debian con múltiples NIC, doble pila, rutas estáticas y comandos de despliegue',
  ),
};
