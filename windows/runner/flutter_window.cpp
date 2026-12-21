#include "flutter_window.h"

#include <flutter/standard_method_codec.h>
#include <windows.h>

#include <algorithm>
#include <optional>
#include <string>
#include <vector>

#include "flutter/generated_plugin_registrant.h"
#include "resource.h"

namespace {

// 通道名，与 lib/services/tray_service_io.dart 保持一致。
constexpr char kTrayChannelName[] = "network_assistant/tray";

// 从调用参数里取宽字符串列表（Dart 传的是 List<String>）。
std::wstring WideOf(const std::string& utf8) {
  if (utf8.empty()) {
    return std::wstring();
  }
  const int size = ::MultiByteToWideChar(CP_UTF8, 0, utf8.c_str(),
                                         static_cast<int>(utf8.size()),
                                         nullptr, 0);
  std::wstring wide(static_cast<size_t>(size), L'\0');
  ::MultiByteToWideChar(CP_UTF8, 0, utf8.c_str(), static_cast<int>(utf8.size()),
                        wide.data(), size);
  return wide;
}

// Dart 侧的文案是 String；取不到时用默认值。
std::wstring LabelOf(const std::vector<flutter::EncodableValue>& labels,
                     size_t index) {
  if (index >= labels.size()) {
    return std::wstring();
  }
  const auto* text = std::get_if<std::string>(&labels[index]);
  return text != nullptr ? WideOf(*text) : std::wstring();
}

// 从 init 参数 map 里取字段；不存在时返回 nullptr。
const flutter::EncodableValue* FieldOf(const flutter::EncodableMap& map,
                                       const char* key) {
  const auto it = map.find(flutter::EncodableValue(std::string(key)));
  return it == map.end() ? nullptr : &it->second;
}

std::vector<std::wstring> WideListOf(const flutter::EncodableValue* value) {
  std::vector<std::wstring> out;
  if (value == nullptr) {
    return out;
  }
  const auto* list = std::get_if<flutter::EncodableList>(value);
  if (list == nullptr) {
    return out;
  }
  for (const auto& item : *list) {
    if (const auto* text = std::get_if<std::string>(&item)) {
      out.push_back(WideOf(*text));
    }
  }
  return out;
}

std::vector<std::string> StringListOf(const flutter::EncodableValue* value) {
  std::vector<std::string> out;
  if (value == nullptr) {
    return out;
  }
  const auto* list = std::get_if<flutter::EncodableList>(value);
  if (list == nullptr) {
    return out;
  }
  for (const auto& item : *list) {
    if (const auto* text = std::get_if<std::string>(&item)) {
      out.push_back(*text);
    }
  }
  return out;
}

std::string StringOf(const flutter::EncodableValue* value) {
  if (value == nullptr) {
    return std::string();
  }
  const auto* text = std::get_if<std::string>(value);
  return text != nullptr ? *text : std::string();
}

// 按系统当前的小图标尺寸加载 RCDATA 图标，避免高分屏下直接拉伸糊掉。
HICON LoadTrayIcon(int resource_id) {
  const int width =
      std::max(16, static_cast<int>(::GetSystemMetrics(SM_CXSMICON)));
  const int height =
      std::max(16, static_cast<int>(::GetSystemMetrics(SM_CYSMICON)));
  return static_cast<HICON>(::LoadImageW(
      ::GetModuleHandleW(nullptr), MAKEINTRESOURCEW(resource_id), IMAGE_ICON,
      width, height, LR_DEFAULTCOLOR));
}

}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // 托盘图标：窗口最小化 / 关闭后程序留在托盘里，随时可以点开。
  tray_ = std::make_unique<TrayIcon>(GetHandle());
  tray_->SetOnCloseToTrayChanged([this](bool value) {
    if (tray_channel_) {
      tray_channel_->InvokeMethod(
          "closeToTrayChanged",
          std::make_unique<flutter::EncodableValue>(value));
    }
  });
  tray_->SetOnLanguageChanged([this](const std::string& code) {
    if (tray_channel_) {
      tray_channel_->InvokeMethod(
          "languageChanged",
          std::make_unique<flutter::EncodableValue>(code));
    }
  });
  tray_->SetOnThemeModeChanged([this](const std::string& code) {
    if (tray_channel_) {
      tray_channel_->InvokeMethod(
          "themeModeChanged",
          std::make_unique<flutter::EncodableValue>(code));
    }
  });
  HICON dark_icon = LoadTrayIcon(IDI_TRAY_ICON_DARK);
  HICON light_icon = LoadTrayIcon(IDI_TRAY_ICON_LIGHT);
  if (dark_icon == nullptr && light_icon == nullptr) {
    dark_icon = LoadTrayIcon(IDI_APP_ICON);
  }
  tray_->Add(dark_icon, light_icon, L"网工助手");

  // Dart 侧通过这个通道改菜单文案、同步「关闭时最小化到托盘」、主动退出。
  tray_channel_ = std::make_unique<MethodChannel>(
      flutter_controller_->engine()->messenger(), kTrayChannelName,
      &flutter::StandardMethodCodec::GetInstance());
  tray_channel_->SetMethodCallHandler(
      [this](const MethodCall& call, std::unique_ptr<MethodResult> result) {
        HandleTrayCall(call.method_name(), call.arguments(), std::move(result));
      });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::HandleTrayCall(const std::string& method,
                                   const flutter::EncodableValue* arguments,
                                   std::unique_ptr<MethodResult> result) {
  if (tray_ == nullptr) {
    result->Error("unavailable", "tray not ready");
    return;
  }

  if (method == "init") {
    const auto* map = arguments != nullptr
                          ? std::get_if<flutter::EncodableMap>(arguments)
                          : nullptr;
    if (map != nullptr) {
      if (const auto* labels = std::get_if<flutter::EncodableList>(
              FieldOf(*map, "labels"))) {
        const std::vector<flutter::EncodableValue> items(labels->begin(),
                                                         labels->end());
        tray_->SetLabels(LabelOf(items, 0), LabelOf(items, 1),
                         LabelOf(items, 2), LabelOf(items, 3),
                         LabelOf(items, 4), LabelOf(items, 5));
      }
      if (const auto* flag = std::get_if<bool>(FieldOf(*map, "closeToTray"))) {
        tray_->set_close_to_tray(*flag);
      }
      tray_->SetLanguageMenu(WideListOf(FieldOf(*map, "languages")),
                             StringListOf(FieldOf(*map, "languageCodes")),
                             StringOf(FieldOf(*map, "language")));
      tray_->SetThemeMenu(WideListOf(FieldOf(*map, "themeModes")),
                          StringListOf(FieldOf(*map, "themeModeCodes")),
                          StringOf(FieldOf(*map, "themeMode")));
      if (const auto* dark = std::get_if<bool>(FieldOf(*map, "isDark"))) {
        tray_->SetDarkMode(*dark);
      }
    }
    result->Success();
    return;
  }

  if (method == "setCloseToTray") {
    if (arguments != nullptr) {
      if (const auto* flag = std::get_if<bool>(arguments)) {
        tray_->set_close_to_tray(*flag);
      }
    }
    result->Success();
    return;
  }

  if (method == "quit") {
    tray_->Quit();
    result->Success();
    return;
  }

  result->NotImplemented();
}

void FlutterWindow::OnDestroy() {
  if (tray_) {
    tray_->Remove();
    tray_ = nullptr;
  }
  tray_channel_ = nullptr;
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // 托盘图标的鼠标事件：先自己处理，别交给 Flutter。
  if (message == TrayIcon::kCallbackMessage) {
    if (tray_) {
      tray_->HandleCallback(lparam);
    }
    return 0;
  }

  // 关窗口不退出，收进托盘；要退出走托盘菜单或 Dart 调 quit。
  if (message == WM_CLOSE && tray_ && tray_->close_to_tray()) {
    tray_->HideToTray();
    return 0;
  }

  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
