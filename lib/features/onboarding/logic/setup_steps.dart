import '../../../core/routing/route_guard.dart' show Paths;
import '../../../ui/ui.dart';
import '../../settings/logic/bot_journey.dart' show BotStep;
import '../../settings/settings_paths.dart';
import '../data/setup_repository.dart';

/// The three stages, in order. The names are the owner's words (2026-12-20).
const setupStageNames = {1: 'לפני שמתחילים', 2: 'שהבוט יענה טוב יותר', 3: 'לסיום'};

/// What the studio misses while a stage is open: the line under its name.
const setupStageWhy = {
  1: 'בלי אלה הבוט לא יכול לקבוע תורים',
  2: 'הבוט עובד גם בלי, אבל יעביר אליך יותר שאלות',
  3: 'נוחות לצוות, ולא משהו שהלקוח מרגיש',
};

/// How a step is shown: its mark, its name, what happens without it, and the page that sets it.
class SetupStepInfo {
  const SetupStepInfo({
    required this.title,
    required this.why,
    required this.path,
    this.icon,
    this.brandAsset,
    this.doneLabel = 'הוגדר',
  });

  final String title;
  final String why;
  final String path;
  final AppGlyph? icon;

  /// A brand's mark (WhatsApp, Google Calendar) instead of [icon].
  final String? brandAsset;
  final String doneLabel;
}

extension SetupStepInfoOf on SetupStepId {
  SetupStepInfo get info => switch (this) {
    SetupStepId.whatsapp => const SetupStepInfo(
      title: 'וואטסאפ',
      why: 'הקו שהלקוחות כותבים אליו. בלי חיבור אין שיחות.',
      path: SettingsPaths.whatsapp,
      brandAsset: 'assets/brands/whatsapp.svg',
      doneLabel: 'מחובר',
    ),
    SetupStepId.workHours => const SetupStepInfo(
      title: 'שעות עבודה',
      why: 'הבוט מציע ללקוחות רק זמנים בתוך שעות העבודה של כל אמן.',
      path: Paths.team,
      icon: AppIcons.clock,
    ),
    SetupStepId.googleCalendar => const SetupStepInfo(
      title: 'יומן גוגל',
      why: 'כדי שהבוט לא יקבע תור על אירוע פרטי שלך.',
      path: SettingsPaths.calendar,
      brandAsset: 'assets/brands/google_calendar.svg',
      doneLabel: 'מחובר',
    ),
    SetupStepId.payment => SetupStepInfo(
      title: 'תשלום ומקדמה',
      why: 'איך משלמים וכמה מקדמה, כדי שהבוט ישלח את ההוראות.',
      path: SettingsPaths.botStep(BotStep.formDeposit.number),
      icon: AppIcons.wallet,
    ),
    SetupStepId.faq => const SetupStepInfo(
      title: 'שאלות נפוצות',
      why: 'תשובות קבועות על מחיר, כאב, גיל ועוד.',
      path: SettingsPaths.botFaq,
      icon: AppIcons.helpCircle,
    ),
    SetupStepId.healthForm => SetupStepInfo(
      title: 'הצהרת בריאות',
      why: 'קישור לטופס שהבוט שולח לפני כל תור.',
      path: SettingsPaths.botStep(BotStep.formDeposit.number),
      icon: AppIcons.health,
    ),
    SetupStepId.policies => SetupStepInfo(
      title: 'מדיניות תיקונים',
      why: 'מתי תיקון אחרי הקעקוע בחינם, כדי שהבוט יענה על זה.',
      path: SettingsPaths.botStep(BotStep.after.number),
      icon: AppIcons.fileText,
    ),
    SetupStepId.closures => const SetupStepInfo(
      title: 'חגים וימי סגירה',
      why: 'ייבוא חגים בלחיצה, כדי שלא ייקבעו תורים בחג.',
      path: Paths.closures,
      icon: AppIcons.closures,
    ),
    SetupStepId.portfolio => const SetupStepInfo(
      title: 'תיק עבודות',
      why: 'קישור שהבוט שולח למי שמבקש לראות עבודות.',
      path: Paths.team,
      icon: AppIcons.image,
    ),
    SetupStepId.pastChats => const SetupStepInfo(
      title: 'היסטוריית שיחות',
      why: 'השיחות מוואטסאפ מלפני INKMIND, כדי שלא תתחילו מאפס.',
      path: SettingsPaths.pastChats,
      icon: AppIcons.archive,
      doneLabel: 'הובאו',
    ),
    SetupStepId.team => const SetupStepInfo(
      title: 'הזמנת הצוות',
      why: 'אמנים נוספים מקבלים יומן ושיחות משלהם.',
      path: Paths.team,
      icon: AppIcons.users,
      doneLabel: 'הוזמנו',
    ),
    SetupStepId.notifications => const SetupStepInfo(
      title: 'התראות',
      why: 'כדי לדעת מיד כשהבוט מעביר אליך שיחה.',
      path: SettingsPaths.permissions,
      icon: AppIcons.bell,
      doneLabel: 'פעיל',
    ),
    SetupStepId.reviewLink => SetupStepInfo(
      title: 'קישור לביקורות',
      why: 'הבוט מבקש ביקורת בגוגל בסוף פרויקט.',
      path: SettingsPaths.botStep(BotStep.after.number),
      icon: AppIcons.star,
    ),
  };
}

/// The badge tone of a stage: the first is the one that blocks the bot.
StatusTone setupStageTone(int stage) => switch (stage) {
  1 => StatusTone.warning,
  2 => StatusTone.info,
  _ => StatusTone.neutral,
};

/// The setup steps a settings page sets, for the context line at its top. A page that sets two (the deposit step sets
/// payment and the health form) lists both.
List<SetupStepId> setupStepsAt(String path) => [
  for (final id in SetupStepId.values)
    if (id.info.path == path) id,
];
