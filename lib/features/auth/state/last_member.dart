import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/theme_mode.dart';
import '../../../core/auth/session.dart';
import '../../../core/auth/session_controller.dart';

/// The first name of whoever last signed in on this device, so the login page can greet them by name when they come
/// back. Kept on the device only, and replaced by the next person who signs in.
class LastMemberStore {
  LastMemberStore(this._prefs);

  static const _key = 'last_member_first_name';

  final SharedPreferences? _prefs;
  String? _memory;

  String? get firstName => _prefs?.getString(_key) ?? _memory;

  void remember(String fullName) {
    final first = fullName.trim().split(RegExp(r'\s+')).first;
    if (first.isEmpty || first == firstName) return;
    _memory = first;
    _prefs?.setString(_key, first);
  }
}

final lastMemberStoreProvider = Provider<LastMemberStore>((ref) => LastMemberStore(ref.watch(themePrefsProvider)));

/// Keeps [LastMemberStore] up to date with the session. The app watches it from its root, so a session that was
/// restored at startup is remembered too, not only one that began on the login page.
final lastMemberProvider = Provider<void>((ref) {
  ref.listen(sessionProvider, (_, session) {
    if (session is SignedIn) ref.read(lastMemberStoreProvider).remember(session.staff.name);
  }, fireImmediately: true);
});
