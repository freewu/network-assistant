#include "tray_icon.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <initializer_list>
#include <vector>

namespace {

// 菜单命令 id（TrackPopupMenu 用 TPM_RETURNCMD，不会走 WM_COMMAND）。
constexpr UINT kMenuToggleWindow = 1;
constexpr UINT kMenuToggleCloseToTray = 2;
constexpr UINT kMenuQuit = 3;
constexpr UINT kMenuLanguageBase = 100;
constexpr UINT kMenuThemeBase = 200;

constexpr UINT kTrayIconId = 1;

constexpr size_t kIconWindow = 0;
constexpr size_t kIconGlobe = 1;
constexpr size_t kIconContrast = 2;
constexpr size_t kIconTrayOff = 3;
constexpr size_t kIconTrayOn = 4;
constexpr size_t kIconPower = 5;

constexpr float kPi = 3.14159265358979323846f;

struct Point {
  float x;
  float y;
};

bool IsDarkColor(COLORREF color) {
  return static_cast<int>(GetRValue(color)) +
             static_cast<int>(GetGValue(color)) +
             static_cast<int>(GetBValue(color)) <
         384;
}

// 1bpp 单色图标画布：用归一化坐标描述简单图形，逐像素采样后写入 DIB。
// SetMenuItemBitmaps 直接按调色板绘制位图，不会自动按菜单文字颜色着色，
// 所以按系统菜单明暗写入背景色 / 前景色，浅色菜单白底黑线、深色菜单深底白线。
class MaskCanvas {
 public:
  explicit MaskCanvas(int size) : size_(size), ink_(size * size, false) {}

  void Line(float x0, float y0, float x1, float y1, float width) {
    const float half = width * 0.5f;
    const float dx = x1 - x0;
    const float dy = y1 - y0;
    const float length_sq = dx * dx + dy * dy;
    for (int y = 0; y < size_; ++y) {
      for (int x = 0; x < size_; ++x) {
        const float px = (static_cast<float>(x) + 0.5f) / size_;
        const float py = (static_cast<float>(y) + 0.5f) / size_;
        float t = 0.0f;
        if (length_sq > 0.0f) {
          t = ((px - x0) * dx + (py - y0) * dy) / length_sq;
          t = std::max(0.0f, std::min(1.0f, t));
        }
        const float cx = x0 + t * dx;
        const float cy = y0 + t * dy;
        const float ddx = px - cx;
        const float ddy = py - cy;
        if (ddx * ddx + ddy * ddy <= half * half) {
          Ink(x, y);
        }
      }
    }
  }

  void Polyline(std::initializer_list<Point> points, float width) {
    const Point* prev = nullptr;
    for (const Point& point : points) {
      if (prev != nullptr) {
        Line(prev->x, prev->y, point.x, point.y, width);
      }
      prev = &point;
    }
  }

  void Polyline(const std::vector<Point>& points, float width) {
    for (size_t i = 1; i < points.size(); ++i) {
      Line(points[i - 1].x, points[i - 1].y, points[i].x, points[i].y,
           width);
    }
  }

  void Circle(float cx, float cy, float radius, float width) {
    const float half = width * 0.5f;
    for (int y = 0; y < size_; ++y) {
      for (int x = 0; x < size_; ++x) {
        const float px = (static_cast<float>(x) + 0.5f) / size_;
        const float py = (static_cast<float>(y) + 0.5f) / size_;
        const float dx = px - cx;
        const float dy = py - cy;
        const float d = std::sqrt(dx * dx + dy * dy);
        if (std::fabs(d - radius) <= half) {
          Ink(x, y);
        }
      }
    }
  }

  void Arc(float cx, float cy, float radius, float start, float end,
           float width) {
    const int steps = 72;
    std::vector<Point> points;
    points.reserve(steps + 1);
    for (int i = 0; i <= steps; ++i) {
      const float t = static_cast<float>(i) / steps;
      const float angle = start + (end - start) * t;
      points.push_back({cx + radius * std::cos(angle),
                        cy + radius * std::sin(angle)});
    }
    Polyline(points, width);
  }

  void Ellipse(float cx, float cy, float rx, float ry, float width) {
    const int steps = 72;
    std::vector<Point> points;
    points.reserve(steps + 1);
    for (int i = 0; i <= steps; ++i) {
      const float angle = 2.0f * kPi * static_cast<float>(i) / steps;
      points.push_back(
          {cx + rx * std::cos(angle), cy + ry * std::sin(angle)});
    }
    Polyline(points, width);
  }

  void FillCircleRight(float cx, float cy, float radius) {
    for (int y = 0; y < size_; ++y) {
      for (int x = 0; x < size_; ++x) {
        const float px = (static_cast<float>(x) + 0.5f) / size_;
        const float py = (static_cast<float>(y) + 0.5f) / size_;
        const float dx = px - cx;
        const float dy = py - cy;
        if (px >= cx && dx * dx + dy * dy <= radius * radius) {
          Ink(x, y);
        }
      }
    }
  }

  HBITMAP ToBitmap(COLORREF menu_color) const {
    struct {
      BITMAPINFOHEADER header;
      RGBQUAD colors[2];
    } info{};
    info.header.biSize = sizeof(BITMAPINFOHEADER);
    info.header.biWidth = size_;
    // 负高度表示自上而下，和采样时 y 轴方向一致。
    info.header.biHeight = -size_;
    info.header.biPlanes = 1;
    info.header.biBitCount = 1;
    info.header.biCompression = BI_RGB;
    const int stride = ((size_ + 31) / 32) * 4;
    info.header.biSizeImage = static_cast<DWORD>(stride * size_);
    if (IsDarkColor(menu_color)) {
      info.colors[0].rgbBlue = GetBValue(menu_color);
      info.colors[0].rgbGreen = GetGValue(menu_color);
      info.colors[0].rgbRed = GetRValue(menu_color);
      info.colors[0].rgbReserved = 0;
      info.colors[1] = RGBQUAD{255, 255, 255, 0};
    } else {
      // 浅色菜单底色接近纯白，避免 1bpp 位图在菜单里留下灰色方框。
      info.colors[0] = RGBQUAD{255, 255, 255, 0};
      info.colors[1] = RGBQUAD{0, 0, 0, 0};
    }

    HDC screen = ::GetDC(nullptr);
    void* bits = nullptr;
    HBITMAP bitmap = ::CreateDIBSection(
        screen, reinterpret_cast<BITMAPINFO*>(&info), DIB_RGB_COLORS, &bits,
        nullptr, 0);
    ::ReleaseDC(nullptr, screen);
    if (bitmap == nullptr || bits == nullptr) {
      if (bitmap != nullptr) {
        ::DeleteObject(bitmap);
      }
      return nullptr;
    }

    auto* bytes = static_cast<uint8_t*>(bits);
    std::memset(bytes, 0, static_cast<size_t>(stride) * size_);
    for (int y = 0; y < size_; ++y) {
      for (int x = 0; x < size_; ++x) {
        if (ink_[static_cast<size_t>(y) * size_ + x]) {
          bytes[y * stride + x / 8] |= static_cast<uint8_t>(0x80u >> (x % 8));
        }
      }
    }
    return bitmap;
  }

 private:
  void Ink(int x, int y) { ink_[static_cast<size_t>(y) * size_ + x] = true; }

  int size_;
  std::vector<bool> ink_;
};

void DrawMenuIcon(size_t index, MaskCanvas* canvas) {
  constexpr float stroke = 0.105f;
  constexpr float thin = 0.085f;
  switch (index) {
    case kIconWindow:
      // 应用窗口：外框 + 标题栏分隔线。
      canvas->Polyline({{0.16f, 0.22f},
                        {0.84f, 0.22f},
                        {0.84f, 0.78f},
                        {0.16f, 0.78f},
                        {0.16f, 0.22f}},
                       stroke);
      canvas->Line(0.16f, 0.38f, 0.84f, 0.38f, thin);
      break;
    case kIconGlobe:
      // 语言：地球（圆 + 经线椭圆 + 赤道）。
      canvas->Circle(0.5f, 0.5f, 0.32f, thin);
      canvas->Line(0.18f, 0.5f, 0.82f, 0.5f, thin);
      canvas->Ellipse(0.5f, 0.5f, 0.16f, 0.32f, thin);
      break;
    case kIconContrast:
      // 展示模式：明暗各半的圆。
      canvas->Circle(0.5f, 0.5f, 0.32f, thin);
      canvas->FillCircleRight(0.5f, 0.5f, 0.29f);
      break;
    case kIconTrayOff:
      // 关闭时最小化到托盘（未开启）：收进托盘的向下箭头。
      canvas->Polyline(
          {{0.15f, 0.56f}, {0.21f, 0.80f}, {0.79f, 0.80f}, {0.85f, 0.56f}},
          stroke);
      canvas->Line(0.5f, 0.12f, 0.5f, 0.50f, stroke);
      canvas->Polyline({{0.35f, 0.36f}, {0.5f, 0.51f}, {0.65f, 0.36f}},
                       stroke);
      break;
    case kIconTrayOn:
      // 已开启：托盘里打勾。
      canvas->Polyline(
          {{0.15f, 0.56f}, {0.21f, 0.80f}, {0.79f, 0.80f}, {0.85f, 0.56f}},
          stroke);
      canvas->Polyline({{0.32f, 0.45f}, {0.45f, 0.58f}, {0.69f, 0.28f}},
                       stroke);
      break;
    case kIconPower:
      // 退出：电源图标（缺口圆环 + 竖线）。
      canvas->Arc(0.5f, 0.53f, 0.30f, -kPi / 2.0f + 0.55f,
                  3.0f * kPi / 2.0f - 0.55f, thin);
      canvas->Line(0.5f, 0.12f, 0.5f, 0.50f, stroke);
      break;
    default:
      break;
  }
}

void ApplyMenuBitmap(HMENU menu, UINT command, HBITMAP bitmap) {
  if (bitmap != nullptr) {
    ::SetMenuItemBitmaps(menu, command, MF_BYCOMMAND, bitmap, bitmap);
  }
}

void ApplyMenuBitmapAt(HMENU menu, UINT position, HBITMAP bitmap) {
  if (bitmap != nullptr) {
    ::SetMenuItemBitmaps(menu, position, MF_BYPOSITION, bitmap, bitmap);
  }
}

}  // namespace

TrayIcon::TrayIcon(HWND window) : window_(window) {}

TrayIcon::~TrayIcon() {
  Remove();
  DestroyMenuIcons();
  if (dark_icon_ != nullptr) {
    ::DestroyIcon(dark_icon_);
    dark_icon_ = nullptr;
  }
  if (light_icon_ != nullptr) {
    ::DestroyIcon(light_icon_);
    light_icon_ = nullptr;
  }
}

HICON TrayIcon::CurrentIcon() const {
  if (is_dark_) {
    return dark_icon_ != nullptr ? dark_icon_ : light_icon_;
  }
  return light_icon_ != nullptr ? light_icon_ : dark_icon_;
}

bool TrayIcon::Add(HICON dark_icon, HICON light_icon,
                   const std::wstring& tooltip) {
  dark_icon_ = dark_icon;
  light_icon_ = light_icon;
  NOTIFYICONDATAW data{};
  data.cbSize = sizeof(NOTIFYICONDATAW);
  data.hWnd = window_;
  data.uID = kTrayIconId;
  data.uFlags = NIF_ICON | NIF_MESSAGE | NIF_TIP;
  data.uCallbackMessage = kCallbackMessage;
  data.hIcon = CurrentIcon();
  if (data.hIcon == nullptr) {
    data.hIcon = ::LoadIconW(nullptr, IDI_APPLICATION);
  }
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

void TrayIcon::SetDarkMode(bool dark) {
  if (is_dark_ == dark) {
    return;
  }
  is_dark_ = dark;
  UpdateIcon();
}

void TrayIcon::UpdateIcon() {
  if (!added_) {
    return;
  }
  NOTIFYICONDATAW data{};
  data.cbSize = sizeof(NOTIFYICONDATAW);
  data.hWnd = window_;
  data.uID = kTrayIconId;
  data.uFlags = NIF_ICON;
  data.hIcon = CurrentIcon();
  if (data.hIcon == nullptr) {
    data.hIcon = ::LoadIconW(nullptr, IDI_APPLICATION);
  }
  ::Shell_NotifyIconW(NIM_MODIFY, &data);
}

void TrayIcon::EnsureMenuIcons() {
  const COLORREF menu_color = ::GetSysColor(COLOR_MENU);
  if (menu_icons_[0] != nullptr) {
    if (menu_color == menu_color_) {
      return;
    }
    DestroyMenuIcons();
  }
  menu_color_ = menu_color;
  const int size =
      std::max(16, static_cast<int>(::GetSystemMetrics(SM_CXSMICON)));
  for (size_t i = 0; i < kMenuIconCount; ++i) {
    MaskCanvas canvas(size);
    DrawMenuIcon(i, &canvas);
    menu_icons_[i] = canvas.ToBitmap(menu_color_);
  }
}

void TrayIcon::DestroyMenuIcons() {
  for (HBITMAP& bitmap : menu_icons_) {
    if (bitmap != nullptr) {
      ::DeleteObject(bitmap);
      bitmap = nullptr;
    }
  }
}

void TrayIcon::SetLabels(const std::wstring& show, const std::wstring& hide,
                         const std::wstring& close_to_tray,
                         const std::wstring& quit,
                         const std::wstring& language,
                         const std::wstring& display_mode) {
  show_label_ = show;
  hide_label_ = hide;
  close_to_tray_label_ = close_to_tray;
  quit_label_ = quit;
  language_label_ = language;
  display_mode_label_ = display_mode;
}

void TrayIcon::SetLanguageMenu(const std::vector<std::wstring>& labels,
                               const std::vector<std::string>& codes,
                               const std::string& current) {
  language_labels_ = labels;
  language_codes_ = codes;
  language_ = current;
}

void TrayIcon::SetThemeMenu(const std::vector<std::wstring>& labels,
                            const std::vector<std::string>& codes,
                            const std::string& current) {
  theme_labels_ = labels;
  theme_codes_ = codes;
  theme_mode_ = current;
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
  EnsureMenuIcons();
  const bool visible = ::IsWindowVisible(window_) != FALSE;

  HMENU menu = ::CreatePopupMenu();
  if (menu == nullptr) {
    return;
  }
  ::AppendMenuW(menu, MF_STRING, kMenuToggleWindow,
                visible ? hide_label_.c_str() : show_label_.c_str());
  ApplyMenuBitmap(menu, kMenuToggleWindow, menu_icons_[kIconWindow]);
  ::AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
  if (!language_labels_.empty()) {
    HMENU language_menu = ::CreatePopupMenu();
    if (language_menu != nullptr) {
      for (size_t i = 0; i < language_labels_.size(); ++i) {
        const UINT flags =
            MF_STRING | ((i < language_codes_.size() &&
                          language_codes_[i] == language_)
                             ? MF_CHECKED
                             : MF_UNCHECKED);
        ::AppendMenuW(language_menu, flags,
                      kMenuLanguageBase + static_cast<UINT>(i),
                      language_labels_[i].c_str());
      }
      ::AppendMenuW(menu, MF_POPUP,
                    reinterpret_cast<UINT_PTR>(language_menu),
                    language_label_.c_str());
      ApplyMenuBitmapAt(
          menu, static_cast<UINT>(::GetMenuItemCount(menu) - 1),
          menu_icons_[kIconGlobe]);
    }
  }
  if (!theme_labels_.empty()) {
    HMENU theme_menu = ::CreatePopupMenu();
    if (theme_menu != nullptr) {
      for (size_t i = 0; i < theme_labels_.size(); ++i) {
        const UINT flags =
            MF_STRING |
            ((i < theme_codes_.size() && theme_codes_[i] == theme_mode_)
                 ? MF_CHECKED
                 : MF_UNCHECKED);
        ::AppendMenuW(theme_menu, flags,
                      kMenuThemeBase + static_cast<UINT>(i),
                      theme_labels_[i].c_str());
      }
      ::AppendMenuW(menu, MF_POPUP, reinterpret_cast<UINT_PTR>(theme_menu),
                    display_mode_label_.c_str());
      ApplyMenuBitmapAt(
          menu, static_cast<UINT>(::GetMenuItemCount(menu) - 1),
          menu_icons_[kIconContrast]);
    }
  }
  ::AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
  ::AppendMenuW(menu,
                MF_STRING | (close_to_tray_ ? MF_CHECKED : MF_UNCHECKED),
                kMenuToggleCloseToTray, close_to_tray_label_.c_str());
  // 可勾选项：未开启显示托盘箭头，开启显示托盘里的勾，保留开关状态提示。
  ::SetMenuItemBitmaps(menu, kMenuToggleCloseToTray, MF_BYCOMMAND,
                       menu_icons_[kIconTrayOff], menu_icons_[kIconTrayOn]);
  ::AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
  ::AppendMenuW(menu, MF_STRING, kMenuQuit, quit_label_.c_str());
  ApplyMenuBitmap(menu, kMenuQuit, menu_icons_[kIconPower]);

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

  if (command >= kMenuLanguageBase &&
      command < kMenuLanguageBase + language_codes_.size()) {
    const size_t index = command - kMenuLanguageBase;
    const std::string& code = language_codes_[index];
    if (code != language_) {
      language_ = code;
      if (on_language_changed_) {
        on_language_changed_(code);
      }
    }
    return;
  }
  if (command >= kMenuThemeBase &&
      command < kMenuThemeBase + theme_codes_.size()) {
    const size_t index = command - kMenuThemeBase;
    const std::string& code = theme_codes_[index];
    if (code != theme_mode_) {
      theme_mode_ = code;
      if (on_theme_mode_changed_) {
        on_theme_mode_changed_(code);
      }
    }
    return;
  }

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
