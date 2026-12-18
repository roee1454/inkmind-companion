import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Every number behind the app's touch motion, in one place, so the weight and bounce of the whole app are tuned here.
///
/// The springs are physical: [mass], [stiffness] and [dampingRatio] (1 settles without overshoot, lower bounces).
/// Each component asks for a spring relative to these ([spring]), so changing the three changes everything together.
/// It rides on the theme as an extension; [TactileMotionConfig.of] reads it and turns the effects off when the device
/// asks for less motion.
@immutable
class TactileMotionConfig extends ThemeExtension<TactileMotionConfig> {
  const TactileMotionConfig({
    this.mass = 1,
    this.stiffness = 420,
    this.dampingRatio = 0.8,
    this.rubberBandCoefficient = 0.55,
    this.stretchVelocity = 2600,
    this.pressScale = 0.97,
    this.pressMaxDrag = 8,
    this.pressStretch = 0.035,
    this.pressCancelMargin = 24,
    this.navStretch = 0.38,
    this.navLift = 1.1,
    this.navCatchUpStiffness = 2.2,
    this.navSettleStiffness = 1.3,
    this.navEdgeOverdrag = 22,
    this.navProjectionTime = 0.07,
    this.sheetOverdrag = 56,
    this.sheetSquash = 0.035,
    this.sheetCloseFraction = 0.42,
    this.sheetFlingVelocity = 700,
    this.toastRubber = 20,
    this.toastTiltDegrees = 6,
    this.toastStretch = 0.05,
    this.toastDismissFraction = 0.35,
    this.toastFlingVelocity = 650,
    this.toastUpDistance = 24,
    this.toastUpVelocity = 350,
  });

  /// Settles without overshoot.
  static const soft = TactileMotionConfig(stiffness: 520, dampingRatio: 1);

  /// The app's feel: a short, small overshoot.
  static const balanced = TactileMotionConfig();

  /// Visible bounce.
  static const bouncy = TactileMotionConfig(stiffness: 330, dampingRatio: 0.6);

  /// Physical springs: mass, stiffness (N/m per unit of mass) and damping ratio.
  final double mass;
  final double stiffness;
  final double dampingRatio;

  /// The c of the rubber band `(1 - 1 / (x * c / d + 1)) * d` (iOS uses 0.55): lower resists harder.
  final double rubberBandCoefficient;

  /// The speed, in logical pixels a second, at which a stretch reaches its full amount.
  final double stretchVelocity;

  /// Buttons, chips, cards: the scale while held, how far (px) they follow the finger, how much they stretch along the
  /// drag (0.035 = 3.5%), and how far outside the bounds (px) a release still counts as a tap.
  final double pressScale;
  final double pressMaxDrag;
  final double pressStretch;
  final double pressCancelMargin;

  /// Bottom bar, segmented control, tabs: how much the indicator may stretch (0.38 = 38% wider), how much it grows
  /// under the finger, how fast it slides under the finger on a press and springs onto an item on release (relative to
  /// [stiffness]), how far (px) it may be pulled past the first or last item, and how many seconds of release velocity
  /// pick the item it lands on.
  final double navStretch;
  final double navLift;
  final double navCatchUpStiffness;
  final double navSettleStiffness;
  final double navEdgeOverdrag;
  final double navProjectionTime;

  /// Sheets and drawers: how far (px) they give when pulled past fully open, how much they narrow at speed, the share
  /// of the height dragged away that closes them, and the fling speed (px/s) that decides alone.
  final double sheetOverdrag;
  final double sheetSquash;
  final double sheetCloseFraction;
  final double sheetFlingVelocity;

  /// Toasts: the give (px) toward the direction that does not dismiss, the tilt at a full sideways drag, the stretch at
  /// speed, the share of the width and the fling speed (px/s) that dismiss sideways, and the distance (px) and speed
  /// (px/s) that dismiss upward.
  final double toastRubber;
  final double toastTiltDegrees;
  final double toastStretch;
  final double toastDismissFraction;
  final double toastFlingVelocity;
  final double toastUpDistance;
  final double toastUpVelocity;

  /// The app's config, with the effects that only add motion (follow, stretch, overshoot, scale) turned off when the
  /// device asks for less motion. Gestures and snapping keep working either way.
  static TactileMotionConfig of(BuildContext context) {
    final config = Theme.of(context).extension<TactileMotionConfig>() ?? balanced;
    return (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ? config.reduced() : config;
  }

  /// The same springs without overshoot, and no follow, stretch, lift or tilt.
  TactileMotionConfig reduced() => copyWith(
    dampingRatio: math.max(dampingRatio, 1),
    pressScale: 1,
    pressMaxDrag: 0,
    pressStretch: 0,
    navStretch: 0,
    navLift: 1,
    sheetSquash: 0,
    toastTiltDegrees: 0,
    toastStretch: 0,
  );

  /// A spring [stiffnessFactor] times as stiff as the base one, damped at least [minDampingRatio].
  SpringDescription spring({double stiffnessFactor = 1, double minDampingRatio = 0}) => SpringDescription.withDampingRatio(
    mass: mass,
    stiffness: stiffness * stiffnessFactor,
    ratio: math.max(dampingRatio, minDampingRatio),
  );

  /// How far a finger [overshoot] px past a limit moves the element: never more than [limit], ever harder to pull.
  double rubberBand(double overshoot, double limit) {
    if (limit <= 0) return 0;
    final x = overshoot.abs();
    return overshoot.sign * (1 - 1 / (x * rubberBandCoefficient / limit + 1)) * limit;
  }

  @override
  TactileMotionConfig copyWith({
    double? mass,
    double? stiffness,
    double? dampingRatio,
    double? rubberBandCoefficient,
    double? stretchVelocity,
    double? pressScale,
    double? pressMaxDrag,
    double? pressStretch,
    double? pressCancelMargin,
    double? navStretch,
    double? navLift,
    double? navCatchUpStiffness,
    double? navSettleStiffness,
    double? navEdgeOverdrag,
    double? navProjectionTime,
    double? sheetOverdrag,
    double? sheetSquash,
    double? sheetCloseFraction,
    double? sheetFlingVelocity,
    double? toastRubber,
    double? toastTiltDegrees,
    double? toastStretch,
    double? toastDismissFraction,
    double? toastFlingVelocity,
    double? toastUpDistance,
    double? toastUpVelocity,
  }) => TactileMotionConfig(
    mass: mass ?? this.mass,
    stiffness: stiffness ?? this.stiffness,
    dampingRatio: dampingRatio ?? this.dampingRatio,
    rubberBandCoefficient: rubberBandCoefficient ?? this.rubberBandCoefficient,
    stretchVelocity: stretchVelocity ?? this.stretchVelocity,
    pressScale: pressScale ?? this.pressScale,
    pressMaxDrag: pressMaxDrag ?? this.pressMaxDrag,
    pressStretch: pressStretch ?? this.pressStretch,
    pressCancelMargin: pressCancelMargin ?? this.pressCancelMargin,
    navStretch: navStretch ?? this.navStretch,
    navLift: navLift ?? this.navLift,
    navCatchUpStiffness: navCatchUpStiffness ?? this.navCatchUpStiffness,
    navSettleStiffness: navSettleStiffness ?? this.navSettleStiffness,
    navEdgeOverdrag: navEdgeOverdrag ?? this.navEdgeOverdrag,
    navProjectionTime: navProjectionTime ?? this.navProjectionTime,
    sheetOverdrag: sheetOverdrag ?? this.sheetOverdrag,
    sheetSquash: sheetSquash ?? this.sheetSquash,
    sheetCloseFraction: sheetCloseFraction ?? this.sheetCloseFraction,
    sheetFlingVelocity: sheetFlingVelocity ?? this.sheetFlingVelocity,
    toastRubber: toastRubber ?? this.toastRubber,
    toastTiltDegrees: toastTiltDegrees ?? this.toastTiltDegrees,
    toastStretch: toastStretch ?? this.toastStretch,
    toastDismissFraction: toastDismissFraction ?? this.toastDismissFraction,
    toastFlingVelocity: toastFlingVelocity ?? this.toastFlingVelocity,
    toastUpDistance: toastUpDistance ?? this.toastUpDistance,
    toastUpVelocity: toastUpVelocity ?? this.toastUpVelocity,
  );

  /// Motion is not interpolated between themes: the closer end wins.
  @override
  TactileMotionConfig lerp(TactileMotionConfig? other, double t) => other == null || t < 0.5 ? this : other;
}
