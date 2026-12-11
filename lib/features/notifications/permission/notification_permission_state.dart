import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/theme_mode.dart' show themePrefsProvider;
import '../../../core/platform/notification_permission.dart';

/// How long "not now" keeps the automatic offer away, and after how many of them it stops for good (the banner on the
/// notifications page and the settings stay available).
const notificationSnooze = Duration(days: 7);
const notificationMaxDeferrals = 3;

/// After the system dialog was answered with "don't allow" the app does not offer again for this long.
const notificationRefusedSnooze = Duration(days: 30);

const _untilKey = 'notification_offer_until';
const _deferralsKey = 'notification_offer_deferrals';
const _bannerUntilKey = 'notification_banner_until';

/// Remembers what the user said to the friendly offer, so it neither nags nor repeats. Kept in the app's preferences
/// (memory only in tests).
class NotificationOfferStore {
  NotificationOfferStore(this._prefs);

  final SharedPreferences? _prefs;
  final _memory = <String, int>{};

  int _get(String key) => _prefs?.getInt(key) ?? _memory[key] ?? 0;

  void _set(String key, int value) {
    _memory[key] = value;
    _prefs?.setInt(key, value);
  }

  /// False while snoozed, and once the user put it off [notificationMaxDeferrals] times.
  bool canOffer(DateTime now) =>
      now.millisecondsSinceEpoch >= _get(_untilKey) &&
      _get(_deferralsKey) < notificationMaxDeferrals;

  /// "Not now" (or the sheet was closed without choosing).
  void deferred(DateTime now) {
    _set(_deferralsKey, _get(_deferralsKey) + 1);
    _set(_untilKey, now.add(notificationSnooze).millisecondsSinceEpoch);
  }

  /// The system dialog was shown and the answer was no.
  void refused(DateTime now) => _set(
    _untilKey,
    now.add(notificationRefusedSnooze).millisecondsSinceEpoch,
  );

  bool bannerVisible(DateTime now) =>
      now.millisecondsSinceEpoch >= _get(_bannerUntilKey);

  void hideBanner(DateTime now) => _set(
    _bannerUntilKey,
    now.add(const Duration(days: 14)).millisecondsSinceEpoch,
  );
}

final notificationOfferStoreProvider = Provider<NotificationOfferStore>(
  (ref) => NotificationOfferStore(ref.watch(themePrefsProvider)),
);

/// The permission as the app sees it. Re-read when the app comes back to the front, because the user may have
/// changed it in the device settings meanwhile.
class NotificationPermissionController
    extends AsyncNotifier<NotificationPermission> {
  late final _observer = _ResumeObserver(refresh);

  @override
  Future<NotificationPermission> build() {
    WidgetsBinding.instance.addObserver(_observer);
    ref.onDispose(() => WidgetsBinding.instance.removeObserver(_observer));
    return ref.read(notificationPermissionServiceProvider).status();
  }

  Future<void> refresh() async {
    final next = await ref.read(notificationPermissionServiceProvider).status();
    if (ref.mounted) state = AsyncData(next);
  }

  /// Opens the system dialog. Call it directly from a tap handler, before any `await`.
  Future<NotificationPermission> request() async {
    final result = await ref
        .read(notificationPermissionServiceProvider)
        .request();
    if (ref.mounted) state = AsyncData(result);
    if (result != NotificationPermission.granted)
      ref.read(notificationOfferStoreProvider).refused(DateTime.now());
    return result;
  }

  Future<bool> openSettings() =>
      ref.read(notificationPermissionServiceProvider).openSettings();
}

final notificationPermissionProvider =
    AsyncNotifierProvider<
      NotificationPermissionController,
      NotificationPermission
    >(NotificationPermissionController.new);

class _ResumeObserver with WidgetsBindingObserver {
  _ResumeObserver(this._onResume);

  final Future<void> Function() _onResume;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _onResume();
  }
}
