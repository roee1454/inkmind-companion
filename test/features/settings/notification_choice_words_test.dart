import 'package:companion/features/settings/logic/notification_choice_words.dart';
import 'package:companion/features/team/data/team_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a member reads about their own choice in the first person', () {
    expect(levelTitle(NotificationLevel.mine), 'רק מה שנוגע אליי');
    expect(levelDescription(NotificationLevel.mine, manager: false), 'לקוחות שיש להם תור, בקשה או פרויקט אצלי.');
    expect(levelDescription(NotificationLevel.system, manager: false), 'עדכונים על כל הסטודיו. הודעות וואטסאפ רק מהלקוחות שלי.');
    expect(switchText(enabled: true), 'בכל המכשירים שלי');
  });

  test('an owner or admin is told that what nobody is on reaches them too', () {
    expect(levelDescription(NotificationLevel.mine, manager: true), 'לקוחות שיש להם תור, בקשה או פרויקט אצלי, וגם פניות שעוד לא שויכו למקעקע.');
    expect(levelDescription(NotificationLevel.system, manager: true), 'עדכונים על כל הסטודיו. הודעות וואטסאפ רק מהלקוחות שלי ומפניות שעוד לא שויכו.');
    expect(levelDescription(NotificationLevel.everything, manager: true), levelDescription(NotificationLevel.everything, manager: false));
  });

  test('the choice of a colleague is worded by their first name', () {
    final name = firstNameOf('  מיכל   לוי ');
    expect(name, 'מיכל');
    expect(levelTitle(NotificationLevel.mine, other: name), 'רק מה שנוגע למיכל');
    expect(levelDescription(NotificationLevel.mine, manager: false, other: name), 'לקוחות שיש להם תור, בקשה או פרויקט אצל מיכל.');
    expect(levelDescription(NotificationLevel.system, manager: false, other: name), 'עדכונים על כל הסטודיו. הודעות וואטסאפ רק מהלקוחות של מיכל.');
    expect(switchText(enabled: true, other: name), 'בכל המכשירים של מיכל');
    expect(switchText(enabled: false, other: name), 'כבוי. שום דבר לא קופץ, באף מכשיר.');
  });

  test('the short form never names a gender for a colleague', () {
    expect(levelShort(NotificationLevel.mine, mine: true), 'רק מה שנוגע אליי');
    expect(levelShort(NotificationLevel.mine, mine: false), 'רק מה שנוגע אישית');
    expect(levelShort(NotificationLevel.system, mine: false), 'כל המערכת');
    expect(levelShort(NotificationLevel.everything, mine: false), 'מערכת + וואטסאפ');
  });
}
