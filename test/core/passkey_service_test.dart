import 'package:companion/core/auth/passkeys/passkey_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/passkey_fakes.dart';

void main() {
  ProviderContainer containerFor(FakePasskeys passkeys) {
    final container = ProviderContainer(
      overrides: [
        passkeyPlatformProvider.overrideWithValue(passkeys),
        passkeyRepositoryProvider.overrideWithValue(passkeys),
        passkeyDeviceStoreProvider.overrideWithValue(PasskeyDeviceStore(null)),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('sign-in names the passkey this device made, so the system asks for the biometric at once', () async {
    final passkeys = FakePasskeys();
    final service = containerFor(passkeys).read(passkeyServiceProvider);

    await service.signIn();
    await service.register();
    await service.signIn();

    expect(passkeys.loginCredentialIds, [null, 'x']);
  });
}
