import 'package:flutter/widgets.dart';

/// What a `Pressable` tells the ink drawn inside it: where it was pressed, and how the press ended.
class PressTouch extends ChangeNotifier {
  Offset at = Offset.zero;
  bool held = false;

  /// The last press ended because something else took the touch (a scroll, a drag), not because it was let go.
  bool cancelled = false;

  void down(Offset position) {
    at = position;
    held = true;
    cancelled = false;
    notifyListeners();
  }

  void up({bool cancelled = false}) {
    if (!held) return;
    held = false;
    this.cancelled = cancelled;
    notifyListeners();
  }

  static Offset? _last;
  static DateTime _when = DateTime(0);

  /// Where on the screen something was just tapped, for what opens because of it; null when nothing was.
  static Offset? get recent => DateTime.now().difference(_when) < const Duration(milliseconds: 700) ? _last : null;

  /// Remembers a tap for [recent].
  static void tapped(Offset screen) {
    _last = screen;
    _when = DateTime.now();
  }

  static PressTouch? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<PressTouchScope>()?.touch;
}

class PressTouchScope extends InheritedWidget {
  const PressTouchScope({super.key, required this.touch, required super.child});

  final PressTouch touch;

  @override
  bool updateShouldNotify(PressTouchScope old) => old.touch != touch;
}
