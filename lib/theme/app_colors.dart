// Colours copied from the Penpot tokens (primitives and semantic-light/dark).
// Penpot is the source: change a value there first, then mirror it here.

import 'package:material_ui/material_ui.dart';

import 'palette.dart';

/// Semantic colours of the design system, one set per mode.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.bgCanvas,
    required this.bgSurface,
    required this.bgSubtle,
    required this.bgInverse,
    required this.bgOverlay,
    required this.bgAccentSubtle,
    required this.bgDangerSubtle,
    required this.bgSuccessSubtle,
    required this.bgWarningSubtle,
    required this.actionPrimary,
    required this.actionPrimaryPressed,
    required this.actionPrimaryDisabled,
    required this.actionSecondary,
    required this.actionSecondaryPressed,
    required this.actionInverse,
    required this.actionInversePressed,
    required this.actionDanger,
    required this.actionDangerPressed,
    required this.actionTertiaryPressed,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textDisabled,
    required this.textBrand,
    required this.textOnPrimary,
    required this.textOnSecondary,
    required this.textOnInverse,
    required this.textOnDanger,
    required this.textDanger,
    required this.textSuccess,
    required this.textLink,
    required this.borderDefault,
    required this.borderStrong,
    required this.borderFocus,
    required this.borderDanger,
    required this.borderInverse,
    required this.iconPrimary,
    required this.iconSecondary,
    required this.iconDisabled,
    required this.borderHair,
    required this.textWarning,
    required this.brandPlate,
  });

  final Color bgCanvas;
  final Color bgSurface;
  final Color bgSubtle;
  final Color bgInverse;
  final Color bgOverlay;
  final Color bgAccentSubtle;
  final Color bgDangerSubtle;
  final Color bgSuccessSubtle;
  final Color bgWarningSubtle;
  final Color actionPrimary;
  final Color actionPrimaryPressed;
  final Color actionPrimaryDisabled;
  final Color actionSecondary;
  final Color actionSecondaryPressed;
  final Color actionInverse;
  final Color actionInversePressed;
  final Color actionDanger;
  final Color actionDangerPressed;
  final Color actionTertiaryPressed;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textDisabled;
  final Color textBrand;
  final Color textOnPrimary;
  final Color textOnSecondary;
  final Color textOnInverse;
  final Color textOnDanger;
  final Color textDanger;
  final Color textSuccess;
  final Color textLink;
  final Color borderDefault;
  final Color borderStrong;
  final Color borderFocus;
  final Color borderDanger;
  final Color borderInverse;
  final Color iconPrimary;
  final Color iconSecondary;
  final Color iconDisabled;

  /// The line between rows of a card, and the ring around it: fainter than [borderDefault].
  final Color borderHair;
  final Color textWarning;

  /// The colour plate printed a little off register under brand ink: the tint of the hand-drawn icons, the squiggle
  /// and the logo's shadow in the loading screen and opening video.
  final Color brandPlate;

  static const AppColors light = AppColors(
    bgCanvas: Palette.slate50,
    bgSurface: Palette.white,
    bgSubtle: Palette.slate100,
    bgInverse: Palette.navy900,
    bgOverlay: Palette.scrim40,
    bgAccentSubtle: Palette.azure100,
    bgDangerSubtle: Palette.red100,
    bgSuccessSubtle: Palette.green100,
    bgWarningSubtle: Palette.amber100,
    actionPrimary: Palette.navy900,
    actionPrimaryPressed: Palette.navy800,
    actionPrimaryDisabled: Palette.slate200,
    actionSecondary: Palette.azure600,
    actionSecondaryPressed: Palette.azure700,
    actionInverse: Palette.white,
    actionInversePressed: Palette.slate100,
    actionDanger: Palette.red600,
    actionDangerPressed: Palette.red700,
    actionTertiaryPressed: Palette.azure100,
    textPrimary: Palette.slate900,
    textSecondary: Palette.slate600,
    textTertiary: Palette.slate500,
    textDisabled: Palette.slate400,
    textBrand: Palette.navy900,
    textOnPrimary: Palette.white,
    textOnSecondary: Palette.white,
    textOnInverse: Palette.navy900,
    textOnDanger: Palette.white,
    textDanger: Palette.red600,
    textSuccess: Palette.green700,
    textLink: Palette.azure700,
    borderDefault: Palette.slate200,
    borderStrong: Palette.slate400,
    borderFocus: Palette.azure500,
    borderDanger: Palette.red600,
    borderInverse: Palette.navy900,
    iconPrimary: Palette.slate900,
    iconSecondary: Palette.slate600,
    iconDisabled: Palette.slate400,
    borderHair: Palette.slate100,
    textWarning: Palette.amber900,
    brandPlate: Palette.navy200,
  );

  static const AppColors dark = AppColors(
    bgCanvas: Palette.night950,
    bgSurface: Palette.night900,
    bgSubtle: Palette.night800,
    bgInverse: Palette.navy100,
    bgOverlay: Palette.scrim40,
    bgAccentSubtle: Palette.azure900,
    bgDangerSubtle: Palette.red900,
    bgSuccessSubtle: Palette.green900,
    bgWarningSubtle: Palette.amber900,
    actionPrimary: Palette.navy100,
    actionPrimaryPressed: Palette.navy200,
    actionPrimaryDisabled: Palette.night700,
    actionSecondary: Palette.azure400,
    actionSecondaryPressed: Palette.azure300,
    actionInverse: Palette.navy900,
    actionInversePressed: Palette.navy800,
    actionDanger: Palette.red400,
    actionDangerPressed: Palette.red300,
    actionTertiaryPressed: Palette.night800,
    textPrimary: Palette.slate50,
    textSecondary: Palette.slate300,
    textTertiary: Palette.slate400,
    textDisabled: Palette.slate600,
    textBrand: Palette.navy100,
    textOnPrimary: Palette.navy900,
    textOnSecondary: Palette.navy950,
    textOnInverse: Palette.white,
    textOnDanger: Palette.night950,
    textDanger: Palette.red300,
    textSuccess: Palette.green300,
    textLink: Palette.azure300,
    borderDefault: Palette.night700,
    borderStrong: Palette.night500,
    borderFocus: Palette.azure300,
    borderDanger: Palette.red400,
    borderInverse: Palette.navy100,
    iconPrimary: Palette.slate50,
    iconSecondary: Palette.slate300,
    iconDisabled: Palette.slate600,
    borderHair: Palette.night750,
    textWarning: Palette.amber100,
    brandPlate: Palette.navy600,
  );

  /// On a phone everything stands on one ground, so the page has no grey of its own, a tint is blue, and quiet words are
  /// darker.
  static final AppColors phoneLight = light.copyWith(
    bgCanvas: Palette.white,
    bgSubtle: Palette.azure50,
    textSecondary: Palette.slate700,
    textTertiary: Palette.slate600,
  );
  static final AppColors phoneDark = dark.copyWith(
    bgSurface: Palette.night950,
    bgSubtle: Palette.night800,
    textSecondary: Palette.slate200,
    textTertiary: Palette.slate300,
  );

  @override
  AppColors copyWith({
    Color? bgCanvas,
    Color? bgSurface,
    Color? bgSubtle,
    Color? bgInverse,
    Color? bgOverlay,
    Color? bgAccentSubtle,
    Color? bgDangerSubtle,
    Color? bgSuccessSubtle,
    Color? bgWarningSubtle,
    Color? actionPrimary,
    Color? actionPrimaryPressed,
    Color? actionPrimaryDisabled,
    Color? actionSecondary,
    Color? actionSecondaryPressed,
    Color? actionInverse,
    Color? actionInversePressed,
    Color? actionDanger,
    Color? actionDangerPressed,
    Color? actionTertiaryPressed,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textDisabled,
    Color? textBrand,
    Color? textOnPrimary,
    Color? textOnSecondary,
    Color? textOnInverse,
    Color? textOnDanger,
    Color? textDanger,
    Color? textSuccess,
    Color? textLink,
    Color? borderDefault,
    Color? borderStrong,
    Color? borderFocus,
    Color? borderDanger,
    Color? borderInverse,
    Color? iconPrimary,
    Color? iconSecondary,
    Color? iconDisabled,
    Color? borderHair,
    Color? textWarning,
    Color? brandPlate,
  }) {
    return AppColors(
      bgCanvas: bgCanvas ?? this.bgCanvas,
      bgSurface: bgSurface ?? this.bgSurface,
      bgSubtle: bgSubtle ?? this.bgSubtle,
      bgInverse: bgInverse ?? this.bgInverse,
      bgOverlay: bgOverlay ?? this.bgOverlay,
      bgAccentSubtle: bgAccentSubtle ?? this.bgAccentSubtle,
      bgDangerSubtle: bgDangerSubtle ?? this.bgDangerSubtle,
      bgSuccessSubtle: bgSuccessSubtle ?? this.bgSuccessSubtle,
      bgWarningSubtle: bgWarningSubtle ?? this.bgWarningSubtle,
      actionPrimary: actionPrimary ?? this.actionPrimary,
      actionPrimaryPressed: actionPrimaryPressed ?? this.actionPrimaryPressed,
      actionPrimaryDisabled: actionPrimaryDisabled ?? this.actionPrimaryDisabled,
      actionSecondary: actionSecondary ?? this.actionSecondary,
      actionSecondaryPressed: actionSecondaryPressed ?? this.actionSecondaryPressed,
      actionInverse: actionInverse ?? this.actionInverse,
      actionInversePressed: actionInversePressed ?? this.actionInversePressed,
      actionDanger: actionDanger ?? this.actionDanger,
      actionDangerPressed: actionDangerPressed ?? this.actionDangerPressed,
      actionTertiaryPressed: actionTertiaryPressed ?? this.actionTertiaryPressed,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      textDisabled: textDisabled ?? this.textDisabled,
      textBrand: textBrand ?? this.textBrand,
      textOnPrimary: textOnPrimary ?? this.textOnPrimary,
      textOnSecondary: textOnSecondary ?? this.textOnSecondary,
      textOnInverse: textOnInverse ?? this.textOnInverse,
      textOnDanger: textOnDanger ?? this.textOnDanger,
      textDanger: textDanger ?? this.textDanger,
      textSuccess: textSuccess ?? this.textSuccess,
      textLink: textLink ?? this.textLink,
      borderDefault: borderDefault ?? this.borderDefault,
      borderStrong: borderStrong ?? this.borderStrong,
      borderFocus: borderFocus ?? this.borderFocus,
      borderDanger: borderDanger ?? this.borderDanger,
      borderInverse: borderInverse ?? this.borderInverse,
      iconPrimary: iconPrimary ?? this.iconPrimary,
      iconSecondary: iconSecondary ?? this.iconSecondary,
      iconDisabled: iconDisabled ?? this.iconDisabled,
      borderHair: borderHair ?? this.borderHair,
      textWarning: textWarning ?? this.textWarning,
      brandPlate: brandPlate ?? this.brandPlate,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      bgCanvas: Color.lerp(bgCanvas, other.bgCanvas, t)!,
      bgSurface: Color.lerp(bgSurface, other.bgSurface, t)!,
      bgSubtle: Color.lerp(bgSubtle, other.bgSubtle, t)!,
      bgInverse: Color.lerp(bgInverse, other.bgInverse, t)!,
      bgOverlay: Color.lerp(bgOverlay, other.bgOverlay, t)!,
      bgAccentSubtle: Color.lerp(bgAccentSubtle, other.bgAccentSubtle, t)!,
      bgDangerSubtle: Color.lerp(bgDangerSubtle, other.bgDangerSubtle, t)!,
      bgSuccessSubtle: Color.lerp(bgSuccessSubtle, other.bgSuccessSubtle, t)!,
      bgWarningSubtle: Color.lerp(bgWarningSubtle, other.bgWarningSubtle, t)!,
      actionPrimary: Color.lerp(actionPrimary, other.actionPrimary, t)!,
      actionPrimaryPressed: Color.lerp(actionPrimaryPressed, other.actionPrimaryPressed, t)!,
      actionPrimaryDisabled: Color.lerp(actionPrimaryDisabled, other.actionPrimaryDisabled, t)!,
      actionSecondary: Color.lerp(actionSecondary, other.actionSecondary, t)!,
      actionSecondaryPressed: Color.lerp(actionSecondaryPressed, other.actionSecondaryPressed, t)!,
      actionInverse: Color.lerp(actionInverse, other.actionInverse, t)!,
      actionInversePressed: Color.lerp(actionInversePressed, other.actionInversePressed, t)!,
      actionDanger: Color.lerp(actionDanger, other.actionDanger, t)!,
      actionDangerPressed: Color.lerp(actionDangerPressed, other.actionDangerPressed, t)!,
      actionTertiaryPressed: Color.lerp(actionTertiaryPressed, other.actionTertiaryPressed, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      textBrand: Color.lerp(textBrand, other.textBrand, t)!,
      textOnPrimary: Color.lerp(textOnPrimary, other.textOnPrimary, t)!,
      textOnSecondary: Color.lerp(textOnSecondary, other.textOnSecondary, t)!,
      textOnInverse: Color.lerp(textOnInverse, other.textOnInverse, t)!,
      textOnDanger: Color.lerp(textOnDanger, other.textOnDanger, t)!,
      textDanger: Color.lerp(textDanger, other.textDanger, t)!,
      textSuccess: Color.lerp(textSuccess, other.textSuccess, t)!,
      textLink: Color.lerp(textLink, other.textLink, t)!,
      borderDefault: Color.lerp(borderDefault, other.borderDefault, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      borderFocus: Color.lerp(borderFocus, other.borderFocus, t)!,
      borderDanger: Color.lerp(borderDanger, other.borderDanger, t)!,
      borderInverse: Color.lerp(borderInverse, other.borderInverse, t)!,
      iconPrimary: Color.lerp(iconPrimary, other.iconPrimary, t)!,
      iconSecondary: Color.lerp(iconSecondary, other.iconSecondary, t)!,
      iconDisabled: Color.lerp(iconDisabled, other.iconDisabled, t)!,
      borderHair: Color.lerp(borderHair, other.borderHair, t)!,
      textWarning: Color.lerp(textWarning, other.textWarning, t)!,
      brandPlate: Color.lerp(brandPlate, other.brandPlate, t)!,
    );
  }
}
