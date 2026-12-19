import '../../errors/app_error.dart';

/// The person closed Google's page or pressed cancel: nothing to show.
const googleCancelled = AppError(code: 'google_cancelled', message: 'הכניסה עם Google בוטלה.');

/// The reason the server sends back on the return link (`?error=`), in the words the sign-in screens show.
AppError googleSignInError(String code) => switch (code) {
  'cancelled' || 'access_denied' => googleCancelled,
  'not_invited' => const AppError(
    code: 'not_invited',
    message: 'החשבון הזה לא הוזמן לסטודיו. בקשו ממנהל הסטודיו להזמין את הכתובת, או התחברו עם חשבון אחר.',
  ),
  'not_set_up' => const AppError(code: 'not_set_up', message: 'החשבון הזה לא מוגדר כבעלים של הסטודיו.'),
  'invite_expired' => const AppError(code: 'invite_expired', message: 'ההזמנה פגה. בקשו ממנהל הסטודיו הזמנה חדשה.'),
  'account_inactive' => const AppError(code: 'account_inactive', message: 'החשבון אינו פעיל.'),
  'google_account_mismatch' => const AppError(
    code: 'google_account_mismatch',
    message: 'לכתובת הזו כבר מחובר חשבון Google אחר. התחברו איתו, או בקשו ממנהל לאפס את החיבור.',
  ),
  'email_not_verified' => const AppError(code: 'email_not_verified', message: 'כתובת האימייל של חשבון ה־Google לא אומתה.'),
  _ => const AppError(code: 'google_failed', message: 'הכניסה עם Google לא הצליחה. נסו שוב.'),
};
