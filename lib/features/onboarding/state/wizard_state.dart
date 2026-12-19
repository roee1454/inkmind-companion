import 'package:material_ui/material_ui.dart' show TimeOfDay;

import '../../../core/errors/app_error.dart';
import '../../../core/forms/submit_state.dart';
import '../data/onboarding_models.dart';

/// The pages of the wizard. The numbered ones are the steps; the others bracket them.
enum WizardStep { welcome, details, portfolio, hours, calendar, invite, allSet, incomplete }

enum CalendarStatus { notConnected, waiting, connected, failed }

/// A day's working hours as edited: one window per day.
class DayHours {
  const DayHours({required this.active, required this.from, required this.to});

  final bool active;
  final TimeOfDay from;
  final TimeOfDay to;

  DayHours copyWith({bool? active, TimeOfDay? from, TimeOfDay? to}) =>
      DayHours(active: active ?? this.active, from: from ?? this.from, to: to ?? this.to);
}

/// Sunday to Saturday, as the server counts days (0 = Sunday).
const dayNames = ['ראשון', 'שני', 'שלישי', 'רביעי', 'חמישי', 'שישי', 'שבת'];

/// What a new studio gets: Sunday to Thursday 9-18, Friday 9-14, Saturday closed.
List<DayHours> defaultHours() => [
  for (var d = 0; d < 7; d++)
    DayHours(
      active: d < 6,
      from: const TimeOfDay(hour: 9, minute: 0),
      to: d == 5 ? const TimeOfDay(hour: 14, minute: 0) : const TimeOfDay(hour: 18, minute: 0),
    ),
];

class WizardState {
  const WizardState({
    this.loading = true,
    this.joining = false,
    this.loadError,
    this.step = WizardStep.welcome,
    this.numberedSteps = const [WizardStep.details, WizardStep.portfolio, WizardStep.hours, WizardStep.calendar, WizardStep.invite],
    this.name = '',
    this.phone = '',
    this.portfolio = '',
    this.hours = const [],
    this.submit = const SubmitState(),
    this.calendar = CalendarStatus.notConnected,
    this.calendarError,
    this.invite,
    this.invitedName,
    this.invitedEmail,
    this.missing,
  });

  final bool loading;

  /// The studio is already set up and this member joined it by invitation: only their own details are asked.
  final bool joining;
  final AppError? loadError;
  final WizardStep step;

  /// The steps with a "step n of m" label, in order. The calendar step is left out when the Google sign-in already
  /// connected the calendar.
  final List<WizardStep> numberedSteps;

  /// The member's full name, asked with the phone on the details step.
  final String name;
  final String phone;
  final String portfolio;
  final List<DayHours> hours;
  final SubmitState submit;
  final CalendarStatus calendar;
  final String? calendarError;

  /// Set once a team member was invited, until another is started.
  final TeamInvite? invite;
  final String? invitedName;
  final String? invitedEmail;

  /// What the server said was missing when finishing failed.
  final OnboardingGap? missing;

  /// The wizard counts the final "all set" page as the last step.
  int get total => numberedSteps.length + 1;

  /// 1-based position of [step], or null for the pages that carry no number.
  int? get number {
    final i = numberedSteps.indexOf(step);
    if (i >= 0) return i + 1;
    return step == WizardStep.incomplete ? total : null;
  }

  WizardState copyWith({
    bool? loading,
    bool? joining,
    AppError? loadError,
    bool clearLoadError = false,
    WizardStep? step,
    List<WizardStep>? numberedSteps,
    String? name,
    String? phone,
    String? portfolio,
    List<DayHours>? hours,
    SubmitState? submit,
    CalendarStatus? calendar,
    String? calendarError,
    bool clearCalendarError = false,
    TeamInvite? invite,
    String? invitedName,
    String? invitedEmail,
    bool clearInvite = false,
    OnboardingGap? missing,
  }) => WizardState(
    loading: loading ?? this.loading,
    joining: joining ?? this.joining,
    loadError: clearLoadError ? null : (loadError ?? this.loadError),
    step: step ?? this.step,
    numberedSteps: numberedSteps ?? this.numberedSteps,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    portfolio: portfolio ?? this.portfolio,
    hours: hours ?? this.hours,
    submit: submit ?? this.submit,
    calendar: calendar ?? this.calendar,
    calendarError: clearCalendarError ? null : (calendarError ?? this.calendarError),
    invite: clearInvite ? null : (invite ?? this.invite),
    invitedName: clearInvite ? null : (invitedName ?? this.invitedName),
    invitedEmail: clearInvite ? null : (invitedEmail ?? this.invitedEmail),
    missing: missing ?? this.missing,
  );
}
