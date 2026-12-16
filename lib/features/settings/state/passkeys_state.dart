import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/passkeys/passkey_repository.dart';
import '../../../core/auth/passkeys/passkey_service.dart';
import '../../auth/state/biometric_offer.dart';

/// The signed-in member's passkeys (one per device they enabled Face ID or a fingerprint on).
final passkeysProvider = AsyncNotifierProvider.autoDispose<PasskeysNotifier, List<Passkey>>(PasskeysNotifier.new);

class PasskeysNotifier extends AsyncNotifier<List<Passkey>> {
  @override
  Future<List<Passkey>> build() => ref.read(passkeyRepositoryProvider).list();

  Future<void> refresh() async {
    state = await AsyncValue.guard(ref.read(passkeyRepositoryProvider).list);
  }

  /// Creates a passkey on this device. Throws what the platform or the server threw.
  Future<void> enable() async {
    final created = await ref.read(passkeyServiceProvider).register();
    ref.read(biometricOfferStoreProvider).markSeen();
    state = AsyncData([created, ...?state.value]);
  }

  Future<void> remove(Passkey passkey) async {
    await ref.read(passkeyRepositoryProvider).revoke(passkey.id);
    state = AsyncData([for (final p in state.value ?? const <Passkey>[]) if (p.id != passkey.id) p]);
  }
}
