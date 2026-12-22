import 'dart:convert';

import 'package:companion/app/display_look.dart';
import 'package:companion/app/theme_mode.dart';
import 'package:companion/features/settings/logic/display_words.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The choices of the display page: how they add up, what changes what, and how they are kept.
void main() {
  const still = CalmScope.nothing;

  group('kept on the device', () {
    test('starts from the saved choices and saves every change', () async {
      const saved = DisplayLook(navigation: NavLook.plain, icons: IconLook.regular, components: InkLook.gentle, signIn: InkLook.none, calm: CalmScope.components);
      SharedPreferences.setMockInitialValues({'display_look': saved.encode()});
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(overrides: [themePrefsProvider.overrideWithValue(prefs)]);
      addTearDown(c.dispose);
      final look = c.read(displayLookProvider);
      expect(look.value, saved);
      look.value = look.value.withComponents(InkLook.regular);
      expect(DisplayLook.decode(prefs.getString('display_look')).components, InkLook.regular);
    });

    test('a new device is lively, with the ink navigation and icons, and follows the device\'s own motion', () {
      const look = DisplayLook();
      expect((look.navigation, look.icons, look.components, look.signIn, look.calm), (NavLook.ink, IconLook.ink, InkLook.lively, InkLook.lively, null));
      expect(look.resolved(deviceReduced: false).calm, CalmScope.nothing);
      expect(look.resolved(deviceReduced: true).calm, CalmScope.everything);
    });

    test('something broken or unknown in the storage falls back to the defaults, one by one', () {
      for (final broken in [null, '', '[]', '{', '"x"', '{"components":7,"signIn":"wet"}']) {
        expect(DisplayLook.decode(broken), const DisplayLook(), reason: '$broken');
      }
      expect(DisplayLook.decode('{"signIn":"wet","components":"none"}'), const DisplayLook(components: InkLook.none));
    });

    test('web/index.html can read the names it looks for', () {
      final stored = jsonDecode(const DisplayLook(signIn: InkLook.none, calm: CalmScope.everything).encode()) as Map<String, Object?>;
      expect((stored['signIn'], stored['calm']), ('none', 'everything'));
    });
  });

  group('the switch over the whole app', () {
    test('sets the components and the sign-in together, never the navigation or the icons', () {
      const own = DisplayLook(navigation: NavLook.plain, icons: IconLook.regular, components: InkLook.none, signIn: InkLook.gentle, calm: still);
      for (final whole in [WholeLook.regular, WholeLook.gentle, WholeLook.lively]) {
        final after = own.withWhole(whole);
        expect(after.whole, whole);
        expect((after.components, after.signIn), (whole.look, whole.look));
        expect((after.navigation, after.icons), (NavLook.plain, IconLook.regular));
      }
    });

    test('less motion keeps the looks and stops everything; a look of motion starts it again', () {
      final calm = const DisplayLook(components: InkLook.none, signIn: InkLook.gentle, calm: still).withWhole(WholeLook.calm);
      expect(calm.whole, WholeLook.calm);
      expect((calm.components, calm.signIn), (InkLook.none, InkLook.gentle));
      expect((calm.componentsCalm, calm.signInCalm), (true, true));
      expect(calm.withWhole(WholeLook.regular).calm, still);
    });

    test('shows no choice of its own when the parts differ', () {
      expect(const DisplayLook(components: InkLook.gentle, calm: still).whole, isNull);
      expect(const DisplayLook(calm: CalmScope.components).whole, isNull);
      expect(const DisplayLook(components: InkLook.none, signIn: InkLook.none, calm: still).whole, isNull);
    });
  });

  group('one part', () {
    test('less motion can be added to every look of the components', () {
      for (final look in InkLook.values) {
        final calm = DisplayLook(components: look, calm: still).withComponentsCalm(true);
        expect((calm.components, calm.componentsCalm, calm.signInCalm), (look, true, false));
        expect(calm.withComponentsCalm(false).componentsCalm, isFalse);
      }
    });

    test('a look that is all about motion brings the motion back, a still one leaves it off', () {
      const calm = DisplayLook(calm: CalmScope.everything);
      expect(calm.withComponents(InkLook.gentle).calm, still);
      expect(calm.withComponents(InkLook.none).calm, CalmScope.everything);
      // The sign-in screens alone move again.
      expect(calm.withSignIn(InkLook.gentle).calm, CalmScope.components);
      expect(calm.withSignIn(InkLook.regular).calm, CalmScope.everything);
      expect(const DisplayLook(calm: CalmScope.components).withSignIn(InkLook.lively).calm, CalmScope.components);
    });

    test('choices that are not about motion go on following the device', () {
      const undecided = DisplayLook();
      for (final reduced in [false, true]) {
        final plain = undecided.changed((now) => now.withNavigation(NavLook.plain), deviceReduced: reduced);
        expect((plain.navigation, plain.calm), (NavLook.plain, null));
      }
      expect(undecided.changed((now) => now.withWhole(WholeLook.gentle), deviceReduced: true).calm, still);
      expect(undecided.changed((now) => now.withWhole(WholeLook.calm), deviceReduced: false).calm, CalmScope.everything);
    });
  });

  group('in words', () {
    test('the settings row names the choice, or says it is one\'s own', () {
      expect(displaySummary(const DisplayLook(calm: still)), 'חי');
      expect(displaySummary(const DisplayLook(calm: CalmScope.everything)), 'פחות תנועה');
      expect(displaySummary(const DisplayLook(components: InkLook.regular, calm: still)), 'אישי');
    });

    test('the line under the switch says what the parts are when they differ', () {
      String say(DisplayLook look) => wholeLookText(look, byDevice: false);
      expect(say(const DisplayLook(components: InkLook.none, signIn: InkLook.none, calm: still)), 'בחירה אישית: ללא דיו בכול.');
      expect(say(const DisplayLook(components: InkLook.gentle, calm: still)), 'בחירה אישית: רכיבים עדין, כניסה חי.');
      expect(say(const DisplayLook(calm: CalmScope.components)), 'בחירה אישית: חי בכול, פחות תנועה ברכיבים.');
      expect(say(const DisplayLook(components: InkLook.none, calm: CalmScope.components)), 'בחירה אישית: רכיבים ללא דיו עם פחות תנועה, כניסה חי.');
    });

    test('when only the device asks for less motion it says so', () {
      const calm = DisplayLook(calm: CalmScope.everything);
      expect(wholeLookText(calm, byDevice: true), contains('המכשיר ביקש'));
      expect(wholeLookText(calm, byDevice: false), isNot(contains('המכשיר')));
    });
  });
}
