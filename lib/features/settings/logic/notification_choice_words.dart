import '../../team/data/team_models.dart';

/// The words of the notification choices. [other] is the first name of the member an owner or admin chooses for, and null
/// where a member reads about their own choice. [manager]: an owner or admin, who also takes what concerns nobody in particular.

/// A member's first name, for "the notifications of Noa".
String firstNameOf(String name) => name.trim().split(RegExp(r'\s+')).first;

String levelTitle(NotificationLevel level, {String? other}) => switch (level) {
  NotificationLevel.mine => other == null ? 'רק מה שנוגע אליי' : 'רק מה שנוגע ל$other',
  NotificationLevel.system => 'כל התראות המערכת',
  NotificationLevel.everything => 'כל התראות המערכת + וואטסאפ',
};

String levelDescription(NotificationLevel level, {required bool manager, String? other}) {
  final whose = other == null ? 'אצלי' : 'אצל $other';
  final customers = other == null ? 'מהלקוחות שלי' : 'מהלקוחות של $other';
  return switch (level) {
    NotificationLevel.mine => 'לקוחות שיש להם תור, בקשה או פרויקט $whose${manager ? ', וגם פניות שעוד לא שויכו למקעקע' : ''}.',
    NotificationLevel.system => 'עדכונים על כל הסטודיו. הודעות וואטסאפ רק $customers${manager ? ' ומפניות שעוד לא שויכו' : ''}.',
    NotificationLevel.everything => 'כל עדכון בסטודיו, וכל הודעת וואטסאפ מכל לקוח.',
  };
}

/// The line under the switch.
String switchText({required bool enabled, String? other}) => !enabled
    ? 'כבוי. שום דבר לא קופץ, באף מכשיר.'
    : other == null
    ? 'בכל המכשירים שלי'
    : 'בכל המכשירים של $other';

/// The level in a few words, for the far side of a row: the member's own on the permissions page, a colleague's in the list
/// of the team.
String levelShort(NotificationLevel level, {required bool mine}) => switch (level) {
  NotificationLevel.mine => mine ? 'רק מה שנוגע אליי' : 'רק מה שנוגע אישית',
  NotificationLevel.system => 'כל המערכת',
  NotificationLevel.everything => 'מערכת + וואטסאפ',
};

/// What the choice decides, and who takes what belongs to nobody yet.
const notificationChoiceRule = 'הבחירה קובעת מה קופץ במכשיר, וגם מה מופיע במסך ההתראות.';
const notificationUnassignedRule = 'פנייה שעוד לא שויכה למקעקע מגיעה לבעלים ולמנהלים, ולמי שבחר לקבל את כל התראות המערכת.';
