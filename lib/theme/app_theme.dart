import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_motion.dart';
import 'app_tokens.dart';
import 'app_typography.dart';
import 'tactile_motion_config.dart';

export 'app_colors.dart';
export 'app_motion.dart';
export 'app_tokens.dart';
export 'app_typography.dart';
export 'display_look.dart';
export 'palette.dart';
export 'tactile_motion_config.dart';

extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

/// The one ThemeData of the app, built from the Penpot tokens. Custom widgets
/// in lib/ui read [AppColors] and [AppText]; the stock Material widgets
/// (pickers, dialogs, snackbars) are themed here so they match.
abstract final class AppTheme {
  static ThemeData get light => _build(AppColors.light, Brightness.light);
  static ThemeData get dark => _build(AppColors.dark, Brightness.dark);

  static final ThemeData _phoneLight = _build(AppColors.phoneLight, Brightness.light);
  static final ThemeData _phoneDark = _build(AppColors.phoneDark, Brightness.dark);

  /// The app's theme in a window as narrow as a phone's.
  static ThemeData phone(Brightness brightness) => brightness == Brightness.dark ? _phoneDark : _phoneLight;

  static ThemeData _build(AppColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.actionPrimary,
      onPrimary: c.textOnPrimary,
      primaryContainer: c.bgAccentSubtle,
      onPrimaryContainer: c.textBrand,
      secondary: c.actionSecondary,
      onSecondary: c.textOnSecondary,
      secondaryContainer: c.bgAccentSubtle,
      onSecondaryContainer: c.textBrand,
      error: c.actionDanger,
      onError: c.textOnDanger,
      errorContainer: c.bgDangerSubtle,
      onErrorContainer: c.textDanger,
      surface: c.bgSurface,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceContainerLowest: c.bgCanvas,
      surfaceContainerLow: c.bgSurface,
      surfaceContainer: c.bgSurface,
      surfaceContainerHigh: c.bgSubtle,
      surfaceContainerHighest: c.bgSubtle,
      outline: c.borderStrong,
      outlineVariant: c.borderDefault,
      inverseSurface: c.bgInverse,
      onInverseSurface: c.textOnInverse,
      inversePrimary: c.actionSecondary,
      scrim: c.bgOverlay,
      shadow: const Color(0xFF000000),
    );

    final text = AppText.textTheme(c.textPrimary, c.textSecondary);
    final fieldBorder = OutlineInputBorder(
      borderRadius: Radii.circular(Radii.md),
      borderSide: BorderSide(color: c.borderStrong, width: Strokes.thin),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: AppText.family,
      textTheme: text,
      primaryTextTheme: text,
      scaffoldBackgroundColor: c.bgCanvas,
      canvasColor: c.bgCanvas,
      dividerColor: c.borderDefault,
      splashFactory: NoSplash.splashFactory,
      pageTransitionsTheme: AppMotion.pageTransitions,
      extensions: [c, TactileMotionConfig.balanced],
      dividerTheme: DividerThemeData(color: c.borderDefault, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: c.bgSurface,
        foregroundColor: c.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppText.titleMedium.copyWith(color: c.textPrimary),
        iconTheme: IconThemeData(color: c.iconPrimary, size: Sizes.iconMd),
      ),
      iconTheme: IconThemeData(color: c.iconPrimary, size: Sizes.iconMd),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.bgSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: Space.lg),
        hintStyle: AppText.bodyMedium.copyWith(color: c.textTertiary),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        disabledBorder: fieldBorder.copyWith(borderSide: BorderSide(color: c.borderDefault)),
        focusedBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: c.borderFocus, width: Strokes.thick),
        ),
        errorBorder: fieldBorder.copyWith(borderSide: BorderSide(color: c.borderDanger)),
        focusedErrorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: c.borderDanger, width: Strokes.thick),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.bgSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: Radii.circular(Radii.xl)),
        titleTextStyle: AppText.titleMedium.copyWith(color: c.textPrimary),
        contentTextStyle: AppText.bodyMedium.copyWith(color: c.textSecondary),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.bgSurface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: c.bgSurface,
        modalBarrierColor: c.bgOverlay,
        showDragHandle: true,
        dragHandleColor: c.borderStrong,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radii.circular(Radii.xl).topLeft),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.actionPrimary,
        contentTextStyle: AppText.bodyMedium.copyWith(color: c.textOnPrimary),
        actionTextColor: c.textOnPrimary,
        shape: RoundedRectangleBorder(borderRadius: Radii.circular(Radii.md)),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: c.bgSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: Radii.circular(Radii.xl)),
        headerBackgroundColor: c.bgSurface,
        headerForegroundColor: c.textPrimary,
        dayStyle: AppText.labelMedium,
        yearStyle: AppText.labelMedium,
        todayBorder: BorderSide(color: c.borderFocus, width: Strokes.thick),
        todayForegroundColor: WidgetStatePropertyAll(c.textBrand),
        dayForegroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.textOnPrimary : c.textPrimary,
        ),
        dayBackgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.actionPrimary : Colors.transparent,
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: c.bgSurface,
        shape: RoundedRectangleBorder(borderRadius: Radii.circular(Radii.xl)),
        hourMinuteColor: c.bgSubtle,
        hourMinuteTextColor: c.textPrimary,
        dialBackgroundColor: c.bgSubtle,
        dialHandColor: c.actionPrimary,
        dialTextColor: c.textPrimary,
        entryModeIconColor: c.iconSecondary,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.actionPrimary,
        linearTrackColor: c.borderDefault,
        circularTrackColor: c.borderDefault,
      ),
    );
  }
}
