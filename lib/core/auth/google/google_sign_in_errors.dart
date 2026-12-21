import '../../errors/app_error.dart';

/// The person closed Google's page or pressed cancel: nothing to show.
const googleCancelled = AppError(code: 'google_cancelled', message: 'הכניסה עם Google בוטלה.');

/// The reason the server sends back on the return link (`?error=`), in the words the sign-in screens show.
AppError googleSignInError(String code) => switch (code) {
  'cancelled' || 'access_denied' => googleCancelled,
  'not_invited' => const AppError(
    code: 'not_invited',
    message: 'נסו חשבון Google אחר, או בקשו ממנהל הסטודיו להזמין את הכתובת.',
  ),
  'not_set_up' => const AppError(code: 'not_set_up', message: 'נכנסים עם חשבון Google של בעל הסטודיו.'),
  'invite_expired' => const AppError(code: 'invite_expired', message: 'בקשו ממנהל הסטודיו הזמנה חדשה.'),
  'account_inactive' => const AppError(code: 'account_inactive', message: 'בקשו ממנהל הסטודיו להפעיל אותו, או נסו חשבון אחר.'),
  'google_account_mismatch' => const AppError(
    code: 'google_account_mismatch',
    message: 'התחברו עם החשבון שכבר מחובר, או בקשו ממנהל לאפס את החיבור.',
  ),
  'email_not_verified' => const AppError(code: 'email_not_verified', message: 'אמתו אותו ב־Google, או נסו חשבון אחר.'),
  _ => const AppError(code: 'google_failed', message: 'הכניסה עם Google לא הצליחה. נסו שוב.'),
};

/// A refusal that is about the account the person chose, not about something that went wrong: the sign-in pages show
/// it as the page itself (a title, with what to do under it) and offer another account, instead of a banner. The words
/// are the app's own, whether the refusal came back on the return link or from the server's answer. Null for every
/// other failure.
({String title, String body})? googleAccountProblem(AppError error) {
  final title = switch (error.code) {
    'not_invited' => 'החשבון הזה לא ברשימת הצוות',
    'not_set_up' => 'זה לא חשבון הבעלים',
    'invite_expired' => 'ההזמנה פגה',
    'account_inactive' => 'החשבון הזה אינו פעיל',
    'google_account_mismatch' => 'לכתובת הזו מחובר חשבון אחר',
    'email_not_verified' => 'האימייל ב־Google לא אומת',
    _ => null,
  };
  return title == null ? null : (title: title, body: googleSignInError(error.code).message);
}
