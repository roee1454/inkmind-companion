// Layout tokens from the Penpot `layout` set.
import 'package:material_ui/material_ui.dart';

abstract final class Space {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

abstract final class Radii {
  static const double none = 0;
  static const double xs = 6;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;

  /// The computer's cards ([Desk]): a card on the page, a pane of a pair, and what is set inside one (a tile, a row).
  static const double card = 20;
  static const double pane = 22;
  static const double inner = 14;
  static const double full = 9999;

  static BorderRadius circular(double r) => BorderRadius.circular(r);
}

abstract final class Sizes {
  static const double controlSm = 40;
  static const double controlMd = 48;
  static const double controlLg = 56;
  static const double iconSm = 16;
  static const double iconMd = 24;
}

abstract final class Strokes {
  static const double thin = 1;
  static const double thick = 2;
}

/// Screen widths where the layout changes (phone, tablet, desktop).
abstract final class Breakpoints {
  static const double tablet = 600;
  static const double desktop = 1024;

  /// A large computer screen: room for a third column (the conversation's project beside the chat).
  static const double wide = 1280;
}
