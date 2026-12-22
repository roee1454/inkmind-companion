import 'dart:convert';

import 'package:material_ui/material_ui.dart';

/// How much ink a part of the app has and how alive it is. The same four names for the shared components and for the
/// sign-in screens.
enum InkLook {
  /// The look from before the ink.
  none('ללא דיו'),

  /// The ink slides, as it did when it came in: nothing stretches or drips on a touch.
  regular('רגיל'),

  /// The ink stretches and settles.
  gentle('עדין'),

  /// The ink also drips and pours.
  lively('חי');

  const InkLook(this.label);
  final String label;

  bool get hasInk => this != none;

  /// The ink itself moves: it is not only moved.
  bool get flows => this == gentle || this == lively;
}

/// The phone's bottom navigation and the computer's side one: a plain white bar, or a white island whose lower edge is
/// wet with ink.
enum NavLook { plain, ink }

/// The icon set: the stock line icons, or the studio's own in spilled ink.
enum IconLook { regular, ink }

/// What stands still: nothing, the shared components, or the whole app.
enum CalmScope { nothing, components, everything }

/// The choice at the top of the display page, over the components and the sign-in screens together.
enum WholeLook {
  calm('פחות תנועה'),
  regular('רגיל'),
  gentle('עדין'),
  lively('חי');

  const WholeLook(this.label);
  final String label;

  /// The look it gives both parts; null for [calm], which keeps the looks and only stops them.
  InkLook? get look => switch (this) {
    calm => null,
    regular => InkLook.regular,
    gentle => InkLook.gentle,
    lively => InkLook.lively,
  };
}

/// Everything the "תצוגה" page of the settings decides, kept on the device ([displayLookProvider]) because the opening
/// plays before anyone is signed in. Components read it from the nearest [DisplayScope].
@immutable
class DisplayLook {
  const DisplayLook({
    this.navigation = NavLook.ink,
    this.icons = IconLook.ink,
    this.components = InkLook.lively,
    this.signIn = InkLook.lively,
    this.calm,
  });

  final NavLook navigation;
  final IconLook icons;
  final InkLook components;

  /// The sign-in screens, the opening video and the loading screen.
  final InkLook signIn;

  /// Null: nobody chose yet, so the device's own "reduce motion" decides.
  final CalmScope? calm;

  /// The same choices with [calm] decided: what the device asks for counts until someone chooses.
  DisplayLook resolved({required bool deviceReduced}) =>
      calm != null ? this : _copy(calm: deviceReduced ? CalmScope.everything : CalmScope.nothing);

  bool get componentsCalm => calm == CalmScope.components || calm == CalmScope.everything;
  bool get signInCalm => calm == CalmScope.everything;

  /// The choice of the switch at the top of the page that these add up to; null when they are a mix of one's own.
  WholeLook? get whole {
    if (calm == CalmScope.everything) return WholeLook.calm;
    if (calm == CalmScope.components || components != signIn) return null;
    return WholeLook.values.where((w) => w.look == components).firstOrNull;
  }

  // The changes below are asked of a [resolved] look.

  /// Sets the components and the sign-in screens together. The navigation and the icons stay as they are.
  DisplayLook withWhole(WholeLook whole) {
    final look = whole.look;
    return look == null ? _copy(calm: CalmScope.everything) : _copy(components: look, signIn: look, calm: CalmScope.nothing);
  }

  /// These choices after [change], which is asked of the look [resolved] now. They go on following the device's own wish
  /// for as long as no change was about motion.
  DisplayLook changed(DisplayLook Function(DisplayLook now) change, {required bool deviceReduced}) {
    final now = resolved(deviceReduced: deviceReduced), next = change(now);
    if (calm != null || next.calm != now.calm) return next;
    return DisplayLook(navigation: next.navigation, icons: next.icons, components: next.components, signIn: next.signIn);
  }

  DisplayLook withNavigation(NavLook look) => _copy(navigation: look);

  DisplayLook withIcons(IconLook look) => _copy(icons: look);

  /// A look that is all about motion switches the motion back on.
  DisplayLook withComponents(InkLook look) => _copy(components: look, calm: look.flows ? CalmScope.nothing : null);

  /// A look that is all about motion switches the motion back on for the sign-in screens alone.
  DisplayLook withSignIn(InkLook look) =>
      _copy(signIn: look, calm: look.flows && calm == CalmScope.everything ? CalmScope.components : null);

  /// The switch among the components: less motion on top of whichever look they have.
  DisplayLook withComponentsCalm(bool on) => _copy(calm: on ? CalmScope.components : CalmScope.nothing);

  DisplayLook _copy({NavLook? navigation, IconLook? icons, InkLook? components, InkLook? signIn, CalmScope? calm}) => DisplayLook(
    navigation: navigation ?? this.navigation,
    icons: icons ?? this.icons,
    components: components ?? this.components,
    signIn: signIn ?? this.signIn,
    calm: calm ?? this.calm,
  );

  /// The stored form. web/index.html reads `signIn` and `calm` from it to pick the opening video, so keep the names.
  String encode() => jsonEncode({
    'navigation': navigation.name,
    'icons': icons.name,
    'components': components.name,
    'signIn': signIn.name,
    'calm': ?calm?.name,
  });

  /// Reads [encode]'s form. Anything missing or unknown keeps its default.
  static DisplayLook decode(String? stored) {
    const initial = DisplayLook();
    if (stored == null) return initial;
    Object? json;
    try {
      json = jsonDecode(stored);
    } on FormatException {
      return initial;
    }
    if (json is! Map<String, Object?>) return initial;
    final map = json;
    T? pick<T extends Enum>(List<T> values, String key) => values.asNameMap()[map[key]];
    return initial._copy(
      navigation: pick(NavLook.values, 'navigation'),
      icons: pick(IconLook.values, 'icons'),
      components: pick(InkLook.values, 'components'),
      signIn: pick(InkLook.values, 'signIn'),
      calm: pick(CalmScope.values, 'calm'),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DisplayLook &&
      other.navigation == navigation &&
      other.icons == icons &&
      other.components == components &&
      other.signIn == signIn &&
      other.calm == calm;

  @override
  int get hashCode => Object.hash(navigation, icons, components, signIn, calm);
}

/// Hands the [DisplayLook] to the components under it and stops their motion when it says so (through
/// [MediaQueryData.disableAnimations], which every moving component already asks).
///
/// One stands around the whole app. The display page puts others around its examples, so each example is the real
/// component in the look it stands for.
class DisplayScope extends StatelessWidget {
  const DisplayScope({super.key, required this.look, required this.child});

  /// The choices; [DisplayLook.calm] may still be undecided.
  final DisplayLook look;
  final Widget child;

  /// The look around [context]. Without a scope (a component on its own, in a test) it is the app's default.
  static DisplayLook of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InheritedLook>()?.look ?? const DisplayLook(calm: CalmScope.nothing);

  /// Whether the device itself asks for less motion, whatever was chosen in the app.
  static bool deviceReducedOf(BuildContext context) => _DeviceMotion.maybeOf(context) ?? MediaQuery.disableAnimationsOf(context);

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // The device's own wish, also under another scope that already answered it.
    final device = _DeviceMotion.maybeOf(context) ?? media.disableAnimations;
    final look = this.look.resolved(deviceReduced: device);
    return _DeviceMotion(
      reduced: device,
      child: _InheritedLook(
        look: look,
        child: MediaQuery(data: media.copyWith(disableAnimations: look.componentsCalm), child: child),
      ),
    );
  }
}

/// Around the sign-in screens, the opening and the loading screen: they move unless the whole app stands still, also
/// when the shared components were asked to stand still.
class SignInMotion extends StatelessWidget {
  const SignInMotion({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final scope = context.dependOnInheritedWidgetOfExactType<_InheritedLook>();
    // No scope, no choice: the device's wish, as it is.
    if (scope == null || scope.look.signInCalm == media.disableAnimations) return child;
    return MediaQuery(data: media.copyWith(disableAnimations: scope.look.signInCalm), child: child);
  }
}

class _InheritedLook extends InheritedWidget {
  const _InheritedLook({required this.look, required super.child});

  final DisplayLook look;

  @override
  bool updateShouldNotify(_InheritedLook old) => old.look != look;
}

class _DeviceMotion extends InheritedWidget {
  const _DeviceMotion({required this.reduced, required super.child});

  final bool reduced;

  static bool? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_DeviceMotion>()?.reduced;

  @override
  bool updateShouldNotify(_DeviceMotion old) => old.reduced != reduced;
}
