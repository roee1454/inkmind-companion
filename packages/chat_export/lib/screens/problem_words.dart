import '../export/problem.dart';

typedef ProblemWords = ({String title, String words, List<String> steps});

/// What happened, and then why and what to do about it. The steps are for what takes more than one press.
ProblemWords problemWords(ExportProblem problem, {bool fromBackup = false}) {
  ProblemWords say(String title, String words, [List<String> steps = const []]) => (title: title, words: words, steps: steps);
  return switch (problem) {
    ExportProblem.noDriver => say('המחשב איבד את הקשר עם ה־iPhone', 'נתקו את הכבל, חברו אותו שוב ונסו שוב.'),
    ExportProblem.unplugged => say(
      'ה־iPhone התנתק באמצע',
      'ההעתקה נעצרה, וצריך להתחיל אותה מההתחלה. חברו את הכבל שוב והניחו את ה־iPhone במקום שלא יזוז.',
    ),
    ExportProblem.notTrusted => say(
      'ה־iPhone לא אישר את המחשב',
      'בלי האישור אי אפשר לקרוא ממנו את השיחות. נסו שוב, ואשרו על המסך של ה־iPhone.',
    ),
    ExportProblem.locked => say('ה־iPhone ננעל', 'כדי להתחיל הוא צריך להיות פתוח. פתחו את הנעילה ונסו שוב.'),
    ExportProblem.cancelledOnPhone => say(
      'ההעתקה בוטלה ב־iPhone',
      'זה קורה כשלא מקלידים את קוד הנעילה, או כשלוחצים על ביטול. נסו שוב, והקלידו את הקוד כשה־iPhone מבקש.',
    ),
    ExportProblem.phoneRefused => say(
      'ה־iPhone עצר את ההעתקה',
      'לפעמים הוא עסוק בגיבוי אחר, או שנגמר בו המקום. הפעילו אותו מחדש, פתחו את הנעילה ונסו שוב.',
    ),
    ExportProblem.passwordNeeded || ExportProblem.wrongPassword => say('הסיסמה של הגיבוי לא נכונה', 'נסו שוב עם סיסמה אחרת.'),
    ExportProblem.whatsappMissing when fromBackup => say('אין וואטסאפ בגיבוי הזה', 'אולי הוא של טלפון אחר, או מלפני שהותקן בו וואטסאפ.'),
    ExportProblem.whatsappMissing => say(
      'אין וואטסאפ ב־iPhone הזה',
      'לא מצאנו בו WhatsApp Business ולא WhatsApp. ודאו שזה ה־iPhone שממנו מדברים עם הלקוחות.',
    ),
    ExportProblem.whatsappEncrypted when fromBackup => say(
      'השיחות לא נמצאות בגיבוי הזה',
      'בוואטסאפ היה מופעל גיבוי מוצפן מקצה לקצה, שמשאיר את השיחות מחוץ לגיבויים במחשב. חברו את ה־iPhone עצמו.',
    ),
    ExportProblem.whatsappEncrypted => say(
      'וואטסאפ חוסם את ההעתקה',
      'מופעל בו גיבוי מוצפן מקצה לקצה, שמשאיר את השיחות מחוץ להעתקה. אחרי שהקובץ מוכן אפשר להפעיל אותו שוב.',
      ['ב־iPhone פתחו את וואטסאפ, ומההגדרות היכנסו לצ׳אטים ואז לגיבוי צ׳אטים.', 'כבו את הגיבוי המוצפן מקצה לקצה.', 'חזרו לכאן ונסו שוב.'],
    ),
    ExportProblem.noChats => say('לא מצאנו שיחות', 'וואטסאפ מותקן, אבל אין בו שיחות עם אנשים. קבוצות לא נכנסות לקובץ.'),
    ExportProblem.noSpace => say('אין מספיק מקום במחשב', 'צריך לפחות 2GB פנויים. מחקו קבצים שלא צריך, רוקנו את הסל ונסו שוב.'),
    ExportProblem.notABackup => say(
      'אי אפשר לקרוא את הגיבוי הזה',
      'חסרים בו קבצים, כנראה כי נעצר באמצע. בחרו גיבוי אחר או חברו את ה־iPhone.',
    ),
    ExportProblem.noAccess => say('המחשב לא נותן לקרוא את הגיבוי', 'בהגדרות, תחת פרטיות ואבטחה, תנו לתוכנה הזו גישה מלאה לדיסק ונסו שוב.'),
    ExportProblem.unexpected => say(
      'משהו השתבש',
      'התקלה אצלנו, לא אצלכם. נסו שוב. אם זה חוזר, העתיקו את פרטי התקלה ושלחו אותם למי שנתן לכם את התוכנה.',
    ),
  };
}
