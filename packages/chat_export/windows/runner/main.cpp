#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include "flutter_window.h"
#include "utils.h"

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Size size(1040, 700);
  // In the middle of the main screen. The window counts in points and Windows in pixels.
  RECT desk = {};
  ::SystemParametersInfo(SPI_GETWORKAREA, 0, &desk, 0);
  const HMONITOR screen = ::MonitorFromPoint({0, 0}, MONITOR_DEFAULTTOPRIMARY);
  const double scale = FlutterDesktopGetDpiForMonitor(screen) / 96.0;
  const auto middle = [scale](LONG from, LONG to, unsigned int length) {
    const double start = from / scale + ((to - from) / scale - length) / 2;
    return static_cast<unsigned int>(start > 0 ? start : 0);
  };
  Win32Window::Point origin(middle(desk.left, desk.right, size.width),
                            middle(desk.top, desk.bottom, size.height));
  // "ייצוא שיחות"
  if (!window.Create(L"\u05D9\u05D9\u05E6\u05D5\u05D0 \u05E9\u05D9\u05D7\u05D5\u05EA", origin, size)) {
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CoUninitialize();
  return EXIT_SUCCESS;
}
