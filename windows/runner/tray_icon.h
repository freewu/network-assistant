#ifndef RUNNER_TRAY_ICON_H_
#define RUNNER_TRAY_ICON_H_

#include <windows.h>

#include <functional>
#include <string>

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

  // 添加托盘图标；|icon| 为空时退回系统默认图标。
  bool Add(HICON icon, const std::wstring& tooltip);

  // 移除托盘图标。
  void Remove();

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
                 const std::wstring& close_to_tray, const std::wstring& quit);

  // 在托盘菜单里切换「关闭时最小化到托盘」后回调（让 Dart 侧存盘）。
  void SetOnCloseToTrayChanged(std::function<void(bool)> callback) {
    on_close_to_tray_changed_ = std::move(callback);
  }

  // 退出应用：先关掉「隐藏到托盘」，再走正常的关窗流程。
  void Quit();

 private:
  void ShowMenu();
  void ShowBalloonOnce();

  HWND window_;  // 主窗口，托盘消息的接收者，不持有
  bool added_ = false;
  bool balloon_shown_ = false;
  bool close_to_tray_ = true;

  std::wstring show_label_ = L"显示主窗口";
  std::wstring hide_label_ = L"隐藏到托盘";
  std::wstring close_to_tray_label_ = L"关闭窗口时最小化到托盘";
  std::wstring quit_label_ = L"退出";

  std::function<void(bool)> on_close_to_tray_changed_;
};

#endif  // RUNNER_TRAY_ICON_H_
