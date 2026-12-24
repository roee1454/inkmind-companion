import 'dart:io';

import 'package:companion/core/auth/passkeys/associated_domain_io.dart';
import 'package:companion/core/auth/passkeys/passkey_platform.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:passkeys/authenticator.dart';
import 'package:passkeys/availability.dart';
import 'package:passkeys/types.dart';

void main() {
  group('on an iPhone', () {
    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.iOS);
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    Future<bool> supported({required bool ios, required bool associated}) =>
        DevicePasskeyPlatform(authenticator: _Authenticator(ios: ios), associated: () async => associated).isSupported();

    test('Face ID is offered only when the system knows passkeys and this copy may use the domain', () async {
      expect(await supported(ios: true, associated: true), isTrue);
      expect(await supported(ios: true, associated: false), isFalse, reason: 'installed with a free Apple account');
      expect(await supported(ios: false, associated: true), isFalse, reason: 'iOS 15');
    });
  });

  group('a refusal of the system', () {
    Future<AppError> refusal(Exception error) async {
      try {
        await DevicePasskeyPlatform(authenticator: _Authenticator(error: error)).get(_options);
      } on AppError catch (e) {
        return e;
      }
      fail('nothing thrown');
    }

    test('closing the dialog is a cancel, which no screen shows', () async {
      expect(await refusal(PasskeyAuthCancelledException()), same(passkeyCancelled));
    });

    test('an app the domain does not know points to Google', () async {
      final error = await refusal(DomainNotAssociatedException('Application with identifier x is not associated with domain y'));
      expect(error.code, 'passkey_domain');
      expect(error.message, contains('Google'));
    });

    test('an iOS code the plugin passes on as it is becomes the general message', () async {
      for (final code in ['failed', 'unknown', 'notHandled', 'invalidResponse']) {
        expect((await refusal(PlatformException(code: code, message: 'raw'))).code, 'passkey_failed', reason: code);
      }
    });
  });

  group('the profile inside the app', () {
    late Directory app;
    setUp(() => app = Directory.systemTemp.createTempSync('runner_app'));
    tearDown(() => app.deleteSync(recursive: true));

    /// A profile is a signed envelope: bytes that are no text around a plain property list.
    Future<bool> signedWith(String entitlements) {
      File('${app.path}/embedded.mobileprovision').writeAsBytesSync([0x30, 0x82, 0xff, 0x00, ...'<plist>$entitlements</plist>'.codeUnits, 0xfe]);
      return hasAssociatedDomains(appFolder: app.path);
    }

    test('says whether this copy may use the domain', () async {
      expect(await signedWith('<key>application-identifier</key>'), isFalse);
      expect(await signedWith('<key>com.apple.developer.associated-domains</key><string>*</string>'), isTrue);
    });

    test('is not there in a copy from the store, which may', () async {
      expect(await hasAssociatedDomains(appFolder: app.path), isTrue);
    });
  });
}

const _options = {'rpId': 'studio.test', 'challenge': 'AAAA', 'timeout': 60000, 'userVerification': 'required', 'allowCredentials': <Object>[]};

class _Authenticator extends Fake implements PasskeyAuthenticator {
  _Authenticator({this.ios = true, this.error});

  final bool ios;
  final Exception? error;

  @override
  GetAvailability getAvailability() => _Availability(ios);

  @override
  Future<AuthenticateResponseType> authenticate(AuthenticateRequestType request) async => throw error!;
}

class _Availability extends Fake implements GetAvailability {
  _Availability(this.supported);

  final bool supported;

  @override
  Future<AvailabilityTypeIOS> iOS() async => AvailabilityTypeIOS(hasPasskeySupport: supported, hasBiometrics: true, isNative: true);
}
