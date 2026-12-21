#ifndef RUNNER_TRAY_ICON_H_
#define RUNNER_TRAY_ICON_H_

#include <windows.h>

#include <array>
#include <functional>
#include <string>
#include <vector>

// 系统托盘（任务栏通知区）图标。
//
// 托盘回调消息直接发给主窗口，由 FlutterWindow::MessageHandler 转进来，
// 所以这里不需要另开窗口类；主窗口隐藏后依然能收到鼠标消息。
class TrayIcon {
 public:
  // 托盘回调消息（WM_APP 段，避开 Flutter 与插件已用的值）。
  static constexpr UINT kCallbackMessage = WM_APP + 3;

  explicit TrayIcon(HWND window);
  ~TrayIcon();

  // 添加托盘图标：|dark_icon| / |light_icon| 对应深色 / 浅色展示模式，
  // 两个都为空时退回系统默认图标。
  bool Add(HICON dark_icon, HICON light_icon, const std::wstring& tooltip);

  // 移除托盘图标。
  void Remove();

  // 按设置里的展示模式切换托盘图标（system 模式由 Dart 算好明暗再传进来）。
  void SetDarkMode(bool dark);

  // 处理托盘回调消息（|lparam| 是鼠标事件）。
  void HandleCallback(LPARAM lparam);

  // 从托盘恢复窗口并激活。
  void Restore();

  // 隐藏到托盘（第一次隐藏时弹一个气泡提示）。
  void HideToTray();

  // 关窗口时隐藏到托盘而不是退出。
  bool close_to_tray() const { return close_to_tray_; }
  void set_close_to_tray(bool value) { close_to_tray_ = value; }

  // 菜单文案；Dart 侧按界面语言传进来。
  void SetLabels(const std::wstring& show, const std::wstring& hide,
                 const std::wstring& close_to_tray, const std::wstring& quit,
                 const std::wstring& language,
                 const std::wstring& display_mode);

  // 语言子菜单：标签与代码一一对应，|current| 是当前语言代码。
  void SetLanguageMenu(const std::vector<std::wstring>& labels,
                       const std::vector<std::string>& codes,
                       const std::string& current);

  // 展示模式子菜单：标签与代码一一对应，|current| 是当前模式代码。
  void SetThemeMenu(const std::vector<std::wstring>& labels,
                    const std::vector<std::string>& codes,
                    const std::string& current);

  // 在托盘菜单里切换「关闭时最小化到托盘」后回调（让 Dart 侧存盘）。
  void SetOnCloseToTrayChanged(std::function<void(bool)> callback) {
    on_close_to_tray_changed_ = std::move(callback);
  }

  // 在托盘菜单里切换语言 / 展示模式后回调（传语言或模式代码）。
  void SetOnLanguageChanged(std::function<void(const std::string&)> callback) {
    on_language_changed_ = std::move(callback);
  }
  void SetOnThemeModeChanged(std::function<void(const std::string&)> callback) {
    on_theme_mode_changed_ = std::move(callback);
  }

  // 退出应用：先关掉「隐藏到托盘」，再走正常的关窗流程。
  void Quit();

 private:
  static constexpr size_t kMenuIconCount = 6;

  void ShowMenu();
  void ShowBalloonOnce();
  void UpdateIcon();
  void EnsureMenuIcons();
  void DestroyMenuIcons();
  HICON CurrentIcon() const;

  HWND window_;  // 主窗口，托盘消息的接收者，不持有
  bool added_ = false;
  bool balloon_shown_ = false;
  bool close_to_tray_ = true;

  // 托盘图标（由 FlutterWindow 用 LoadImageW 加载，归本对象释放）。
  HICON dark_icon_ = nullptr;
  HICON light_icon_ = nullptr;
  bool is_dark_ = true;

  // 托盘菜单项图标（1bpp 位图，背景 / 前景色跟随系统菜单明暗）。
  std::array<HBITMAP, kMenuIconCount> menu_icons_{};
  COLORREF menu_color_ = 0;

  std::wstring show_label_ = L"显示主窗口";
  std::wstring hide_label_ = L"隐藏到托盘";
  std::wstring close_to_tray_label_ = L"关闭窗口时最小化到托盘";
  std::wstring quit_label_ = L"退出";
  std::wstring language_label_ = L"语言";
  std::wstring display_mode_label_ = L"展示模式";

  std::vector<std::wstring> language_labels_;
  std::vector<std::string> language_codes_;
  std::string language_ = "zh-Hans";
  std::vector<std::wstring> theme_labels_;
  std::vector<std::string> theme_codes_;
  std::string theme_mode_ = "system";

  std::function<void(bool)> on_close_to_tray_changed_;
  std::function<void(const std::string&)> on_language_changed_;
  std::function<void(const std::string&)> on_theme_mode_changed_;
};

#endif  // RUNNER_TRAY_ICON_H_
