import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;

import '../../../core/auth/session.dart';
import '../../../core/auth/session_controller.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/forms/submit_state.dart';
import '../../../core/platform/url_opener.dart';
import '../../../core/routing/app_facts.dart';
import '../../../core/studio/studio_repository.dart';
import '../../../core/forms/field_rules.dart';
import '../data/onboarding_models.dart';
import '../data/onboarding_repository.dart';
import 'wizard_state.dart';

final wizardProvider = NotifierProvider.autoDispose<WizardController, WizardState>(WizardController.new);

/// Drives first-run setup: loads what the server knows, keeps the drafts, saves each step as it is finished.
class WizardController extends Notifier<WizardState> {
  late final OnboardingRepository _repo = ref.read(onboardingRepositoryProvider);

  String get _staffId => (ref.read(sessionProvider) as SignedIn).staff.id;

  @override
  WizardState build() {
    Future.microtask(load);
    return const WizardState();
  }

  Future<void> load() async {
    state = state.copyWith(loading: true, clearLoadError: true);
    try {
      final staff = (ref.read(sessionProvider) as SignedIn).staff;
      final gaps = await _repo.gaps();
      final profile = await _repo.profile(staff.id);
      var calendar = CalendarStatus.notConnected;
      try {
        if (await _repo.calendarConnected(staff.id)) calendar = CalendarStatus.connected;
      } on AppError {
        // Not needed to finish setup; the calendar step checks again when opened.
      }
      final studioDone = await ref.read(studioRepositoryProvider).isOnboardingCompleted();
      final steps = [
        // A member who accepted an invitation by phone already gave both; one who joined with Google gives them here.
        if (!studioDone || gaps.any((g) => g.step == GapStep.name || g.step == GapStep.phone)) WizardStep.details,
        WizardStep.portfolio,
        WizardStep.hours,
        // The Google sign-in connects the calendar too; only a member who unticked it is asked again.
        if (calendar != CalendarStatus.connected) WizardStep.calendar,
        // The studio's team is the owner's setup, not the invited member's.
        if (!studioDone) WizardStep.invite,
      ];
      // Nothing required is missing: only the optional steps are left, so open at the first of them.
      final firstOptional = steps.where((s) => s == WizardStep.calendar || s == WizardStep.invite).firstOrNull;
      state = state.copyWith(
        loading: false,
        joining: studioDone,
        numberedSteps: steps,
        name: staff.name,
        phone: profile.phone ?? staff.phone ?? '',
        portfolio: profile.portfolioUrl ?? '',
        hours: profile.workHours.isEmpty ? defaultHours() : _hoursFrom(profile.workHours),
        calendar: calendar,
        step: gaps.isEmpty && firstOptional != null ? firstOptional : WizardStep.welcome,
      );
    } on AppError catch (error) {
      state = state.copyWith(loading: false, loadError: error);
    }
  }

  static List<DayHours> _hoursFrom(List<WorkWindow> windows) {
    final days = defaultHours();
    return [
      for (var d = 0; d < 7; d++)
        () {
          final w = windows.where((w) => w.dayOfWeek == d).firstOrNull;
          return w == null ? days[d].copyWith(active: false) : DayHours(active: true, from: w.start, to: w.end);
        }(),
    ];
  }

  // ---- navigation

  void start() => _go(state.numberedSteps.first);

  void back() {
    final i = state.numberedSteps.indexOf(state.step);
    _go(i <= 0 ? WizardStep.welcome : state.numberedSteps[i - 1]);
  }

  void _next() {
    final i = state.numberedSteps.indexOf(state.step);
    if (i >= 0 && i + 1 < state.numberedSteps.length) {
      _go(state.numberedSteps[i + 1]);
    } else {
      finish();
    }
  }

  void _go(WizardStep step) => state = state.copyWith(step: step, submit: const SubmitState());

  /// From the "incomplete" page to the step that fixes what the server named.
  void goToMissing() {
    final target = switch (state.missing?.step) {
      GapStep.name || GapStep.phone => WizardStep.details,
      GapStep.portfolio => WizardStep.portfolio,
      GapStep.hours => WizardStep.hours,
      null => WizardStep.details,
    };
    _go(target);
  }

  void clearField(String field) {
    if (!state.submit.fieldErrors.containsKey(field) && state.submit.error == null) return;
    state = state.copyWith(submit: SubmitState(fieldErrors: {...state.submit.fieldErrors}..remove(field)));
  }

  // ---- drafts

  void setName(String v) => state = state.copyWith(name: v);
  void setPhone(String v) => state = state.copyWith(phone: v);
  void setPortfolio(String v) => state = state.copyWith(portfolio: v);

  void setDay(int day, {bool? active, TimeOfDay? from, TimeOfDay? to}) {
    final hours = [...state.hours];
    hours[day] = hours[day].copyWith(active: active, from: from, to: to);
    state = state.copyWith(hours: hours, submit: const SubmitState());
  }

  // ---- saving a step

  Future<bool> _save(Map<String, String?> checks, Future<void> Function() action, {bool advance = true}) async {
    final errors = failedChecks(checks);
    if (errors.isNotEmpty) {
      state = state.copyWith(submit: SubmitState(fieldErrors: errors));
      return false;
    }
    state = state.copyWith(submit: const SubmitState(submitting: true));
    try {
      await action();
      state = state.copyWith(submit: const SubmitState());
      if (advance) _next();
      return true;
    } on AppError catch (error) {
      state = state.copyWith(submit: stateAfterFailure(error));
      return false;
    }
  }

  /// The member's full name and phone, both required; nothing is taken from Google.
  Future<bool> saveDetails() => _save(
    {'name': FieldRules.name(state.name), 'phone': FieldRules.phone(state.phone)},
    () async {
      final name = state.name.trim();
      final phone = state.phone.trim();
      await _repo.saveProfile(_staffId, name: name, phone: phone);
      final session = ref.read(sessionProvider);
      if (session is SignedIn) ref.read(sessionProvider.notifier).updateStaff(session.staff.copyWith(name: name, phone: phone));
    },
  );

  Future<bool> savePortfolio() => _save(
    {'portfolio': state.portfolio.trim().length >= 3 ? null : 'קישור לתיק עבודות או לאינסטגרם'},
    () => _repo.saveProfile(_staffId, portfolioUrl: state.portfolio.trim()),
  );

  Future<bool> saveHours() {
    final active = [for (var d = 0; d < 7; d++) if (state.hours[d].active) d];
    String? problem;
    if (active.isEmpty) {
      problem = 'חובה להגדיר לפחות יום עבודה אחד פעיל';
    } else if (active.any((d) => !_before(state.hours[d].from, state.hours[d].to))) {
      problem = 'שעת הסיום חייבת להיות אחרי שעת ההתחלה';
    }
    return _save(
      {'hours': problem},
      () => _repo.saveProfile(_staffId, workHours: [
        for (final d in active) WorkWindow(dayOfWeek: d, start: state.hours[d].from, end: state.hours[d].to),
      ]),
    );
  }

  static bool _before(TimeOfDay a, TimeOfDay b) => a.hour * 60 + a.minute < b.hour * 60 + b.minute;

  // ---- calendar

  /// Opens Google's consent page; the answer is picked up by [refreshCalendar] when the user comes back.
  Future<void> connectCalendar() async {
    state = state.copyWith(calendar: CalendarStatus.waiting, clearCalendarError: true);
    try {
      final url = await _repo.calendarAuthUrl(_staffId);
      final opened = await ref.read(urlOpenerProvider).open(Uri.parse(url));
      if (!opened) {
        state = state.copyWith(calendar: CalendarStatus.failed, calendarError: 'לא הצלחנו לפתוח את חלון גוגל. נסו שוב.');
      }
    } on AppError catch (error) {
      state = state.copyWith(calendar: CalendarStatus.failed, calendarError: error.message);
    }
  }

  /// Asks the server whether the member approved access; keeps waiting if not yet.
  Future<void> refreshCalendar() async {
    try {
      final connected = await _repo.calendarConnected(_staffId);
      if (connected) {
        state = state.copyWith(calendar: CalendarStatus.connected, clearCalendarError: true);
      } else if (state.calendar == CalendarStatus.waiting) {
        state = state.copyWith(calendar: CalendarStatus.notConnected);
      }
    } on AppError {
      // Keep what the page shows; the next return tries again.
    }
  }

  Future<void> disconnectCalendar() async {
    try {
      await _repo.disconnectCalendar(_staffId);
      state = state.copyWith(calendar: CalendarStatus.notConnected, clearCalendarError: true);
    } on AppError catch (error) {
      state = state.copyWith(calendarError: error.message);
    }
  }

  void continueFromCalendar() => _next();

  // ---- team

  Future<bool> inviteMember({required String name, required String email, required InviteRole role}) async {
    final lower = email.trim().toLowerCase();
    return _save(
      {
        'name': name.trim().length >= 2 ? null : 'השם חייב להכיל לפחות 2 תווים',
        'email': FieldRules.email(lower),
      },
      () async {
        final invite = await _repo.inviteMember(name: name.trim(), email: lower, role: role);
        state = state.copyWith(invite: invite, invitedName: name.trim(), invitedEmail: lower);
      },
      advance: false,
    );
  }

  void inviteAnother() => state = state.copyWith(clearInvite: true, submit: const SubmitState());

  void continueFromInvite() => _next();

  // ---- finishing

  Future<void> finish() async {
    state = state.copyWith(submit: const SubmitState(submitting: true));
    try {
      await _repo.complete();
      state = state.copyWith(step: WizardStep.allSet, submit: const SubmitState());
    } on AppError catch (error) {
      if (error.code == 'onboarding_incomplete') {
        OnboardingGap? missing;
        try {
          missing = (await _repo.gaps()).firstOrNull;
        } on AppError {
          // The message from the failed call still says what is missing.
        }
        state = state.copyWith(
          step: WizardStep.incomplete,
          submit: const SubmitState(),
          missing: missing ?? OnboardingGap(step: GapStep.phone, message: error.message),
        );
      } else {
        state = state.copyWith(submit: stateAfterFailure(error));
      }
    }
  }

  /// Leaves the wizard: the router sends a finished studio to home.
  void enterApp() => ref.invalidate(onboardingCompletedProvider);
}
