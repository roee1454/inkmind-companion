// Text styles from the Penpot library typographies. Colour is not set here:
// the component picks it from AppColors so one style works in both modes.
import 'package:material_ui/material_ui.dart';

abstract final class AppText {
  /// Body and label text. Variable font, weights 100-900.
  static const String family = 'Heebo';

  /// Headings and amounts (weight 600 and up). A single-weight display face, so it is never drawn bold.
  static const String headingFamily = 'SecularOne';

  /// Commands and addresses to copy, where every sign counts. It holds the Latin signs only.
  static const String codeFamily = 'JetBrainsMono';

  static TextStyle _s(double size, int weight, double height) => weight >= 600
      ? TextStyle(
          fontFamily: headingFamily,
          fontSize: size,
          fontWeight: FontWeight.w400,
          height: height,
          letterSpacing: 0,
        )
      : TextStyle(
          fontFamily: family,
          fontSize: size,
          fontWeight: FontWeight.values[(weight ~/ 100) - 1],
          fontVariations: [FontVariation.weight(weight.toDouble())],
          height: height,
          letterSpacing: 0,
        );

  // Display / Title
  static final TextStyle displayLarge = _s(32, 700, 1.25);
  static final TextStyle titleLarge = _s(24, 700, 4 / 3);
  static final TextStyle titleMedium = _s(20, 600, 1.4);
  static final TextStyle titleSmall = _s(18, 600, 4 / 3);

  // Body
  static final TextStyle bodyLarge = _s(18, 400, 14 / 9);
  static final TextStyle bodyMedium = _s(16, 400, 1.5);
  static final TextStyle bodySmall = _s(14, 400, 10 / 7);
  static final TextStyle caption = _s(12, 400, 4 / 3);

  /// On a phone: the one line under a name, and a time or a unit beside something.
  static final TextStyle under = _s(15, 500, 22 / 15);
  static final TextStyle meta = _s(13, 500, 18 / 13);

  // Label
  static final TextStyle labelLarge = _s(16, 600, 1.25);
  static final TextStyle labelMedium = _s(14, 600, 10 / 7);
  static final TextStyle labelSmall = _s(12, 600, 4 / 3);
  static final TextStyle badgeCount = _s(11, 700, 10 / 7);

  /// A command or an address to paste.
  static const TextStyle code = TextStyle(fontFamily: codeFamily, fontSize: 13, height: 1.6, letterSpacing: 0);

  // Number
  static final TextStyle numberLarge = _s(16, 600, 1.5);
  static final TextStyle numberSmall = _s(14, 600, 10 / 7);

  // Amount: a small symbol next to a large number
  static final TextStyle amountFieldNumber = _s(36, 700, 1.25);
  static final TextStyle amountFieldSymbol = _s(20, 600, 1.25);
  static final TextStyle amountLargeNumber = _s(28, 700, 1.25);
  static final TextStyle amountLargeSymbol = _s(16, 600, 1.25);
  static final TextStyle amountSmallNumber = _s(16, 700, 1.25);
  static final TextStyle amountSmallSymbol = _s(12, 600, 1.25);
  static final TextStyle amountPresetNumber = _s(18, 700, 11 / 9);

  // Wheel pickers: the selected row is bold and large, the rest fade out
  static final TextStyle wheelNumberSelected = _s(24, 700, 1.5);
  static final TextStyle wheelNumberNear = _s(20, 600, 1.5);
  static final TextStyle wheelNumberFar = _s(16, 600, 1.5);
  static final TextStyle wheelLabelSelected = _s(20, 700, 1.25);
  static final TextStyle wheelLabelNear = _s(18, 600, 1.25);
  static final TextStyle wheelLabelFar = _s(15, 600, 1.25);

  /// Material text theme wired to the same styles, so stock widgets match.
  static TextTheme textTheme(Color primary, Color secondary) => TextTheme(
    displayLarge: displayLarge.copyWith(color: primary),
    displayMedium: displayLarge.copyWith(color: primary),
    displaySmall: titleLarge.copyWith(color: primary),
    headlineLarge: titleLarge.copyWith(color: primary),
    headlineMedium: titleMedium.copyWith(color: primary),
    headlineSmall: titleSmall.copyWith(color: primary),
    titleLarge: titleMedium.copyWith(color: primary),
    titleMedium: titleSmall.copyWith(color: primary),
    titleSmall: labelMedium.copyWith(color: primary),
    bodyLarge: bodyLarge.copyWith(color: primary),
    bodyMedium: bodyMedium.copyWith(color: primary),
    bodySmall: bodySmall.copyWith(color: secondary),
    labelLarge: labelLarge.copyWith(color: primary),
    labelMedium: labelMedium.copyWith(color: primary),
    labelSmall: labelSmall.copyWith(color: secondary),
  );
}
