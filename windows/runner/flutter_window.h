#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/encodable_value.h>
#include <flutter/flutter_view_controller.h>
#include <flutter/method_channel.h>

#include <memory>
#include <string>

#include "tray_icon.h"
#include "win32_window.h"

// A window that does nothing but host a Flutter view.
class FlutterWindow : public Win32Window {
 public:
  // Creates a new FlutterWindow hosting a Flutter view running |project|.
  explicit FlutterWindow(const flutter::DartProject& project);
  virtual ~FlutterWindow();

 protected:
  // Win32Window:
  bool OnCreate() override;
  void OnDestroy() override;
  LRESULT MessageHandler(HWND window, UINT const message, WPARAM const wparam,
                         LPARAM const lparam) noexcept override;

 private:
  using MethodChannel = flutter::MethodChannel<flutter::EncodableValue>;
  using MethodCall = flutter::MethodCall<flutter::EncodableValue>;
  using MethodResult = flutter::MethodResult<flutter::EncodableValue>;

  // 处理 Dart 侧的托盘调用（tray_service.dart）。
  void HandleTrayCall(const std::string& method,
                      const flutter::EncodableValue* arguments,
                      std::unique_ptr<MethodResult> result);

  // The project to run.
  flutter::DartProject project_;

  // The Flutter instance hosted by this window.
  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;

  // 系统托盘图标；窗口隐藏后依然存活，直到进程退出。
  std::unique_ptr<TrayIcon> tray_;

  // 与 Dart 侧通信的通道（network_assistant/tray）。
  std::unique_ptr<MethodChannel> tray_channel_;
};

#endif  // RUNNER_FLUTTER_WINDOW_H_
