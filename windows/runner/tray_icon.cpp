#include "tray_icon.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <initializer_list>
#include <vector>

namespace {

// 菜单命令 id（TrackPopupMenu 用 TPM_RETURNCMD，不会走 WM_COMMAND）。
constexpr UINT kMenuToggleWindow = 1;
constexpr UINT kMenuQuit = 3;
constexpr UINT kMenuLanguageBase = 100;
constexpr UINT kMenuThemeBase = 200;

constexpr UINT kTrayIconId = 1;

// 菜单图标索引，对应 DrawMenuIcon 的分支。
constexpr int kIconWindow = 0;
constexpr int kIconGlobe = 1;
constexpr int kIconContrast = 2;
constexpr int kIconPower = 3;

constexpr float kPi = 3.14159265358979323846f;

// 浅色 / 深色托盘菜单配色（深色跟随应用展示模式，而不是系统经典菜单的浅色）。
constexpr COLORREF kLightMenuBackground = RGB(249, 249, 249);
constexpr COLORREF kLightMenuText = RGB(0, 0, 0);
constexpr COLORREF kLightMenuHover = RGB(229, 229, 229);
constexpr COLORREF kLightMenuSeparator = RGB(215, 215, 215);
constexpr COLORREF kDarkMenuBackground = RGB(43, 43, 43);
constexpr COLORREF kDarkMenuText = RGB(255, 255, 255);
constexpr COLORREF kDarkMenuHover = RGB(65, 65, 65);
constexpr COLORREF kDarkMenuSeparator = RGB(72, 72, 72);

struct MenuPalette {
  COLORREF background;
  COLORREF text;
  COLORREF hover;
  COLORREF separator;
};

struct Point {
  float x;
  float y;
};

// 自己保存菜单文案、图标与勾选状态，WM_MEASUREITEM / WM_DRAWITEM 时使用。
// 结构体建在 ShowMenu 的栈上，生命周期覆盖整个 TrackPopupMenu 调用。
struct MenuItemData {
  const wchar_t* text;
  int icon;
  bool checked;
  bool separator;
  bool submenu;
};

MenuPalette PaletteFor(bool dark) {
  if (dark) {
    return {kDarkMenuBackground, kDarkMenuText, kDarkMenuHover,
            kDarkMenuSeparator};
  }
  return {kLightMenuBackground, kLightMenuText, kLightMenuHover,
          kLightMenuSeparator};
}

int MenuIconSize() {
  return std::max(16, static_cast<int>(::GetSystemMetrics(SM_CXSMICON)));
}

// 以 96 DPI（图标 16px）为基准按当前系统图标尺寸等比缩放菜单留白。
int MenuScale(int value) {
  return std::max(1, ::MulDiv(value, MenuIconSize(), 16));
}

// 1bpp 单色图标画布：用归一化坐标描述简单图形，逐像素采样。
// 自绘菜单时直接按当前配色把墨点画到菜单 DC 上，不需要位图背景色。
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

  int size() const { return size_; }
  bool InkAt(int x, int y) const {
    return ink_[static_cast<size_t>(y) * size_ + x];
  }

 private:
  void Ink(int x, int y) { ink_[static_cast<size_t>(y) * size_ + x] = true; }

  int size_;
  std::vector<bool> ink_;
};

void DrawMenuIcon(int index, MaskCanvas* canvas) {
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

void StrokePolyline(HDC dc, COLORREF color, int width, int left, int top,
                    int size, std::initializer_list<Point> points) {
  if (dc == nullptr || size <= 0) {
    return;
  }
  HPEN pen = ::CreatePen(PS_SOLID, std::max(1, width), color);
  if (pen == nullptr) {
    return;
  }
  HGDIOBJ old_pen = ::SelectObject(dc, pen);
  bool first = true;
  for (const Point& point : points) {
    const int x = left + static_cast<int>(point.x * size);
    const int y = top + static_cast<int>(point.y * size);
    if (first) {
      ::MoveToEx(dc, x, y, nullptr);
      first = false;
    } else {
      ::LineTo(dc, x, y);
    }
  }
  ::SelectObject(dc, old_pen);
  ::DeleteObject(pen);
}

void DrawCheckmark(HDC dc, int left, int top, int size, COLORREF color) {
  StrokePolyline(dc, color, std::max(2, size / 11), left, top, size,
                 {{0.28f, 0.52f}, {0.45f, 0.68f}, {0.74f, 0.32f}});
}

void DrawSubmenuArrow(HDC dc, int left, int top, int size, COLORREF color) {
  StrokePolyline(dc, color, std::max(1, size / 14), left, top, size,
                 {{0.32f, 0.22f}, {0.66f, 0.50f}, {0.32f, 0.78f}});
}

}  // namespace

TrayIcon::TrayIcon(HWND window) : window_(window) {}

TrayIcon::~TrayIcon() {
  Remove();
  if (menu_font_ != nullptr) {
    ::DeleteObject(menu_font_);
    menu_font_ = nullptr;
  }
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

void TrayIcon::SetLabels(const std::wstring& show, const std::wstring& hide,
                         const std::wstring& quit,
                         const std::wstring& language,
                         const std::wstring& display_mode) {
  show_label_ = show;
  hide_label_ = hide;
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

bool TrayIcon::HandleMeasureItem(LPARAM lparam) {
  auto* measure = reinterpret_cast<MEASUREITEMSTRUCT*>(lparam);
  if (measure == nullptr || measure->CtlType != ODT_MENU ||
      measure->itemData == 0) {
    return false;
  }
  const auto* item = reinterpret_cast<const MenuItemData*>(measure->itemData);
  if (item->separator) {
    measure->itemWidth = 0;
    measure->itemHeight = static_cast<UINT>(MenuScale(5));
    return true;
  }

  int text_width = 0;
  int text_height = 0;
  HDC dc = ::GetDC(window_);
  if (dc != nullptr) {
    HGDIOBJ old_font = nullptr;
    if (menu_font_ != nullptr) {
      old_font = ::SelectObject(dc, menu_font_);
    }
    RECT rect{0, 0, 0, 0};
    if (item->text != nullptr && item->text[0] != L'\0') {
      ::DrawTextW(dc, item->text, -1, &rect,
                  DT_CALCRECT | DT_SINGLELINE | DT_NOPREFIX);
    }
    if (menu_font_ != nullptr && old_font != nullptr) {
      ::SelectObject(dc, old_font);
    }
    ::ReleaseDC(window_, dc);
    text_width = rect.right - rect.left;
    text_height = rect.bottom - rect.top;
  }

  const int icon_size = MenuIconSize();
  const int arrow = item->submenu ? MenuScale(14) : 0;
  measure->itemWidth = static_cast<UINT>(
      MenuScale(8) + icon_size + MenuScale(8) + text_width + arrow +
      MenuScale(8));
  measure->itemHeight = static_cast<UINT>(
      std::max(icon_size + MenuScale(8), text_height + MenuScale(8)));
  return true;
}

bool TrayIcon::HandleDrawItem(LPARAM lparam) {
  auto* draw = reinterpret_cast<DRAWITEMSTRUCT*>(lparam);
  if (draw == nullptr || draw->CtlType != ODT_MENU ||
      draw->itemData == 0) {
    return false;
  }
  const auto* item = reinterpret_cast<const MenuItemData*>(draw->itemData);
  const MenuPalette palette = PaletteFor(is_dark_);
  const bool selected =
      !item->separator && (draw->itemState & ODS_SELECTED) != 0;
  HBRUSH background =
      ::CreateSolidBrush(selected ? palette.hover : palette.background);
  if (background != nullptr) {
    ::FillRect(draw->hDC, &draw->rcItem, background);
    ::DeleteObject(background);
  }

  const int height = draw->rcItem.bottom - draw->rcItem.top;
  if (item->separator) {
    const int line_height = std::max(1, MenuScale(1));
    const int inset = MenuScale(8);
    RECT line{draw->rcItem.left + inset,
              draw->rcItem.top + (height - line_height) / 2,
              draw->rcItem.right - inset,
              draw->rcItem.top + (height - line_height) / 2 + line_height};
    HBRUSH separator = ::CreateSolidBrush(palette.separator);
    if (separator != nullptr) {
      ::FillRect(draw->hDC, &line, separator);
      ::DeleteObject(separator);
    }
    return true;
  }

  const int icon_size = MenuIconSize();
  const int left = draw->rcItem.left + MenuScale(8);
  const int top = draw->rcItem.top + (height - icon_size) / 2;
  if (item->icon >= 0) {
    MaskCanvas canvas(icon_size);
    DrawMenuIcon(item->icon, &canvas);
    for (int y = 0; y < canvas.size(); ++y) {
      for (int x = 0; x < canvas.size(); ++x) {
        if (canvas.InkAt(x, y)) {
          ::SetPixelV(draw->hDC, left + x, top + y, palette.text);
        }
      }
    }
  } else if (item->checked) {
    DrawCheckmark(draw->hDC, left, top, icon_size, palette.text);
  }

  const int arrow_width = item->submenu ? MenuScale(14) : 0;
  if (item->submenu) {
    DrawSubmenuArrow(draw->hDC,
                     draw->rcItem.right - MenuScale(8) - arrow_width, top,
                     icon_size, palette.text);
  }

  RECT text_rect{left + icon_size + MenuScale(8), draw->rcItem.top,
                 draw->rcItem.right - MenuScale(8) - arrow_width,
                 draw->rcItem.bottom};
  HGDIOBJ old_font = nullptr;
  if (menu_font_ != nullptr) {
    old_font = ::SelectObject(draw->hDC, menu_font_);
  }
  ::SetBkMode(draw->hDC, TRANSPARENT);
  ::SetTextColor(draw->hDC, palette.text);
  if (item->text != nullptr && item->text[0] != L'\0') {
    ::DrawTextW(draw->hDC, item->text, -1, &text_rect,
                DT_SINGLELINE | DT_VCENTER | DT_LEFT | DT_NOPREFIX |
                    DT_END_ELLIPSIS);
  }
  if (menu_font_ != nullptr && old_font != nullptr) {
    ::SelectObject(draw->hDC, old_font);
  }
  return true;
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

  if (menu_font_ != nullptr) {
    ::DeleteObject(menu_font_);
    menu_font_ = nullptr;
  }
  NONCLIENTMETRICSW metrics{};
  metrics.cbSize = sizeof(metrics);
  if (::SystemParametersInfoW(SPI_GETNONCLIENTMETRICS, sizeof(metrics),
                              &metrics, 0)) {
    menu_font_ = ::CreateFontIndirectW(&metrics.lfMenuFont);
  }

  const MenuPalette palette = PaletteFor(is_dark_);
  HBRUSH background_brush = ::CreateSolidBrush(palette.background);

  HMENU menu = ::CreatePopupMenu();
  if (menu == nullptr) {
    if (menu_font_ != nullptr) {
      ::DeleteObject(menu_font_);
      menu_font_ = nullptr;
    }
    if (background_brush != nullptr) {
      ::DeleteObject(background_brush);
    }
    return;
  }

  std::array<MenuItemData, 64> items{};
  size_t item_count = 0;
  auto create_item = [&](const wchar_t* text, int icon, bool checked,
                         bool separator, bool submenu) -> MenuItemData* {
    if (item_count >= items.size()) {
      return nullptr;
    }
    MenuItemData* item = &items[item_count++];
    *item = MenuItemData{text, icon, checked, separator, submenu};
    return item;
  };
  auto apply_menu_theme = [&](HMENU target) {
    if (target == nullptr || background_brush == nullptr) {
      return;
    }
    MENUINFO info{};
    info.cbSize = sizeof(MENUINFO);
    info.fMask = MIM_BACKGROUND | MIM_APPLYTOSUBMENUS | MIM_STYLE;
    info.dwStyle = MNS_NOCHECK;
    info.hbrBack = background_brush;
    ::SetMenuInfo(target, &info);
  };
  auto append_separator = [&](HMENU target) {
    MenuItemData* separator = create_item(nullptr, -1, false, true, false);
    ::AppendMenuW(target, MF_OWNERDRAW | MF_DISABLED | MF_GRAYED, 0,
                  reinterpret_cast<LPCWSTR>(separator));
  };
  auto append_item = [&](HMENU target, UINT id, const wchar_t* text, int icon,
                         bool checked) {
    MenuItemData* item = create_item(text, icon, checked, false, false);
    ::AppendMenuW(target, MF_OWNERDRAW, id,
                  reinterpret_cast<LPCWSTR>(item));
  };
  auto append_submenu = [&](HMENU parent, HMENU child, const wchar_t* text,
                            int icon) {
    MenuItemData* item = create_item(text, icon, false, false, true);
    ::AppendMenuW(parent, MF_POPUP | MF_OWNERDRAW,
                  reinterpret_cast<UINT_PTR>(child),
                  reinterpret_cast<LPCWSTR>(item));
  };

  apply_menu_theme(menu);
  append_item(menu, kMenuToggleWindow,
              visible ? hide_label_.c_str() : show_label_.c_str(),
              kIconWindow, false);
  append_separator(menu);

  if (!language_labels_.empty()) {
    HMENU language_menu = ::CreatePopupMenu();
    if (language_menu != nullptr) {
      apply_menu_theme(language_menu);
      for (size_t i = 0; i < language_labels_.size(); ++i) {
        const bool checked =
            i < language_codes_.size() && language_codes_[i] == language_;
        append_item(language_menu,
                    kMenuLanguageBase + static_cast<UINT>(i),
                    language_labels_[i].c_str(), -1, checked);
      }
      append_submenu(menu, language_menu, language_label_.c_str(),
                     kIconGlobe);
    }
  }
  if (!theme_labels_.empty()) {
    HMENU theme_menu = ::CreatePopupMenu();
    if (theme_menu != nullptr) {
      apply_menu_theme(theme_menu);
      for (size_t i = 0; i < theme_labels_.size(); ++i) {
        const bool checked =
            i < theme_codes_.size() && theme_codes_[i] == theme_mode_;
        append_item(theme_menu, kMenuThemeBase + static_cast<UINT>(i),
                    theme_labels_[i].c_str(), -1, checked);
      }
      append_submenu(menu, theme_menu, display_mode_label_.c_str(),
                     kIconContrast);
    }
  }

  append_separator(menu);
  append_item(menu, kMenuQuit, quit_label_.c_str(), kIconPower, false);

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
  if (menu_font_ != nullptr) {
    ::DeleteObject(menu_font_);
    menu_font_ = nullptr;
  }
  if (background_brush != nullptr) {
    ::DeleteObject(background_brush);
  }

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
