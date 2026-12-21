import 'app_language.dart';

/// 应用级文案（导航、设置、工具页外壳）。
///
/// 工具自己的文案放在各自目录的 `<tool>_lang.dart` / `<tool>_strings.dart` 里，
/// 见 `lib/ui/tools/<tool>/`。
abstract class AppStrings {
  const AppStrings();

  /// 当前语言对应的文案表。
  static AppStrings of(AppLanguage language) => switch (language) {
    AppLanguage.zhHans => const _ZhHansStrings(),
    AppLanguage.zhHant => const _ZhHantStrings(),
    AppLanguage.en => const _EnStrings(),
    AppLanguage.ja => const _JaStrings(),
    AppLanguage.es => const _EsStrings(),
  };

  String get appTitle;
  String get navCommands;
  String get navTools;
  String get navSettings;

  String get toolsTitle;
  String get toolsOffline;

  /// 「12 个应用」这类计数文案，[count] 为工具数量。
  String toolsCount(int count);

  /// 工具页搜索框的提示语。
  String get toolsSearchHint;

  /// 工具页分类下拉里「全部」的文案。
  String get toolsCategoryAll;

  /// 工具页搜索时的分区标题。
  String get toolsSearchResults;

  /// 搜索没有结果时的标题与说明。
  String get toolsSearchEmpty;
  String get toolsSearchEmptyHint;

  /// 搜索框里清空按钮的提示。
  String get toolsSearchClear;

  /// 工具页「置顶」分区的小标题。
  String get toolsPinned;

  /// 工具页「其他工具」分区的小标题。
  String get toolsOthers;

  /// 卡片右上角图钉的提示：置顶。
  String get toolPin;

  /// 卡片右上角图钉的提示：取消置顶。
  String get toolUnpin;

  /// 置顶已满时的提示，`{0}` 是当前上限。
  String toolPinLimit(int limit);

  /// 设置页「置顶设置」卡片标题。
  String get settingsPinned;

  /// 设置页「置顶数量」下拉框标签。
  String get settingsPinnedLimit;

  /// 设置页置顶卡片的说明。
  String get settingsPinnedHint;

  /// 「已置顶 2 / 3」。
  String pinnedCount(int count, int limit);

  String get settingsTitle;
  String get settingsSubtitle;
  String get settingsAppearance;
  String get themeSystem;
  String get themeLight;
  String get themeDark;
  String get settingsLanguage;
  String get settingsLanguageHint;

  /// 带 tab 的工具的默认标签页设置分组。
  String get settingsToolDefaults;
  String get settingsToolDefaultsHint;

  /// 设置卡片里「默认标签页」下拉框的标签。
  String get settingsDefaultTab;

  /// 系统托盘设置卡片（只有 Windows 桌面版显示）。
  String get settingsTray;
  String get settingsTrayCloseToTray;
  String get settingsTrayHint;

  /// 托盘右键菜单的文案。
  String get trayShow;
  String get trayHide;
  String get trayQuit;

  /// 托盘右键菜单里「展示模式」子菜单的标题。
  String get trayDisplayMode;

  String get settingsAbout;
  String get aboutDescription;
  String get aboutVersion;
  String get aboutRepo;
  String get aboutRepoAction;
  String get aboutLinkCopied;
  String get settingsFootnote;
}

class _ZhHansStrings extends AppStrings {
  const _ZhHansStrings();

  @override
  String get appTitle => '网工助手';
  @override
  String get navCommands => '命令';
  @override
  String get navTools => '工具';
  @override
  String get navSettings => '设置';
  @override
  String get toolsTitle => '工具';
  @override
  String get toolsOffline => '离线优先，☁ 标记的需要联网';
  @override
  String toolsCount(int count) => '$count 个应用';
  @override
  String get toolsSearchHint => '搜索工具名称或分类';
  @override
  String get toolsCategoryAll => '全部';
  @override
  String get toolsSearchResults => '搜索结果';
  @override
  String get toolsSearchEmpty => '没有匹配的工具';
  @override
  String get toolsSearchEmptyHint => '换个关键词试试，或者点右边的叉清空搜索框。';
  @override
  String get toolsSearchClear => '清空搜索';
  @override
  String get toolsPinned => '置顶工具';
  @override
  String get toolsOthers => '其他工具';
  @override
  String get toolPin => '置顶';
  @override
  String get toolUnpin => '取消置顶';
  @override
  String toolPinLimit(int limit) => '最多只能置顶 $limit 个工具，可在设置里调整';
  @override
  String get settingsPinned => '置顶设置';
  @override
  String get settingsPinnedLimit => '置顶数量';
  @override
  String get settingsPinnedHint =>
      '点工具或命令手册卡片右上角的图钉即可置顶或取消，置顶项排在各自页面最前面；上限由上面的数量决定。';
  @override
  String pinnedCount(int count, int limit) => '已置顶 $count / $limit';
  @override
  String get settingsTitle => '设置';
  @override
  String get settingsSubtitle => '外观与语言，只保存在本机';
  @override
  String get settingsAppearance => '外观';
  @override
  String get themeSystem => '跟随系统';
  @override
  String get themeLight => '浅色';
  @override
  String get themeDark => '深色';
  @override
  String get settingsLanguage => '语言';
  @override
  String get settingsLanguageHint => '界面文案立即切换；工具内部文案正在逐步补齐。';
  @override
  String get settingsToolDefaults => '工具默认值';
  @override
  String get settingsToolDefaultsHint => '打开工具时默认展示哪个标签页；每个工具各记一套。';
  @override
  String get settingsDefaultTab => '默认标签页';
  @override
  String get settingsTray => '系统托盘';
  @override
  String get settingsTrayCloseToTray => '关闭窗口时最小化到托盘';
  @override
  String get settingsTrayHint => '开着时点窗口的关闭按钮只收进托盘，程序继续在后台；要彻底退出请用托盘右键菜单的「退出」。';
  @override
  String get trayShow => '显示主窗口';
  @override
  String get trayHide => '隐藏到托盘';
  @override
  String get trayQuit => '退出';
  @override
  String get trayDisplayMode => '展示模式';
  @override
  String get settingsAbout => '关于';
  @override
  String get aboutDescription =>
      '子网计算、VLAN 规划、路由汇总等网络工程师常用工具，内置离线命令速查，绝大多数离线可用。';
  @override
  String get aboutVersion => '版本';
  @override
  String get aboutRepo => '开源地址';
  @override
  String get aboutRepoAction => '复制链接';
  @override
  String get aboutLinkCopied => '仓库链接已复制';
  @override
  String get settingsFootnote => '设置保存在本机，不会上传。';
}

class _ZhHantStrings extends AppStrings {
  const _ZhHantStrings();

  @override
  String get appTitle => '網工助手';
  @override
  String get navCommands => '命令';
  @override
  String get navTools => '工具';
  @override
  String get navSettings => '設定';
  @override
  String get toolsTitle => '工具';
  @override
  String get toolsOffline => '離線優先，☁ 標記的需要連網';
  @override
  String toolsCount(int count) => '$count 個應用';
  @override
  String get toolsSearchHint => '搜尋工具名稱或分類';
  @override
  String get toolsCategoryAll => '全部';
  @override
  String get toolsSearchResults => '搜尋結果';
  @override
  String get toolsSearchEmpty => '沒有符合的工具';
  @override
  String get toolsSearchEmptyHint => '換個關鍵字試試，或點右邊的叉清空搜尋框。';
  @override
  String get toolsSearchClear => '清空搜尋';
  @override
  String get toolsPinned => '置頂工具';
  @override
  String get toolsOthers => '其他工具';
  @override
  String get toolPin => '置頂';
  @override
  String get toolUnpin => '取消置頂';
  @override
  String toolPinLimit(int limit) => '最多只能置頂 $limit 個工具，可在設定裡調整';
  @override
  String get settingsPinned => '置頂設定';
  @override
  String get settingsPinnedLimit => '置頂數量';
  @override
  String get settingsPinnedHint =>
      '點工具或命令手冊卡片右上角的圖釘即可置頂或取消，置頂項排在各自頁面最前面；上限由上面的數量決定。';
  @override
  String pinnedCount(int count, int limit) => '已置頂 $count / $limit';
  @override
  String get settingsTitle => '設定';
  @override
  String get settingsSubtitle => '外觀與語言，只保存在本機';
  @override
  String get settingsAppearance => '外觀';
  @override
  String get themeSystem => '跟隨系統';
  @override
  String get themeLight => '淺色';
  @override
  String get themeDark => '深色';
  @override
  String get settingsLanguage => '語言';
  @override
  String get settingsLanguageHint => '介面文案立即切換；工具內部文案正在逐步補齊。';
  @override
  String get settingsToolDefaults => '工具預設值';
  @override
  String get settingsToolDefaultsHint => '開啟工具時預設展示哪個分頁；每個工具各記一套。';
  @override
  String get settingsDefaultTab => '預設分頁';
  @override
  String get settingsTray => '系統匣';
  @override
  String get settingsTrayCloseToTray => '關閉視窗時最小化到系統匣';
  @override
  String get settingsTrayHint =>
      '開啟時按視窗的關閉鈕只會收進系統匣，程式繼續在背景執行；要完全結束請用系統匣右鍵選單的「結束」。';
  @override
  String get trayShow => '顯示主視窗';
  @override
  String get trayHide => '收進系統匣';
  @override
  String get trayQuit => '結束';
  @override
  String get trayDisplayMode => '顯示模式';
  @override
  String get settingsAbout => '關於';
  @override
  String get aboutDescription =>
      '子網計算、VLAN 規劃、路由彙總等網路工程師常用工具，內建離線命令速查，絕大多數離線可用。';
  @override
  String get aboutVersion => '版本';
  @override
  String get aboutRepo => '開源位址';
  @override
  String get aboutRepoAction => '複製連結';
  @override
  String get aboutLinkCopied => '倉庫連結已複製';
  @override
  String get settingsFootnote => '設定保存在本機，不會上傳。';
}

class _EnStrings extends AppStrings {
  const _EnStrings();

  @override
  String get appTitle => 'Network Assistant';
  @override
  String get navCommands => 'Commands';
  @override
  String get navTools => 'Tools';
  @override
  String get navSettings => 'Settings';
  @override
  String get toolsTitle => 'Tools';
  @override
  String get toolsOffline => 'Offline first; ☁ needs a network';
  @override
  String toolsCount(int count) => count == 1 ? '1 app' : '$count apps';
  @override
  String get toolsSearchHint => 'Search tools or categories';
  @override
  String get toolsCategoryAll => 'All';
  @override
  String get toolsSearchResults => 'Results';
  @override
  String get toolsSearchEmpty => 'No matching tool';
  @override
  String get toolsSearchEmptyHint =>
      'Try another keyword, or tap the cross to clear the search box.';
  @override
  String get toolsSearchClear => 'Clear search';
  @override
  String get toolsPinned => 'Pinned';
  @override
  String get toolsOthers => 'Other tools';
  @override
  String get toolPin => 'Pin';
  @override
  String get toolUnpin => 'Unpin';
  @override
  String toolPinLimit(int limit) =>
      'You can pin at most $limit tools; change it in Settings';
  @override
  String get settingsPinned => 'Pin settings';
  @override
  String get settingsPinnedLimit => 'Pin limit';
  @override
  String get settingsPinnedHint =>
      'Tap the pin at the top-right of a tool or command handbook card to pin '
      'or unpin it. Pinned items come first on their page; the limit above '
      'applies to tools and handbooks separately.';
  @override
  String pinnedCount(int count, int limit) => 'Pinned $count / $limit';
  @override
  String get settingsTitle => 'Settings';
  @override
  String get settingsSubtitle => 'Appearance and language, stored locally';
  @override
  String get settingsAppearance => 'Appearance';
  @override
  String get themeSystem => 'System';
  @override
  String get themeLight => 'Light';
  @override
  String get themeDark => 'Dark';
  @override
  String get settingsLanguage => 'Language';
  @override
  String get settingsLanguageHint =>
      'UI text switches instantly; some tool internals are still catching up.';
  @override
  String get settingsToolDefaults => 'Tool defaults';
  @override
  String get settingsToolDefaultsHint =>
      'Which tab each tool opens on. Every tool keeps its own choice.';
  @override
  String get settingsDefaultTab => 'Default tab';
  @override
  String get settingsTray => 'System tray';
  @override
  String get settingsTrayCloseToTray => 'Minimize to the tray on close';
  @override
  String get settingsTrayHint =>
      'With this on, the close button only hides the window and the app keeps '
      'running. Use "Quit" in the tray menu to really exit.';
  @override
  String get trayShow => 'Show window';
  @override
  String get trayHide => 'Hide to tray';
  @override
  String get trayQuit => 'Quit';
  @override
  String get trayDisplayMode => 'Display mode';
  @override
  String get settingsAbout => 'About';
  @override
  String get aboutDescription =>
      'Subnet math, VLAN planning, route summarization and offline network command handbooks.';
  @override
  String get aboutVersion => 'Version';
  @override
  String get aboutRepo => 'Repository';
  @override
  String get aboutRepoAction => 'Copy link';
  @override
  String get aboutLinkCopied => 'Repository link copied';
  @override
  String get settingsFootnote => 'Settings stay on this device.';
}

class _JaStrings extends AppStrings {
  const _JaStrings();

  @override
  String get appTitle => 'ネットワーク助手';
  @override
  String get navCommands => 'コマンド';
  @override
  String get navTools => 'ツール';
  @override
  String get navSettings => '設定';
  @override
  String get toolsTitle => 'ツール';
  @override
  String get toolsOffline => 'オフライン優先、☁ はネットワーク必須';
  @override
  String toolsCount(int count) => '$count 個のアプリ';
  @override
  String get toolsSearchHint => 'ツール名やカテゴリを検索';
  @override
  String get toolsCategoryAll => 'すべて';
  @override
  String get toolsSearchResults => '検索結果';
  @override
  String get toolsSearchEmpty => '該当するツールがありません';
  @override
  String get toolsSearchEmptyHint => '別のキーワードを試すか、右の × で検索欄を空にしてください。';
  @override
  String get toolsSearchClear => '検索をクリア';
  @override
  String get toolsPinned => 'ピン留め';
  @override
  String get toolsOthers => 'その他のツール';
  @override
  String get toolPin => 'ピン留め';
  @override
  String get toolUnpin => 'ピン留めを解除';
  @override
  String toolPinLimit(int limit) => 'ピン留めできるのは $limit 個までです（設定で変更できます）';
  @override
  String get settingsPinned => 'ピン留め設定';
  @override
  String get settingsPinnedLimit => 'ピン留めの上限';
  @override
  String get settingsPinnedHint =>
      'ツールまたはコマンドマニュアルのカード右上のピンを押すとピン留め／解除できます。ピン留めした項目はそれぞれのページの先頭に並び、上限は上の数量が適用されます。';
  @override
  String pinnedCount(int count, int limit) => 'ピン留め $count / $limit';
  @override
  String get settingsTitle => '設定';
  @override
  String get settingsSubtitle => '外観と言語、この端末にのみ保存';
  @override
  String get settingsAppearance => '外観';
  @override
  String get themeSystem => 'システム';
  @override
  String get themeLight => 'ライト';
  @override
  String get themeDark => 'ダーク';
  @override
  String get settingsLanguage => '言語';
  @override
  String get settingsLanguageHint => 'UI の文言はすぐ切り替わります。ツール内部の文言は順次対応中です。';
  @override
  String get settingsToolDefaults => 'ツールの既定値';
  @override
  String get settingsToolDefaultsHint => 'ツールを開いたときに表示するタブを記憶します（ツールごと）。';
  @override
  String get settingsDefaultTab => '既定のタブ';
  @override
  String get settingsTray => 'システムトレイ';
  @override
  String get settingsTrayCloseToTray => '閉じるときはトレイに最小化';
  @override
  String get settingsTrayHint =>
      'オンにすると閉じるボタンはウインドウを隠すだけで、アプリはバックグラウンドで動き続けます。完全に終了するにはトレイメニューの「終了」を使ってください。';
  @override
  String get trayShow => 'ウインドウを表示';
  @override
  String get trayHide => 'トレイに隠す';
  @override
  String get trayQuit => '終了';
  @override
  String get trayDisplayMode => '表示モード';
  @override
  String get settingsAbout => 'このアプリについて';
  @override
  String get aboutDescription =>
      'サブネット計算、VLAN 設計、ルート集約など、ネットワークエンジニア向けのツール集。オフラインのコマンド早見表も内蔵しています。';
  @override
  String get aboutVersion => 'バージョン';
  @override
  String get aboutRepo => 'リポジトリ';
  @override
  String get aboutRepoAction => 'リンクをコピー';
  @override
  String get aboutLinkCopied => 'リポジトリのリンクをコピーしました';
  @override
  String get settingsFootnote => '設定は端末内にのみ保存されます。';
}

class _EsStrings extends AppStrings {
  const _EsStrings();

  @override
  String get appTitle => 'Asistente de Red';
  @override
  String get navCommands => 'Comandos';
  @override
  String get navTools => 'Herramientas';
  @override
  String get navSettings => 'Ajustes';
  @override
  String get toolsTitle => 'Herramientas';
  @override
  String get toolsOffline => 'Offline primero; ☁ requiere red';
  @override
  String toolsCount(int count) => count == 1 ? '1 app' : '$count apps';
  @override
  String get toolsSearchHint => 'Buscar herramientas o categorías';
  @override
  String get toolsCategoryAll => 'Todo';
  @override
  String get toolsSearchResults => 'Resultados';
  @override
  String get toolsSearchEmpty => 'Ninguna herramienta coincide';
  @override
  String get toolsSearchEmptyHint =>
      'Prueba con otra palabra clave o pulsa la cruz para vaciar el buscador.';
  @override
  String get toolsSearchClear => 'Limpiar búsqueda';
  @override
  String get toolsPinned => 'Fijadas';
  @override
  String get toolsOthers => 'Otras herramientas';
  @override
  String get toolPin => 'Fijar';
  @override
  String get toolUnpin => 'Quitar';
  @override
  String toolPinLimit(int limit) =>
      'Solo puedes fijar $limit herramientas; cámbialo en Ajustes';
  @override
  String get settingsPinned => 'Elementos fijados';
  @override
  String get settingsPinnedLimit => 'Límite de fijados';
  @override
  String get settingsPinnedHint =>
      'Pulsa la chincheta de la esquina de una tarjeta de herramienta o manual '
      'de comandos para fijarla o quitarla. Los elementos fijados aparecen '
      'primero en su página; el límite de arriba se aplica por separado a '
      'herramientas y manuales.';
  @override
  String pinnedCount(int count, int limit) => 'Fijadas $count / $limit';
  @override
  String get settingsTitle => 'Ajustes';
  @override
  String get settingsSubtitle => 'Aspecto e idioma, solo en este equipo';
  @override
  String get settingsAppearance => 'Aspecto';
  @override
  String get themeSystem => 'Sistema';
  @override
  String get themeLight => 'Claro';
  @override
  String get themeDark => 'Oscuro';
  @override
  String get settingsLanguage => 'Idioma';
  @override
  String get settingsLanguageHint =>
      'Los textos de la interfaz cambian al instante; los internos de las herramientas se están completando.';
  @override
  String get settingsToolDefaults => 'Valores por defecto';
  @override
  String get settingsToolDefaultsHint =>
      'Qué pestaña abre cada herramienta. Cada una guarda su elección.';
  @override
  String get settingsDefaultTab => 'Pestaña por defecto';
  @override
  String get settingsTray => 'Bandeja del sistema';
  @override
  String get settingsTrayCloseToTray => 'Minimizar a la bandeja al cerrar';
  @override
  String get settingsTrayHint =>
      'Con esto activado, cerrar la ventana solo la oculta y la aplicación sigue en segundo plano. Usa «Salir» en el menú de la bandeja para terminarla.';
  @override
  String get trayShow => 'Mostrar ventana';
  @override
  String get trayHide => 'Ocultar en la bandeja';
  @override
  String get trayQuit => 'Salir';
  @override
  String get trayDisplayMode => 'Modo de visualización';
  @override
  String get settingsAbout => 'Acerca de';
  @override
  String get aboutDescription =>
      'Cálculo de subredes, planificación de VLAN, sumarización de rutas y guías de comandos de red sin conexión.';
  @override
  String get aboutVersion => 'Versión';
  @override
  String get aboutRepo => 'Repositorio';
  @override
  String get aboutRepoAction => 'Copiar enlace';
  @override
  String get aboutLinkCopied => 'Enlace del repositorio copiado';
  @override
  String get settingsFootnote => 'Los ajustes se guardan solo en este equipo.';
}
