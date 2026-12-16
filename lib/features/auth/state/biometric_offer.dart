import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/theme_mode.dart';
import '../../../core/auth/passkeys/passkey_platform.dart';
import '../../../core/auth/passkeys/passkey_service.dart';
import 'submit_state.dart';
import '../../../core/forms/submit_state.dart';

/// True right after a member's very first sign-in (the owner creating the studio, a team member accepting an invitation):
/// the router then shows the page that offers Face ID or a fingerprint once, before anything else. Other members get the
/// sheet of `BiometricOfferGate` instead.
final biometricOfferPendingProvider = NotifierProvider<BiometricOfferPending, bool>(BiometricOfferPending.new);

class BiometricOfferPending extends Notifier<bool> {
  @override
  bool build() => false;

  /// Called before the new session is adopted, so the router sees it in the same step.
  void offer() => state = true;

  void done() {
    ref.read(biometricOfferStoreProvider).markSeen();
    state = false;
  }
}

/// Whether this device has already been offered Face ID or a fingerprint (or has it on). The sheet after a normal sign-in
/// is asked once per device, so a "not now" is final; the settings page stays the way back.
class BiometricOfferStore {
  BiometricOfferStore(this._prefs);

  static const _key = 'biometric_offer_seen';

  final SharedPreferences? _prefs;
  bool _memory = false;

  bool get seen => _prefs?.getBool(_key) ?? _memory;

  void markSeen() {
    _memory = true;
    _prefs?.setBool(_key, true);
  }
}

final biometricOfferStoreProvider = Provider<BiometricOfferStore>((ref) => BiometricOfferStore(ref.watch(themePrefsProvider)));

final biometricOfferFormProvider = NotifierProvider.autoDispose<BiometricOfferForm, SubmitState>(BiometricOfferForm.new);

class BiometricOfferForm extends SubmitNotifier {
  /// Creates the passkey on this device. A closed dialog is not a failure and leaves the page as it was.
  Future<bool> enable() async {
    final ok = await submit(checks: const {}, action: () async => ref.read(passkeyServiceProvider).register());
    if (!ok && state.error?.code == passkeyCancelled.code) state = const SubmitState();
    return ok;
  }
}
