#include "tray_icon.h"

#include <cwchar>

namespace {

// 菜单命令 id（TrackPopupMenu 用 TPM_RETURNCMD，不会走 WM_COMMAND）。
constexpr UINT kMenuToggleWindow = 1;
constexpr UINT kMenuToggleCloseToTray = 2;
constexpr UINT kMenuQuit = 3;

constexpr UINT kTrayIconId = 1;

}  // namespace

TrayIcon::TrayIcon(HWND window) : window_(window) {}

TrayIcon::~TrayIcon() { Remove(); }

bool TrayIcon::Add(HICON icon, const std::wstring& tooltip) {
  NOTIFYICONDATAW data{};
  data.cbSize = sizeof(NOTIFYICONDATAW);
  data.hWnd = window_;
  data.uID = kTrayIconId;
  data.uFlags = NIF_ICON | NIF_MESSAGE | NIF_TIP;
  data.uCallbackMessage = kCallbackMessage;
  data.hIcon = icon != nullptr ? icon : ::LoadIconW(nullptr, IDI_APPLICATION);
  wcsncpy_s(data.szTip, sizeof(data.szTip) / sizeof(wchar_t), tooltip.c_str(),
            _TRUNCATE);
  added_ = ::Shell_NotifyIconW(NIM_ADD, &data) != FALSE;
  return added_;
}

void TrayIcon::Remove() {
  if (!added_) {
    return;
  }
  NOTIFYICONDATAW data{};
  data.cbSize = sizeof(NOTIFYICONDATAW);
  data.hWnd = window_;
  data.uID = kTrayIconId;
  ::Shell_NotifyIconW(NIM_DELETE, &data);
  added_ = false;
}

void TrayIcon::SetLabels(const std::wstring& show, const std::wstring& hide,
                         const std::wstring& close_to_tray,
                         const std::wstring& quit) {
  show_label_ = show;
  hide_label_ = hide;
  close_to_tray_label_ = close_to_tray;
  quit_label_ = quit;
}

void TrayIcon::HandleCallback(LPARAM lparam) {
  switch (LOWORD(lparam)) {
    case WM_LBUTTONUP:
    case WM_LBUTTONDBLCLK:
      Restore();
      break;
    case WM_RBUTTONUP:
    case WM_CONTEXTMENU:
      ShowMenu();
      break;
    default:
      break;
  }
}

void TrayIcon::Restore() {
  if (window_ == nullptr) {
    return;
  }
  if (::IsIconic(window_)) {
    ::ShowWindow(window_, SW_RESTORE);
  } else {
    ::ShowWindow(window_, SW_SHOW);
  }
  ::SetForegroundWindow(window_);
}

void TrayIcon::HideToTray() {
  if (window_ == nullptr) {
    return;
  }
  ::ShowWindow(window_, SW_HIDE);
  ShowBalloonOnce();
}

void TrayIcon::ShowBalloonOnce() {
  if (balloon_shown_ || !added_) {
    return;
  }
  balloon_shown_ = true;
  NOTIFYICONDATAW data{};
  data.cbSize = sizeof(NOTIFYICONDATAW);
  data.hWnd = window_;
  data.uID = kTrayIconId;
  data.uFlags = NIF_INFO;
  data.dwInfoFlags = NIIF_INFO;
  wcsncpy_s(data.szInfoTitle, sizeof(data.szInfoTitle) / sizeof(wchar_t),
            L"网工助手", _TRUNCATE);
  wcsncpy_s(data.szInfo, sizeof(data.szInfo) / sizeof(wchar_t),
            L"程序仍在后台运行：点击托盘图标可以重新打开，右键菜单里可以退出。",
            _TRUNCATE);
  ::Shell_NotifyIconW(NIM_MODIFY, &data);
}

void TrayIcon::ShowMenu() {
  if (window_ == nullptr) {
    return;
  }
  const bool visible = ::IsWindowVisible(window_) != FALSE;

  HMENU menu = ::CreatePopupMenu();
  if (menu == nullptr) {
    return;
  }
  ::AppendMenuW(menu, MF_STRING, kMenuToggleWindow,
                visible ? hide_label_.c_str() : show_label_.c_str());
  ::AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
  ::AppendMenuW(menu,
                MF_STRING | (close_to_tray_ ? MF_CHECKED : MF_UNCHECKED),
                kMenuToggleCloseToTray, close_to_tray_label_.c_str());
  ::AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
  ::AppendMenuW(menu, MF_STRING, kMenuQuit, quit_label_.c_str());

  // 必须先抢前台，否则点菜单外面收起时菜单会留在屏幕上。
  ::SetForegroundWindow(window_);
  POINT cursor{};
  ::GetCursorPos(&cursor);
  const UINT command = ::TrackPopupMenu(
      menu, TPM_RETURNCMD | TPM_RIGHTBUTTON | TPM_NONOTIFY, cursor.x,
      cursor.y, 0, window_, nullptr);
  ::DestroyMenu(menu);
  // 官方文档要求：菜单结束后给窗口补一个消息，让菜单彻底消失。
  ::PostMessageW(window_, WM_NULL, 0, 0);

  switch (command) {
    case kMenuToggleWindow:
      if (visible) {
        HideToTray();
      } else {
        Restore();
      }
      break;
    case kMenuToggleCloseToTray:
      close_to_tray_ = !close_to_tray_;
      if (on_close_to_tray_changed_) {
        on_close_to_tray_changed_(close_to_tray_);
      }
      break;
    case kMenuQuit:
      Quit();
      break;
    default:
      break;
  }
}

void TrayIcon::Quit() {
  if (window_ == nullptr) {
    return;
  }
  // 先关掉「隐藏到托盘」，让随后的 WM_CLOSE 走到真正的销毁流程。
  close_to_tray_ = false;
  ::PostMessageW(window_, WM_CLOSE, 0, 0);
}
