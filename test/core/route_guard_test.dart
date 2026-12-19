import 'package:flutter_test/flutter_test.dart';

import 'package:companion/core/auth/session.dart';
import 'package:companion/core/routing/route_guard.dart';

import '../support/fakes.dart';

final _in = SignedIn(ownerStaff);

String? _go(SessionState s, String location, {bool? bootstrap, bool? done, bool offer = false, bool desktop = false}) => redirectFor(
  session: s,
  needsBootstrap: bootstrap,
  onboardingCompleted: done,
  location: Uri.parse(location),
  biometricOffer: offer,
  desktop: desktop,
);

void main() {
  group('while the app does not know yet', () {
    test('loading goes to the splash and remembers the link it was opened with', () {
      expect(_go(const SessionLoading(), '/invite?token=abc'), '/splash?from=%2Finvite%3Ftoken%3Dabc');
      expect(_go(const SessionLoading(), '/'), '/splash');
    });
    test('the splash stays put and keeps its link', () {
      expect(_go(const SessionLoading(), '/splash?from=%2Fchats'), isNull);
    });
    test('signed out with the bootstrap answer pending waits on the splash', () {
      expect(_go(const SignedOut(), '/chats'), '/splash?from=%2Fchats');
    });
    test('signed in with the onboarding answer pending waits on the splash', () {
      expect(_go(_in, '/chats'), '/splash?from=%2Fchats');
    });
    test('an unavailable session also waits on the splash, which offers a retry', () {
      expect(_go(const SessionUnavailable('x'), '/chats'), '/splash?from=%2Fchats');
    });
  });

  group('signed out', () {
    test('a fresh server sends everything to setup', () {
      expect(_go(const SignedOut(), '/login', bootstrap: true), '/setup');
      expect(_go(const SignedOut(), '/chats', bootstrap: true), '/setup');
      expect(_go(const SignedOut(), '/setup', bootstrap: true), isNull);
    });
    test('an existing studio sends setup to login and protected pages to login with a way back', () {
      expect(_go(const SignedOut(), '/setup', bootstrap: false), '/login');
      expect(_go(const SignedOut(), '/chats', bootstrap: false), '/login?from=%2Fchats');
      expect(_go(const SignedOut(), '/splash', bootstrap: false), '/login');
    });
    test('after the user signs out themselves, login does not offer the page they left', () {
      expect(_go(const SignedOut(userInitiated: true), '/settings', bootstrap: false), '/login');
    });
    test('login is open', () {
      expect(_go(const SignedOut(), '/login', bootstrap: false), isNull);
    });
    test('the app opened on a mailed link keeps it through the splash', () {
      for (final b in [true, false]) {
        expect(_go(const SignedOut(), '/splash?from=%2Finvite%3Ftoken%3Dabc', bootstrap: b), '/invite?token=abc');
        expect(_go(const SignedOut(), '/splash?from=%2Finvite%3Ftoken%3Dxyz', bootstrap: b), '/invite?token=xyz');
      }
    });
    test('the app opened on a protected page leads to login with a way back', () {
      expect(_go(const SignedOut(), '/splash?from=%2Fchats', bootstrap: false), '/login?from=%2Fchats');
    });
    test('mailed links are open in every case', () {
      for (final b in [true, false]) {
        expect(_go(const SignedOut(), '/invite?token=t', bootstrap: b), isNull);
      }
    });
    test('login after a deep link returns to it', () {
      expect(_go(_in, '/login?from=%2Fchats', done: true), '/chats');
    });
  });

  group('signed in', () {
    test('unfinished onboarding sends everything to onboarding', () {
      expect(_go(_in, '/chats', done: false), '/onboarding');
      expect(_go(_in, '/login', done: false), '/onboarding');
      expect(_go(_in, '/onboarding', done: false), isNull);
    });
    test('finished onboarding keeps the user out of auth pages and onboarding', () {
      expect(_go(_in, '/login', done: true), '/chats');
      expect(_go(_in, '/setup', done: true), '/chats');
      expect(_go(_in, '/onboarding', done: true), '/chats');
      expect(_go(_in, '/splash', done: true), '/chats');
      expect(_go(_in, '/', done: true), '/chats');
    });
    test('the splash returns to the remembered link', () {
      expect(_go(_in, '/splash?from=%2Fcalendar', done: true), '/calendar');
    });
    test('the conversations are the landing: there is no home page', () {
      expect(Paths.landing, Paths.chats);
    });
    test('an unsafe or auth-page return target is ignored', () {
      expect(_go(_in, '/splash?from=https%3A%2F%2Fevil.test', done: true), '/chats');
      expect(_go(_in, '/splash?from=%2Flogin', done: true), '/chats');
    });
    test('app pages are open and mailed links still open', () {
      expect(_go(_in, '/chats', done: true), isNull);
      expect(_go(_in, '/invite?token=t', done: true), isNull);
    });
  });

  test('the playground is always reachable (the route only exists in debug builds)', () {
    expect(_go(const SessionLoading(), '/playground'), isNull);
    expect(_go(const SignedOut(), '/playground', bootstrap: true), isNull);
  });

  group('the biometric offer', () {
    test('comes before onboarding and before the invite page, and holds every other page', () {
      expect(_go(_in, '/onboarding', done: false, offer: true), '/biometric');
      expect(_go(_in, '/invite?token=a', done: true, offer: true), '/biometric');
      expect(_go(_in, '/chats', done: true, offer: true), '/biometric');
      expect(_go(_in, '/biometric', done: false, offer: true), isNull);
    });
    test('once dealt with, the page sends the member on', () {
      expect(_go(_in, '/biometric', done: true), '/chats');
      expect(_go(_in, '/biometric', done: false), '/onboarding');
    });
  });

  group('computer home page', () {
    test('a computer opens on the home page after signing in, a phone on the conversations', () {
      expect(_go(_in, '/splash', done: true, desktop: true), '/home');
      expect(_go(_in, '/', done: true, desktop: true), '/home');
      expect(_go(_in, '/splash', done: true), '/chats');
    });
    test('a link kept through sign-in wins over the home page', () {
      expect(_go(_in, '/splash?from=%2Fcalendar', done: true, desktop: true), '/calendar');
    });
    test('a phone that opens the home page goes to the conversations; a computer stays', () {
      expect(_go(_in, '/home', done: true), '/chats');
      expect(_go(_in, '/home', done: true, desktop: true), isNull);
    });
  });

  group('sign-in with Google', () {
    test('the web return page opens signed out, also through the splash, so its code is not lost', () {
      for (final b in [true, false]) {
        expect(_go(const SignedOut(), '/auth/google?code=abc', bootstrap: b), isNull);
        expect(_go(const SignedOut(), '/splash?from=%2Fauth%2Fgoogle%3Fcode%3Dabc', bootstrap: b), '/auth/google?code=abc');
      }
    });
    test('once signed in, the return page moves on', () {
      expect(_go(_in, '/auth/google?code=abc', done: true), '/chats');
    });
    test('a member without a name or phone is held on the profile page until both are given', () {
      const noPhone = SessionStaff(id: 's2', name: 'דנה', email: 'dana@studio.com', phone: null, role: StaffRole.owner, isAdmin: true);
      const noName = SessionStaff(id: 's3', name: ' ', email: 'dana@studio.com', phone: '050-1234567', role: StaffRole.owner, isAdmin: true);
      for (final staff in [noPhone, noName]) {
        expect(_go(SignedIn(staff), '/chats', done: true), '/welcome');
        expect(_go(SignedIn(staff), '/invite?token=abc', done: true), '/welcome');
        expect(_go(SignedIn(staff), '/biometric', done: true, offer: true), '/welcome');
        expect(_go(SignedIn(staff), '/welcome', done: false), isNull);
      }
    });
    test('a complete profile leaves the profile page', () {
      expect(_go(_in, '/welcome', done: true), '/chats');
    });
  });
}
