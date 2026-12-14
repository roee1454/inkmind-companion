import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session.dart';
import '../../../core/auth/session_controller.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/platform/url_opener.dart';
import '../data/customer_bot_models.dart';
import '../data/settings_models.dart';
import '../data/settings_repository.dart';

/// Who is looking: admins (owners and admins) may change settings, an artist may only read them.
class SettingsViewer {
  const SettingsViewer({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  final String? id;
  final String? name;
  final String? email;
  final StaffRole? role;

  bool get signedIn => id != null;
  bool get isAdmin => role == StaffRole.owner || role == StaffRole.admin;
}

final settingsViewerProvider = Provider<SettingsViewer>((ref) {
  final session = ref.watch(sessionProvider);
  if (session is! SignedIn)
    return const SettingsViewer(id: null, name: null, email: null, role: null);
  final s = session.staff;
  return SettingsViewer(id: s.id, name: s.name, email: s.email, role: s.role);
});

/// One settings area loaded from the server: loading, error (with a retry) or data. A failed refresh keeps what is shown.
abstract class SettingsSection<T> extends AsyncNotifier<T> {
  Future<T> load();

  SettingsRepository get repo => ref.read(settingsRepositoryProvider);

  @override
  Future<T> build() => load();

  /// Retry after a failed first load.
  Future<void> retry() async {
    state = const AsyncLoading();
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // The error is in `state`; the page shows it.
    }
  }

  /// Reloads without blanking the page. A failure keeps the old data (or shows the error when there was none).
  Future<void> refresh() async {
    try {
      state = AsyncData(await load());
    } on AppError catch (e) {
      if (state.value == null) state = AsyncError(e, StackTrace.current);
    }
  }

  /// Puts a saved value on screen.
  void put(T value) => state = AsyncData(value);
}

// A failed first load shows its own retry button, so Riverpod must not keep retrying behind it.
AsyncNotifierProvider<N, T> _section<N extends SettingsSection<T>, T>(
  N Function() create,
) => AsyncNotifierProvider<N, T>(create, retry: (_, _) => null);

class StudioSection extends SettingsSection<StudioInfo> {
  @override
  Future<StudioInfo> load() => repo.studio();

  Future<void> rename(String name) async => put(await repo.renameStudio(name));
  Future<void> removeLogo() async => put(await repo.removeLogo());
}

class PolicySection extends SettingsSection<StudioPolicy> {
  @override
  Future<StudioPolicy> load() => repo.policy();

  /// Saves what is given and shows the answer. Throws [AppError] with the server's field messages.
  Future<void> save({
    String? paymentInstructions,
    String? reviewLink,
    int? cancellationCutoffHours,
    String? healthDeclarationFormUrl,
    int? healthDeclarationValidityMonths,
    bool? depositRequired,
    int? depositAmount,
  }) async => put(
    await repo.updatePolicy(
      paymentInstructions: paymentInstructions,
      reviewLink: reviewLink,
      cancellationCutoffHours: cancellationCutoffHours,
      healthDeclarationFormUrl: healthDeclarationFormUrl,
      healthDeclarationValidityMonths: healthDeclarationValidityMonths,
      depositRequired: depositRequired,
      depositAmount: depositAmount,
    ),
  );
}

class ProjectPolicySection extends SettingsSection<ProjectPolicy> {
  @override
  Future<ProjectPolicy> load() => repo.projectPolicy();

  Future<void> save(Map<String, Object?> changes) async =>
      put(await repo.updateProjectPolicy(changes));
}

class BotSection extends SettingsSection<BotSettings> {
  @override
  Future<BotSettings> load() => repo.bot();

  Future<void> save(Map<String, Object?> changes) async =>
      put(await repo.updateBot(changes));
}

/// The new bot engine's settings (the "בוט לקוחות" page).
class CustomerBotSection extends SettingsSection<CustomerBotSettings> {
  @override
  Future<CustomerBotSettings> load() => repo.customerBot();

  Future<void> save(Map<String, Object?> changes) async =>
      put(await repo.updateCustomerBot(changes));
}

class WhatsAppSection extends SettingsSection<WhatsAppOverview> {
  @override
  Future<WhatsAppOverview> load() =>
      repo.whatsapp(admin: ref.read(settingsViewerProvider).isAdmin);
}

class CalendarConnectionsSection
    extends SettingsSection<List<CalendarConnection>> {
  @override
  Future<List<CalendarConnection>> load() => repo.calendarConnections();
}

class ClosuresSection extends SettingsSection<List<Closure>> {
  @override
  Future<List<Closure>> load() async => _byDate(await repo.closures());

  static List<Closure> _byDate(List<Closure> l) =>
      [...l]..sort((a, b) => a.date.compareTo(b.date));

  void _change(List<Closure> Function(List<Closure>) f) {
    final now = state.value;
    if (now != null) state = AsyncData(_byDate(f(now)));
  }

  Future<void> add({
    required String date,
    String? reason,
    required bool recurring,
  }) async {
    final created = await repo.addClosure(
      date: date,
      reason: reason,
      recurring: recurring,
    );
    _change((l) => [...l, created]);
  }

  /// Closes the studio for a holiday in every year. The server adds the days, so the list is read again.
  Future<Holiday> closeHoliday(String key) async {
    final holiday = await repo.closeHoliday(key);
    await refresh();
    return holiday;
  }

  Future<void> openHoliday(String key) async {
    await repo.openHoliday(key);
    _change(
      (l) => [
        for (final c in l)
          if (c.holidayKey != key) c,
      ],
    );
  }

  Future<void> edit(String id, {String? date, String? reason}) async {
    final saved = await repo.updateClosure(id, date: date, reason: reason);
    _change((l) => [for (final c in l) c.id == id ? saved : c]);
  }

  Future<void> remove(String id) async {
    await repo.removeClosure(id);
    _change(
      (l) => [
        for (final c in l)
          if (c.id != id) c,
      ],
    );
  }
}

class FaqSection extends SettingsSection<List<FaqEntry>> {
  @override
  Future<List<FaqEntry>> load() => repo.faq();

  void _change(List<FaqEntry> Function(List<FaqEntry>) f) {
    final now = state.value;
    if (now != null) state = AsyncData(f(now));
  }

  Future<void> add({required String question, required String answer}) async {
    final created = await repo.addFaq(question: question, answer: answer);
    _change((l) => [...l, created]);
  }

  Future<void> edit(
    String id, {
    required String question,
    required String answer,
  }) async {
    final saved = await repo.updateFaq(id, question: question, answer: answer);
    _change((l) => [for (final f in l) f.id == id ? saved : f]);
  }

  Future<void> remove(String id) async {
    await repo.removeFaq(id);
    _change(
      (l) => [
        for (final f in l)
          if (f.id != id) f,
      ],
    );
  }
}

final studioProvider = _section<StudioSection, StudioInfo>(StudioSection.new);
final policyProvider = _section<PolicySection, StudioPolicy>(PolicySection.new);
final projectPolicyProvider = _section<ProjectPolicySection, ProjectPolicy>(
  ProjectPolicySection.new,
);
final botProvider = _section<BotSection, BotSettings>(BotSection.new);
final customerBotProvider = _section<CustomerBotSection, CustomerBotSettings>(
  CustomerBotSection.new,
);
final whatsappProvider = _section<WhatsAppSection, WhatsAppOverview>(
  WhatsAppSection.new,
);
final calendarConnectionsProvider =
    _section<CalendarConnectionsSection, List<CalendarConnection>>(
      CalendarConnectionsSection.new,
    );
final closuresProvider = _section<ClosuresSection, List<Closure>>(
  ClosuresSection.new,
);

/// The signed-in member's access tokens, newest first.
class AccessTokensSection extends SettingsSection<List<AccessToken>> {
  @override
  Future<List<AccessToken>> load() => repo.accessTokens();

  /// Makes a token and puts it at the top of the list; the caller shows the secret once.
  Future<CreatedAccessToken> create({
    required String name,
    int? expiresInDays,
  }) async {
    final created = await repo.createAccessToken(
      name: name,
      expiresInDays: expiresInDays,
    );
    put([created.token, ...?state.value]);
    return created;
  }

  Future<void> revoke(String id) async {
    await repo.revokeAccessToken(id);
    await refresh();
  }
}

final accessTokensProvider = _section<AccessTokensSection, List<AccessToken>>(
  AccessTokensSection.new,
);
final faqProvider = _section<FaqSection, List<FaqEntry>>(FaqSection.new);

/// The holiday list is fetched when the sheet opens and dropped when it closes. The flag asks for the minor holidays and fasts too.
final holidaysProvider = FutureProvider.autoDispose.family<List<Holiday>, bool>(
  (ref, includeMinor) =>
      ref.read(settingsRepositoryProvider).holidays(includeMinor: includeMinor),
  retry: (_, _) => null,
);

/// Where connecting the signed-in member's Google calendar stands while Google's page is open.
enum CalendarLinkStatus { idle, waiting, failed }

class CalendarLinkState {
  const CalendarLinkState({this.status = CalendarLinkStatus.idle, this.error});

  final CalendarLinkStatus status;
  final String? error;
}

/// Connecting happens on Google's page; coming back to the app (or tapping "check") asks the server what happened.
class CalendarLink extends Notifier<CalendarLinkState> {
  @override
  CalendarLinkState build() => const CalendarLinkState();

  Future<void> connect() async {
    final me = ref.read(settingsViewerProvider).id;
    if (me == null) return;
    state = const CalendarLinkState(status: CalendarLinkStatus.waiting);
    try {
      final url = await ref
          .read(settingsRepositoryProvider)
          .calendarAuthUrl(me);
      final opened = await ref.read(urlOpenerProvider).open(Uri.parse(url));
      if (!opened)
        state = const CalendarLinkState(
          status: CalendarLinkStatus.failed,
          error: 'לא הצלחנו לפתוח את חלון גוגל. נסו שוב.',
        );
    } on AppError catch (e) {
      state = CalendarLinkState(
        status: CalendarLinkStatus.failed,
        error: e.message,
      );
    }
  }

  /// Asks the server whether the member approved. Not approved yet means "not connected": they can start again.
  Future<void> check() async {
    final me = ref.read(settingsViewerProvider).id;
    await ref.read(calendarConnectionsProvider.notifier).refresh();
    final connected =
        ref
            .read(calendarConnectionsProvider)
            .value
            ?.any((c) => c.staffId == me) ??
        false;
    if (connected || state.status == CalendarLinkStatus.waiting)
      state = const CalendarLinkState();
  }

  /// Unlinks [staffId] (the member's own calendar, or anyone's for an admin) and reloads who is connected.
  Future<void> disconnect(String staffId) async {
    await ref.read(settingsRepositoryProvider).disconnectCalendar(staffId);
    await ref.read(calendarConnectionsProvider.notifier).refresh();
  }
}

final calendarLinkProvider = NotifierProvider<CalendarLink, CalendarLinkState>(
  CalendarLink.new,
);
