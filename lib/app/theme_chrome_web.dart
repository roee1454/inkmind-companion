import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

/// Tells the page about the choice: `data-theme` re-paints the background behind the canvas (the safe-area strips on
/// iOS), and the browser bar takes the matching colour. System means: drop the override and follow the browser.
void applyThemeChrome(ThemeMode mode) {
  final root = web.document.documentElement;
  if (root == null) return;
  final dark = switch (mode) {
    ThemeMode.dark => true,
    ThemeMode.light => false,
    ThemeMode.system =>
      web.window.matchMedia('(prefers-color-scheme: dark)').matches,
  };
  if (mode == ThemeMode.system) {
    root.removeAttribute('data-theme');
  } else {
    root.setAttribute('data-theme', mode.name);
  }
  web.document
      .querySelector('meta[name="theme-color"]')
      ?.setAttribute('content', dark ? '#0B1220' : web.window.matchMedia('(max-width: 1023.98px)').matches ? '#FFFFFF' : '#F5F8FC');
}
