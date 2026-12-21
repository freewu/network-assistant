import 'package:flutter/material.dart';

import 'l10n/app_i18n.dart';
import 'l10n/app_language.dart';
import 'services/tray_service.dart';
import 'state/app_appearance.dart';
import 'state/settings_controller.dart';
import 'theme/app_theme.dart';
import 'ui/home_page.dart';

class NetworkAssistantApp extends StatefulWidget {
  const NetworkAssistantApp({super.key, this.settings});

  /// 测试可注入自定义设置（内存存储、固定主题）；为空时自建并读本地配置。
  final SettingsController? settings;

  @override
  State<NetworkAssistantApp> createState() => _NetworkAssistantAppState();
}

class _NetworkAssistantAppState extends State<NetworkAssistantApp>
    with WidgetsBindingObserver {
  late final SettingsController _settings =
      widget.settings ?? SettingsController();
  late final bool _ownsSettings = widget.settings == null;

  /// 上次真正应用到全局入口的配色与语言，用来判断是否需要通知其他页面。
  Brightness? _appliedBrightness;
  AppLanguage? _appliedLanguage;
  AppThemeMode? _appliedThemeMode;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    currentSettings = _settings;
    _settings.addListener(_onSettingsChanged);
    // 本地设置是异步读的：读完再重建一次即可，首帧用默认值。
    _settings.load().then((_) => _syncTray());
    // 用户可能在托盘菜单里改了设置，同步回设置并存盘。
    setTrayCloseToTrayHandler((value) {
      _settings.setCloseToTray(value);
    });
    setTrayLanguageHandler((code) {
      final language = AppLanguage.fromCode(code);
      if (language != null) _settings.setLanguage(language);
    });
    setTrayThemeModeHandler((code) {
      final mode = AppThemeMode.fromCode(code);
      if (mode != null) _settings.setThemeMode(mode);
    });
    _syncGlobals();
  }

  @override
  void dispose() {
    _settings.removeListener(_onSettingsChanged);
    WidgetsBinding.instance.removeObserver(this);
    if (currentSettings == _settings) currentSettings = null;
    if (_ownsSettings) _settings.dispose();
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    // 「跟随系统」时系统换了明暗要跟着换配色。
    if (_settings.themeMode == AppThemeMode.system) _refresh();
  }

  void _onSettingsChanged() => _refresh();

  /// 全局入口（[AppColors] / [t]）已经换成新值，通知已压栈的页面重建。
  ///
  /// 必须在重建自身之前自增，避免在 build 里改 notifier。
  void _refresh() {
    final palette = _settings.paletteFor(
      WidgetsBinding.instance.platformDispatcher.platformBrightness,
    );
    if (palette.brightness != _appliedBrightness ||
        _settings.language != _appliedLanguage ||
        _settings.themeMode != _appliedThemeMode) {
      _appliedBrightness = palette.brightness;
      _appliedLanguage = _settings.language;
      _appliedThemeMode = _settings.themeMode;
      AppColors.apply(palette);
      applyAppLanguage(_settings.language);
      appAppearanceRevision.value++;
      // 语言或展示模式变了，托盘菜单跟着换文案与选中状态。
      _syncTray();
    }
    if (mounted) setState(() {});
  }

  /// 把界面文案、语言 / 展示模式与「关闭时最小化到托盘」推给原生托盘
  /// （仅 Windows 生效）。
  void _syncTray() {
    if (!traySupported) return;
    final palette = _settings.paletteFor(
      WidgetsBinding.instance.platformDispatcher.platformBrightness,
    );
    initTray(
      labels: [
        t.trayShow,
        t.trayHide,
        t.settingsTrayCloseToTray,
        t.trayQuit,
        t.settingsLanguage,
        t.trayDisplayMode,
      ],
      closeToTray: _settings.closeToTray,
      language: _settings.language.code,
      languages: [
        for (final language in AppLanguage.values) language.nativeLabel,
      ],
      languageCodes: [for (final language in AppLanguage.values) language.code],
      themeMode: _settings.themeMode.code,
      themeModes: [t.themeSystem, t.themeLight, t.themeDark],
      themeModeCodes: [for (final mode in AppThemeMode.values) mode.code],
      isDark: palette.isDark,
    );
  }

  /// 首帧（以及未变化时）只切全局入口，不自增版本号。
  void _syncGlobals() {
    final palette = _settings.paletteFor(
      WidgetsBinding.instance.platformDispatcher.platformBrightness,
    );
    _appliedBrightness = palette.brightness;
    _appliedLanguage = _settings.language;
    _appliedThemeMode = _settings.themeMode;
    AppColors.apply(palette);
    applyAppLanguage(_settings.language);
  }

  @override
  Widget build(BuildContext context) {
    final palette = _settings.paletteFor(
      WidgetsBinding.instance.platformDispatcher.platformBrightness,
    );
    // 全应用的颜色与文案都从这两个全局入口读，重建前先切好。
    AppColors.apply(palette);
    applyAppLanguage(_settings.language);

    return MaterialApp(
      title: t.appTitle,
      debugShowCheckedModeBanner: false,
      locale: _settings.language.locale,
      theme: AppTheme.of(palette),
      home: HomePage(settings: _settings),
    );
  }
}
