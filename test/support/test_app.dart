import 'finders.dart';
import 'package:companion/core/auth/google/google_sign_in_service.dart';
import 'package:companion/core/auth/passkeys/passkey_service.dart';
import 'package:companion/app/app.dart';
import 'package:companion/app/app_router.dart';
import 'package:companion/app/launch_loader.dart';
import 'package:companion/ui/ui.dart' show AppLoader;
import 'package:companion/core/auth/session_controller.dart';
import 'package:companion/core/auth/token_store.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/live/live_stream.dart';
import 'package:companion/features/auth/data/account_repository.dart';
import 'package:companion/core/platform/url_opener.dart';
import 'package:companion/core/studio/studio_repository.dart';
import 'package:companion/features/onboarding/data/onboarding_repository.dart';
import 'package:companion/features/settings/data/settings_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import '../features/settings/settings_support.dart';
import 'fakes.dart';
import 'google_fakes.dart';
import 'passkey_fakes.dart';

class TestApp {
  TestApp({
    FakeAuthRepository? auth,
    FakeAccountRepository? accounts,
    FakeStudioRepository? studio,
    FakeOnboardingRepository? onboarding,
    FakeUrlOpener? opener,
    TokenStore? store,
    FakePasskeys? passkeys,
    FakeGoogleSignIn? google,
    LiveStream? live,
    List<Override> overrides = const [],
  }) : google = google ?? FakeGoogleSignIn(),
       passkeys = passkeys ?? FakePasskeys(supported: false),
       auth = auth ?? FakeAuthRepository(),
       accounts = accounts ?? FakeAccountRepository(),
       studio = studio ?? FakeStudioRepository(),
       onboarding = onboarding ?? FakeOnboardingRepository(),
       opener = opener ?? FakeUrlOpener(),
       store = store ?? MemoryTokenStore() {
    // A finished studio with no scripted answer has nothing missing for its member either.
    if (onboarding == null && this.studio.completed) this.onboarding.gapList = const [];
    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(this.auth),
        accountRepositoryProvider.overrideWithValue(this.accounts),
        studioRepositoryProvider.overrideWithValue(this.studio),
        onboardingRepositoryProvider.overrideWithValue(this.onboarding),
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
        urlOpenerProvider.overrideWithValue(this.opener),
        tokenStoreProvider.overrideWithValue(this.store),
        passkeyPlatformProvider.overrideWithValue(this.passkeys),
        passkeyRepositoryProvider.overrideWithValue(this.passkeys),
        googleSignInServiceProvider.overrideWithValue(this.google),
        // No server behind these tests: the live stream stays closed, unless a test speaks on one of its own.
        liveStreamProvider.overrideWith((ref) {
          final stream = live ?? LiveStream(baseUrl: 'http://unused', session: const NoSession(), enabled: false);
          ref.onDispose(stream.dispose);
          return stream;
        }),
        ...overrides,
      ],
    );
  }

  final FakeAuthRepository auth;
  final FakeAccountRepository accounts;
  final FakeStudioRepository studio;
  final FakeOnboardingRepository onboarding;
  final FakeUrlOpener opener;
  final TokenStore store;
  final FakePasskeys passkeys;
  final FakeGoogleSignIn google;
  late final ProviderContainer container;

  String get location => topLocation(container.read(routerProvider)).toString();

  /// Starts the app on a phone-sized view and lets startup finish.
  Future<void> pump(WidgetTester tester, {Size size = const Size(900, 1600)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const InkmindApp()));
    await settle(tester);
    // The loading screen's moment after the (missing) opening video: alive, at rest, fade.
    final overlay = find.descendant(of: find.byType(LaunchLoader), matching: find.byType(AppLoader));
    for (var i = 0; i < 300 && overlay.evaluate().isNotEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
}

/// Startup and redirects are a few async hops; the loader animates forever, so pumpAndSettle cannot be used.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
